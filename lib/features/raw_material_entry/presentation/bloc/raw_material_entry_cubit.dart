import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/entities/raw_material_entry.dart';
import '../../domain/entities/raw_material_entry_lookup.dart';
import '../../domain/usecases/raw_material_entry_use_cases.dart';
import 'raw_material_entry_state.dart';

class RawMaterialEntryCubit extends SafeCubit<RawMaterialEntryState> {
  final LoadRawMaterialEntriesUseCase _loadEntries;
  final LoadRawMaterialEntryLookupsUseCase _loadLookups;
  final CreateRawMaterialEntryUseCase _createEntry;
  RawMaterialEntryStatus? _apiStatus;
  RawMaterialEntryStatus? _displayStatus;
  bool _pendingFilter = false;
  RawMaterialEntryDatePreset _datePreset = RawMaterialEntryDatePreset.all;
  DateTime? _createdAfter;
  DateTime? _createdBefore;

  RawMaterialEntryDatePreset get datePreset => _datePreset;

  RawMaterialEntryCubit(this._loadEntries, this._loadLookups, this._createEntry)
    : super(const RawMaterialEntryInitial());

  Future<void> load({RawMaterialEntryStatus? status}) async {
    if (status != null) {
      _displayStatus = status;
      _pendingFilter = false;
      _apiStatus = status;
    }
    safeEmit(
      RawMaterialEntryLoading(
        selectedStatus: _displayStatus,
        entries: state.entries,
        lookups: state.lookups,
      ),
    );

    final entriesFuture = _loadEntries(
      status: _apiStatus,
      pending: _pendingFilter,
      createdAfter: _createdAfter,
      createdBefore: _createdBefore,
    );
    final lookupsFuture = _loadLookups();

    final entriesResult = await entriesFuture;
    final lookupsResult = await lookupsFuture;

    switch ((entriesResult, lookupsResult)) {
      case (
        ApiSuccess<List<RawMaterialEntry>>(data: final entries),
        ApiSuccess<RawMaterialEntryLookups>(data: final lookups),
      ):
        if (entries.isEmpty) {
          safeEmit(
            RawMaterialEntryEmpty(
              selectedStatus: _displayStatus,
              lookups: lookups,
            ),
          );
          return;
        }

        safeEmit(
          RawMaterialEntryLoaded(
            selectedStatus: _displayStatus,
            entries: entries,
            lookups: lookups,
          ),
        );
      case (ApiFailure<List<RawMaterialEntry>>(failure: final failure), _):
        safeEmit(
          RawMaterialEntryError(
            failure: failure,
            selectedStatus: _displayStatus,
            entries: state.entries,
            lookups: state.lookups,
          ),
        );
      case (_, ApiFailure<RawMaterialEntryLookups>(failure: final failure)):
        safeEmit(
          RawMaterialEntryError(
            failure: failure,
            selectedStatus: _displayStatus,
            entries: state.entries,
            lookups: state.lookups,
          ),
        );
    }
  }

  Future<void> selectStatus(RawMaterialEntryStatus? status) {
    _displayStatus = status;
    _pendingFilter = status == RawMaterialEntryStatus.labPending;
    _apiStatus = _pendingFilter ? null : status;
    return load();
  }

  Future<void> selectDatePreset(RawMaterialEntryDatePreset preset) {
    _datePreset = preset;
    final now = DateTime.now();
    switch (preset) {
      case RawMaterialEntryDatePreset.all:
        _createdAfter = null;
        _createdBefore = null;
      case RawMaterialEntryDatePreset.last24Hours:
        _createdAfter = now.subtract(const Duration(hours: 24));
        _createdBefore = now;
      case RawMaterialEntryDatePreset.yesterday:
        final today = DateTime(now.year, now.month, now.day);
        _createdAfter = today.subtract(const Duration(days: 1));
        _createdBefore = today;
      case RawMaterialEntryDatePreset.custom:
        break;
    }
    return load();
  }

  Future<void> selectCustomDateRange(DateTime start, DateTime end) {
    _datePreset = RawMaterialEntryDatePreset.custom;
    _createdAfter = DateTime(start.year, start.month, start.day);
    _createdBefore = DateTime(
      end.year,
      end.month,
      end.day,
    ).add(const Duration(days: 1));
    return load();
  }

  Future<void> refreshLookups() async {
    safeEmit(
      RawMaterialEntryLookupsRefreshing(
        selectedStatus: _displayStatus,
        entries: state.entries,
        lookups: state.lookups,
      ),
    );

    final result = await _loadLookups();
    switch (result) {
      case ApiSuccess<RawMaterialEntryLookups>(data: final lookups):
        _emitDataState(entries: state.entries, lookups: lookups);
      case ApiFailure<RawMaterialEntryLookups>(failure: final failure):
        safeEmit(
          RawMaterialEntryError(
            failure: failure,
            selectedStatus: _displayStatus,
            entries: state.entries,
            lookups: state.lookups,
          ),
        );
    }
  }

  Future<void> submit(RawMaterialEntryDraft draft) async {
    safeEmit(
      RawMaterialEntrySubmitting(
        selectedStatus: _displayStatus,
        entries: state.entries,
        lookups: state.lookups,
      ),
    );

    final result = await _createEntry(draft);
    switch (result) {
      case ApiSuccess<RawMaterialEntry>(data: final createdEntry):
        safeEmit(
          RawMaterialEntrySubmitSuccess(
            createdEntry: createdEntry,
            selectedStatus: _displayStatus,
            entries: [createdEntry, ...state.entries],
            lookups: state.lookups,
          ),
        );
        await load();
      case ApiFailure<RawMaterialEntry>(failure: final failure):
        safeEmit(
          RawMaterialEntrySubmitError(
            failure: failure,
            selectedStatus: _displayStatus,
            entries: state.entries,
            lookups: state.lookups,
          ),
        );
    }
  }

  void _emitDataState({
    required List<RawMaterialEntry> entries,
    required RawMaterialEntryLookups lookups,
  }) {
    if (entries.isEmpty) {
      safeEmit(
        RawMaterialEntryEmpty(selectedStatus: _displayStatus, lookups: lookups),
      );
      return;
    }

    safeEmit(
      RawMaterialEntryLoaded(
        selectedStatus: _displayStatus,
        entries: entries,
        lookups: lookups,
      ),
    );
  }
}
