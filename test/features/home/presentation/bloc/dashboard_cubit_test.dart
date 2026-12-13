import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/features/home/domain/dashboard.dart';
import 'package:flutter_pernit/features/home/presentation/bloc/dashboard_cubit.dart';

void main() {
  test(
    'committed invoice events refresh one section and preserve sales counters',
    () async {
      final repository = _DashboardFake();
      final cubit = DashboardCubit(DashboardUseCase(repository));
      await cubit.refresh();
      repository.streams.single.add((ready: true, section: null));
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(cubit.state.connected, isTrue);
      expect(cubit.state.snapshot?.counts[DashboardMetric.salesBulk], 7);

      repository.streams.single.add((
        ready: false,
        section: DashboardSection.invoices,
      ));
      repository.streams.single.add((
        ready: false,
        section: DashboardSection.invoices,
      ));
      await Future<void>.delayed(const Duration(milliseconds: 700));

      expect(repository.calls, [
        null,
        null,
        {DashboardSection.invoices},
      ]);
      expect(cubit.state.snapshot?.counts[DashboardMetric.salesBulk], 7);
      expect(
        cubit.state.snapshot?.counts[DashboardMetric.invoiceSalesOutstanding],
        1,
      );
      await cubit.close();
      await repository.dispose();
    },
  );

  test(
    'a disconnected dashboard retains the snapshot and reconnects',
    () async {
      final repository = _DashboardFake();
      final cubit = DashboardCubit(DashboardUseCase(repository));
      await cubit.refresh();
      repository.streams.single.add((ready: true, section: null));
      await Future<void>.delayed(const Duration(milliseconds: 700));
      await repository.streams.single.close();
      expect(cubit.state.connected, isFalse);
      expect(cubit.state.snapshot, isNotNull);

      await Future<void>.delayed(const Duration(milliseconds: 1100));
      expect(repository.streams, hasLength(2));
      repository.streams.last.add((ready: true, section: null));
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(cubit.state.connected, isTrue);
      expect(repository.calls.last, isNull);
      await cubit.close();
      await repository.dispose();
    },
  );

  test(
    'permission revocation clears a previously authorized snapshot',
    () async {
      final repository = _DashboardFake();
      final cubit = DashboardCubit(DashboardUseCase(repository));
      await cubit.refresh();
      repository.denied = true;
      await cubit.refresh();
      expect(cubit.state.denied, isTrue);
      expect(cubit.state.snapshot, isNull);
      expect(repository.streams.single.hasListener, isFalse);
      await cubit.close();
      await repository.dispose();
    },
  );
}

class _DashboardFake implements DashboardRepository {
  final calls = <Set<DashboardSection>?>[];
  final streams = <StreamController<DashboardSignal>>[];
  bool denied = false;

  @override
  Future<ApiResult<DashboardSnapshot>> load({
    Set<DashboardSection>? sections,
  }) async {
    calls.add(sections);
    if (denied) {
      return const ApiFailure(
        Failure(code: FailureCode.forbidden, messageKey: 'failureForbidden'),
      );
    }
    return ApiSuccess(
      DashboardSnapshot(
        counts: sections == null
            ? const {
                DashboardMetric.salesBulk: 7,
                DashboardMetric.invoiceSalesOutstanding: 2,
              }
            : const {DashboardMetric.invoiceSalesOutstanding: 1},
        timestamp: DateTime.utc(2026, 12, 13),
        healthScore: null,
        activity: const [],
        production: const [],
        supplierRisks: const [],
      ),
    );
  }

  @override
  Stream<DashboardSignal> watch() {
    final controller = StreamController<DashboardSignal>.broadcast();
    streams.add(controller);
    return controller.stream;
  }

  Future<void> dispose() async {
    for (final stream in streams) {
      if (!stream.isClosed) await stream.close();
    }
  }
}
