import 'dart:async';
import 'dart:math';

import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../../domain/dashboard.dart';

typedef DashboardState = ({
  DashboardSnapshot? snapshot,
  Failure? failure,
  bool checking,
  bool connected,
  bool denied,
});

class DashboardCubit extends SafeCubit<DashboardState> {
  final DashboardUseCase _dashboard;
  StreamSubscription<DashboardSignal>? _subscription;
  Timer? _retry;
  Timer? _debounce;
  Timer? _freshness;
  final _dirty = <DashboardSection>{};
  bool _fullRefreshPending = false;
  bool _requestInFlight = false;
  bool _stopping = false;
  int _attempts = 0;

  DashboardCubit(this._dashboard)
    : super((
        snapshot: null,
        failure: null,
        checking: true,
        connected: false,
        denied: false,
      ));

  Future<void> refresh() {
    _fullRefreshPending = true;
    return _drain();
  }

  Future<void> _drain() async {
    if (_stopping || state.denied || _requestInFlight) return;
    _requestInFlight = true;
    try {
      while ((_fullRefreshPending || _dirty.isNotEmpty) && !state.denied) {
        final current = state.snapshot;
        final targets = _fullRefreshPending || current == null
            ? null
            : Set<DashboardSection>.of(_dirty);
        _fullRefreshPending = false;
        _dirty.clear();
        final response = await _dashboard.load(sections: targets);
        if (_stopping) return;
        switch (response) {
          case ApiSuccess(:final data):
            safeEmit((
              snapshot: targets == null ? data : current!.merge(data, targets),
              failure: null,
              checking: false,
              connected: state.connected,
              denied: false,
            ));
            _freshness ??= Timer.periodic(
              const Duration(minutes: 1),
              (_) => refresh(),
            );
            _connect();
          case ApiFailure(:final failure):
            final denied = const {
              FailureCode.unauthorized,
              FailureCode.forbidden,
              FailureCode.permissionRevoked,
            }.contains(failure.code);
            safeEmit((
              snapshot: denied ? null : state.snapshot,
              failure: failure,
              checking: false,
              connected: !denied && state.connected,
              denied: denied,
            ));
            if (denied) {
              _retry?.cancel();
              _freshness?.cancel();
              unawaited(_subscription?.cancel());
              _subscription = null;
            }
        }
      }
    } finally {
      _requestInFlight = false;
    }
  }

  void _connect() {
    if (_stopping ||
        state.denied ||
        _subscription != null ||
        (_retry?.isActive ?? false)) {
      return;
    }
    _subscription = _dashboard.watch().listen(
      (signal) {
        if (_stopping || state.denied) return;
        if (signal.ready) {
          _attempts = 0;
          _setConnected(true);
          _fullRefreshPending = true;
        } else if (signal.section case final section?) {
          _dirty.add(section);
        }
        _debounce ??= Timer(const Duration(milliseconds: 600), () {
          _debounce = null;
          unawaited(_drain());
        });
      },
      onError: (Object _, StackTrace _) => _disconnect(),
      onDone: _disconnect,
      cancelOnError: true,
    );
  }

  void _disconnect() {
    _subscription = null;
    if (_stopping || state.denied) return;
    _setConnected(false);
    if (_retry?.isActive ?? false) return;
    final seconds = min(30, 1 << min(_attempts++, 5));
    _retry = Timer(Duration(seconds: seconds), () {
      _retry = null;
      _connect();
    });
  }

  void _setConnected(bool connected) {
    if (state.connected == connected) return;
    safeEmit((
      snapshot: state.snapshot,
      failure: state.failure,
      checking: state.checking,
      connected: connected,
      denied: state.denied,
    ));
  }

  @override
  Future<void> close() async {
    _stopping = true;
    _retry?.cancel();
    _debounce?.cancel();
    _freshness?.cancel();
    await _subscription?.cancel();
    await super.close();
  }
}
