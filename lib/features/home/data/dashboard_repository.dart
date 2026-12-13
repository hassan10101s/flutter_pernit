import '../../../core/errors/api_error_handler.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/helpers/json_helpers.dart';
import '../domain/dashboard.dart';
import 'dashboard_remote_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _remote;
  final ApiErrorHandler _errors;
  const DashboardRepositoryImpl(this._remote, this._errors);

  @override
  Future<ApiResult<DashboardSnapshot>> load({
    Set<DashboardSection>? sections,
  }) async {
    try {
      return ApiSuccess(_parse(await _remote.load(sections: sections)));
    } on Object catch (error) {
      return ApiFailure(_errors.handle(error));
    }
  }

  @override
  Stream<DashboardSignal> watch() => _remote.watch();

  DashboardSnapshot _parse(Map<String, dynamic> json) {
    final timestamp = DateTime.tryParse(readString(json, 'timestamp') ?? '');
    if (timestamp == null) {
      throw const FormatException('Dashboard timestamp missing.');
    }
    final charts = _map(json['charts']);
    return DashboardSnapshot(
      counts: Map.unmodifiable({
        for (final metric in DashboardMetric.values)
          if (_map(json[metric.section])[metric.key] case final num value)
            metric: value.toInt(),
      }),
      timestamp: timestamp,
      healthScore: (_map(json['health'])['score'] as num?)?.round(),
      activity: List.unmodifiable([
        for (final item in listFromPayload(json['activity_feed']))
          if (readString(item, 'title') case final title?)
            DashboardActivity(
              title,
              readString(item, 'detail') ?? '',
              DateTime.tryParse(readString(item, 'timestamp') ?? ''),
            ),
      ]),
      production: _chart(
        _map(charts['production']),
        values: 'actual',
        comparison: 'planned',
      ),
      supplierRisks: _chart(_map(charts['supplier_risks']), values: 'data'),
    );
  }

  Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic> ? value : const {};

  List<DashboardChartPoint> _chart(
    Map<String, dynamic> source, {
    required String values,
    String? comparison,
  }) {
    final labels = source['labels'];
    final data = source[values];
    final second = source[comparison];
    if (labels is! List || data is! List) return const [];
    return List.unmodifiable([
      for (var i = 0; i < labels.length && i < data.length; i++)
        if (labels[i] is String && data[i] is num)
          DashboardChartPoint(
            labels[i] as String,
            data[i] as num,
            second is List && i < second.length && second[i] is num
                ? second[i] as num
                : null,
          ),
    ]);
  }
}
