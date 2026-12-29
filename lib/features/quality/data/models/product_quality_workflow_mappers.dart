import '../../../production/data/models/production_mappers.dart' show productionOrderDisplayNo;
import '../../domain/entities/product_quality_workflow_entities.dart';

Map<String, dynamic> linePayload(QualityDecisionBatchDraft line) => {
  'batch_id': line.batchId,
  'line_decision': line.lineDecision,
  'affected_remaining_bags': line.affectedRemainingBags,
  if (line.lineDecision == 'partial_rejected') ...{
    'accepted_bags': line.acceptedBags,
    'rejected_bags': line.rejectedBags,
  },
  if (line.rejectionReason.trim().isNotEmpty)
    'rejection_reason': line.rejectionReason.trim(),
  if (line.lineDecision != 'accepted') 'disposition': line.disposition,
  if (line.overrideReason.trim().isNotEmpty)
    'override_reason': line.overrideReason.trim(),
};

ProductQualityWorkspace workspaceFromJson(
  Map<String, dynamic> json,
) => ProductQualityWorkspace(
  productionOrderId: _int(json['production_order']) ?? 0,
  orderNo: productionOrderDisplayNo({...json, 'id': json['production_order']}),
  batches: _maps(json['batches']).map(batchFromJson).toList(growable: false),
  samples: _maps(json['samples']).map(sampleFromJson).toList(growable: false),
  decisions: _maps(
    json['existing_decisions'],
  ).map(decisionFromJson).toList(growable: false),
  decisionLockedBySales: json['decision_locked_by_sales'] == true,
  blockers: _maps(json['blockers'])
      .map(
        (item) => QualityWorkflowBlocker(
          code: _text(item['code']),
          message: _text(item['message']),
        ),
      )
      .toList(growable: false),
);

QualityFinishedBatch batchFromJson(Map<String, dynamic> json) =>
    QualityFinishedBatch(
      id: _int(json['id']) ?? 0,
      batchCode: _text(json['batch_code']),
      productName: _display(json['product_detail']),
      packageName: _display(json['package_spec_detail']),
      warehouseName: _display(json['warehouse_detail']),
      totalBags: _int(json['total_bags']) ?? 0,
      undecidedBags: _int(json['undecided_bags']) ?? 0,
      qualityHoldBags: _int(json['quality_hold_bags']) ?? 0,
      availableBags: _int(json['available_bags']) ?? 0,
      quarantinedBags: _int(json['quarantined_bags']) ?? 0,
      acceptedClassifiedBags: _int(json['accepted_classified_bags']) ?? 0,
      rejectedClassifiedBags: _int(json['rejected_classified_bags']) ?? 0,
      qcStatus: _text(json['qc_status']),
      sampleStatus: json['sample_status'] as String?,
      status: _text(json['status']),
    );

QualitySampleSnapshot sampleFromJson(Map<String, dynamic> json) {
  final chemical = _maps(json['chemical_results'])
      .map(
        (item) => QualityResultSnapshot(
          parameterName: _text(item['parameter_name']),
          value: _text(item['value']),
          isWithinRange: item['is_within_range'] as bool?,
        ),
      )
      .toList(growable: true);
  chemical.addAll(
    _maps(json['physical_results']).map(
      (item) => QualityResultSnapshot(
        parameterName: _text(item['parameter_name']),
        value: _text(item['value']),
        isPhysical: true,
      ),
    ),
  );
  return QualitySampleSnapshot(
    id: _int(json['id']) ?? 0,
    sampleNo: _text(json['sample_no']),
    batchId: _int(json['finished_goods_batch']),
    batchCode: json['batch_code'] as String?,
    status: _text(json['status']),
    sampledAt: DateTime.tryParse(_text(json['sampled_at'])),
    results: List.unmodifiable(chemical),
  );
}

ProductQualityDecision decisionFromJson(Map<String, dynamic> json) =>
    ProductQualityDecision(
      id: _int(json['id']) ?? 0,
      productionOrderId: _int(json['production_order']) ?? 0,
      overallDecision: _text(json['overall_decision']),
      currentRevision: _int(json['current_revision']) ?? 0,
      checkedByName: _display(json['checked_by_detail']),
      checkedAt: DateTime.tryParse(_text(json['checked_at'])),
      comments: _text(json['comments']),
      revisions: _maps(json['revisions'])
          .map(
            (revision) => QualityDecisionRevision(
              revisionNumber: _int(revision['revision_number']) ?? 0,
              checkedBy: _int(revision['checked_by']),
              checkedAt: DateTime.tryParse(_text(revision['checked_at'])),
              comments: _text(revision['comments']),
              lines: _maps(
                revision['batch_lines'],
              ).map(revisionLineFromJson).toList(growable: false),
            ),
          )
          .toList(growable: false),
    );

QualityDecisionLine revisionLineFromJson(Map<String, dynamic> json) =>
    QualityDecisionLine(
      id: _int(json['id']) ?? 0,
      batchId: _int(json['batch']) ?? 0,
      batchCode:_text(json['batch_code']),
      decision: _text(json['decision']),
      acceptedBags: _int(json['accepted_bags']) ?? 0,
      rejectedBags: _int(json['rejected_bags']) ?? 0,
      disposition: _text(json['disposition']),
    );

QualityDecisionLine standaloneLineFromJson(Map<String, dynamic> json) =>
    QualityDecisionLine(
      id: _int(json['id']) ?? 0,
      batchId: _int(json['finished_goods_batch']) ?? 0,
      decision: _text(json['line_decision']),
      acceptedBags: _int(json['accepted_bags']) ?? 0,
      rejectedBags: _int(json['rejected_bags']) ?? 0,
      disposition: _text(json['disposition']),
    );

QualityBatchTrace traceFromJson(Map<String, dynamic> json) => QualityBatchTrace(
  batchCode: _text(json['batch_code']),
  product: _text(json['product']),
  status: _text(json['status']),
  qcStatus: _text(json['qc_status']),
  totalBags: _int(json['total_bags']) ?? 0,
  availableBags: _int(json['available_bags']) ?? 0,
  phases: _maps(json['phases']),
  rawMaterialSources: _maps(json['raw_material_sources']),
  qualityDecisions: _maps(json['quality_decisions']),
  customerAllocations: _maps(json['customer_allocations']),
  cycleWarning: json['cycle_warning'] == true,
  error: _text(json['error']),
);

List<Map<String, dynamic>> _maps(dynamic value) => value is List
    ? value.whereType<Map>().map(Map<String, dynamic>.from).toList()
    : const [];

int? _int(dynamic value) => value is int
    ? value
    : value is num
    ? value.toInt()
    : int.tryParse('$value');

String _text(dynamic value) => value == null ? '' : '$value';

String _display(dynamic value) {
  if (value is Map) {
    return _text(value['display_name'] ?? value['name'] ?? value['code']);
  }
  return _text(value);
}
