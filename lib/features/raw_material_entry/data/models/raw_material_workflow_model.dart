import '../../../../core/helpers/json_helpers.dart';
import '../../domain/entities/raw_material_workflow.dart';
import 'raw_material_entry_model.dart';

class RawMaterialEntryPageModel {
  final List<RawMaterialEntryModel> entries;
  final int totalCount;
  final int page;
  final bool hasNextPage;

  const RawMaterialEntryPageModel({
    required this.entries,
    required this.totalCount,
    required this.page,
    required this.hasNextPage,
  });

  factory RawMaterialEntryPageModel.fromJson(
    Object? payload, {
    required int page,
  }) {
    if (payload is List<dynamic>) {
      final entries = _entryModels(payload);
      return RawMaterialEntryPageModel(
        entries: entries,
        totalCount: entries.length,
        page: page,
        hasNextPage: false,
      );
    }

    if (payload is Map<String, dynamic>) {
      final results = payload['results'];
      final entries = results is List<dynamic>
          ? _entryModels(results)
          : <RawMaterialEntryModel>[];
      return RawMaterialEntryPageModel(
        entries: entries,
        totalCount: readInt(payload['count']) ?? entries.length,
        page: page,
        hasNextPage: readString(payload['next']) != null,
      );
    }

    return RawMaterialEntryPageModel(
      entries: const [],
      totalCount: 0,
      page: page,
      hasNextPage: false,
    );
  }

  RawMaterialEntryPage toEntity() {
    return RawMaterialEntryPage(
      entries: [for (final entry in entries) entry.toEntity()],
      totalCount: totalCount,
      page: page,
      hasNextPage: hasNextPage,
    );
  }
}

class RawMaterialSampleModel extends RawMaterialSample {
  const RawMaterialSampleModel({
    required super.id,
    required super.batchId,
    required super.rawMaterialName,
    required super.sampleNumber,
    required super.status,
    required super.createdAt,
    super.takenById,
    super.takenByName,
  });

  factory RawMaterialSampleModel.fromJson(Map<String, dynamic> json) {
    final actor = json['sampled_by'] ?? json['taken_by'];
    final actorId = switch (actor) {
      num value => value.toInt(),
      Map<String, dynamic> value => readInt(value['id']),
      _ => null,
    };
    return RawMaterialSampleModel(
      id: readInt(json['id']) ?? 0,
      batchId: readInt(json['received_raw_material']) ?? 0,
      rawMaterialName:
          readString(json['received_raw_material_name']) ?? 'Raw material',
      sampleNumber: readString(json['sample_no']),
      status: readString(json['status']) ?? 'pending',
      createdAt: DateTime.tryParse(readString(json['created_at']) ?? ''),
      takenById: actorId,
      takenByName:
          readString(json['sampled_by_name']) ??
          readString(json['taken_by_name']),
    );
  }
}

class RawMaterialSamplePageModel extends RawMaterialSamplePage {
  const RawMaterialSamplePageModel({
    required super.samples,
    required super.totalCount,
    required super.page,
    required super.hasNextPage,
  });

  factory RawMaterialSamplePageModel.fromJson(
    Object? payload, {
    required int page,
  }) {
    final values = payload is Map<String, dynamic>
        ? readList(payload['results'])
        : readList(payload);
    return RawMaterialSamplePageModel(
      samples: [
        for (final value in values)
          if (value is Map<String, dynamic>)
            RawMaterialSampleModel.fromJson(value),
      ],
      totalCount: payload is Map<String, dynamic>
          ? readInt(payload['count']) ?? values.length
          : values.length,
      page: page,
      hasNextPage:
          payload is Map<String, dynamic> &&
          readString(payload['next']) != null,
    );
  }
}

class RawMaterialAnalysisWorkspaceModel extends RawMaterialAnalysisWorkspace {
  const RawMaterialAnalysisWorkspaceModel({
    required super.sample,
    required super.batchId,
    required super.rawMaterialName,
    required super.supplierWeight,
    required super.unit,
    required super.warehouseName,
    required super.chemicalParameters,
    required super.physicalParameters,
    required super.sops,
    required super.isComplete,
  });

  factory RawMaterialAnalysisWorkspaceModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final sampleJson = readMap(json['sample']);
    final batchJson = readMap(json['batch']);

    return RawMaterialAnalysisWorkspaceModel(
      sample: RawMaterialSample(
        id: readInt(sampleJson['id']) ?? 0,
        batchId: readInt(batchJson['id']) ?? 0,
        rawMaterialName:
            readString(batchJson['raw_material_name']) ?? 'Raw material',
        sampleNumber: readString(sampleJson['sample_no']),
        status: readString(sampleJson['status']) ?? 'pending',
        createdAt: null,
      ),
      batchId: readInt(batchJson['id']) ?? 0,
      rawMaterialName:
          readString(batchJson['raw_material_name']) ?? 'Raw material',
      supplierWeight: readDouble(batchJson['supplier_weight']) ?? 0,
      unit: readString(batchJson['unit']),
      warehouseName: readString(batchJson['warehouse_name']),
      chemicalParameters: [
        for (final value in readList(json['chemical_parameters']))
          if (value is Map<String, dynamic>)
            ChemicalAnalysisParameter(
              id: readInt(value['id']) ?? 0,
              name: readString(value['name']) ?? 'Parameter',
              unit: readString(value['unit']),
              normalMin: readDouble(value['normal_min']),
              normalMax: readDouble(value['normal_max']),
              rejectedMin: readDouble(value['rejected_min']),
              rejectedMax: readDouble(value['rejected_max']),
              value: readDouble(value['value']),
              sopId: readInt(value['sop']),
              sopName: readString(value['sop_name']),
              sopDocumentNumber: readString(value['sop_document_number']),
              isWithinRange: readNullableBool(value['is_within_range']),
            ),
      ],
      physicalParameters: [
        for (final value in readList(json['physical_parameters']))
          if (value is Map<String, dynamic>)
            PhysicalAnalysisParameter(
              id: readInt(value['id']) ?? 0,
              name: readString(value['name']) ?? 'Physical parameter',
              reference: readString(value['reference']),
              rejectedReference: readString(value['rejected_reference']),
              value: readString(value['value']),
            ),
      ],
      sops: [
        for (final value in readList(json['sops']))
          if (value is Map<String, dynamic>)
            AnalysisSop(
              id: readInt(value['id']) ?? 0,
              title: readString(value['title']) ?? 'SOP',
              documentNumber: readString(value['document_number']) ?? '-',
              referenceMethod: readString(value['reference_method']),
            ),
      ],
      isComplete: readNullableBool(json['is_complete']) ?? false,
    );
  }
}

List<RawMaterialEntryModel> _entryModels(List<dynamic> values) {
  return [
    for (final value in values)
      if (value is Map<String, dynamic>) RawMaterialEntryModel.fromJson(value),
  ];
}

List<dynamic> readList(Object? value) {
  return value is List<dynamic> ? value : const [];
}
