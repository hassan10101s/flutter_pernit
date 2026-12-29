import 'package:equatable/equatable.dart';
import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../domain/warehouse.dart';

sealed class WarehouseState extends Equatable {
  const WarehouseState();
}

final class WarehouseTasks extends WarehouseState {
  final WarehouseList list;
  final List<WarehouseTask> rows;
  final Failure? error;
  final bool busy, more;
  const WarehouseTasks(
    this.list,
    this.rows, {
    this.error,
    this.busy = false,
    this.more = false,
  });
  @override
  List<Object?> get props => [list, rows, error, busy, more];
}

class WarehouseCubit extends SafeCubit<WarehouseTasks> {
  final WarehouseWorkflow workflow;
  int _page = 0, _version = 0;
  bool _sending = false;
  WarehouseCubit(this.workflow)
    : super(const WarehouseTasks(WarehouseList.intake, []));
  Future<void> load(WarehouseList list, {bool append = false}) async {
    if (isClosed || _sending || append && (state.busy || !state.more)) return;
    final seq = ++_version;
    final page = append ? _page + 1 : 1;
    final old = append ? state.rows : <WarehouseTask>[];
    safeEmit(WarehouseTasks(list, old, busy: true));
    final result = await workflow.load(list, page);
    if (isClosed || seq != _version) return;
    switch (result) {
      case ApiFailure(:final failure):
        safeEmit(WarehouseTasks(list, old, error: failure, more: append));
      case ApiSuccess(:final data):
        _page = page;
        safeEmit(
          WarehouseTasks(
            list,
            {
              for (final row in [...old, ...data.rows]) row.id: row,
            }.values.toList(),
            more: data.more,
          ),
        );
    }
  }

  String newKey() => IdempotencyKeyFactory().startOperation().key;
  Future<ApiResult<WarehouseTask>?> submit(
    WarehouseCommand cmd,
    String key,
  ) async {
    if (isClosed || _sending) return null;
    _sending = true;
    try {
      return await workflow.submit(cmd, key);
    } finally {
      _sending = false;
    }
  }
}
