import 'package:equatable/equatable.dart';

class QualityWorkflowBlocker extends Equatable {
  final String code;
  final String message;

  const QualityWorkflowBlocker({required this.code, required this.message});

  @override
  List<Object?> get props => [code, message];
}

class QualityFinishedBatch extends Equatable {
  final int id;
  final String batchCode;
  final String productName;
  final String packageName;
  final String warehouseName;
  final int totalBags;
  final int undecidedBags;
  final int qualityHoldBags;
  final int availableBags;
  final int quarantinedBags;
  final int acceptedClassifiedBags;
  final int rejectedClassifiedBags;
  final String qcStatus;
  final String? sampleStatus;
  final String status;

  const QualityFinishedBatch({
    required this.id,
    required this.batchCode,
    required this.productName,
    required this.packageName,
    required this.warehouseName,
    required this.totalBags,
    required this.undecidedBags,
    required this.qualityHoldBags,
    required this.availableBags,
    required this.quarantinedBags,
    required this.acceptedClassifiedBags,
    required this.rejectedClassifiedBags,
    required this.qcStatus,
    this.sampleStatus,
    required this.status,
  });

  int get revisableBags =>
      acceptedClassifiedBags.clamp(0, availableBags + quarantinedBags).toInt() +
      rejectedClassifiedBags.clamp(0, qualityHoldBags).toInt();

  @override
  List<Object?> get props => [
    id,
    batchCode,
    productName,
    packageName,
    warehouseName,
    totalBags,
    undecidedBags,
    qualityHoldBags,
    availableBags,
    quarantinedBags,
    acceptedClassifiedBags,
    rejectedClassifiedBags,
    qcStatus,
    sampleStatus,
    status,
  ];
}

class QualityResultSnapshot extends Equatable {
  final String parameterName;
  final String value;
  final bool? isWithinRange;
  final bool isPhysical;

  const QualityResultSnapshot({
    required this.parameterName,
    required this.value,
    this.isWithinRange,
    this.isPhysical = false,
  });

  @override
  List<Object?> get props => [parameterName, value, isWithinRange, isPhysical];
}

class QualitySampleSnapshot extends Equatable {
  final int id;
  final int? batchId;
  final String? batchCode;
  final String sampleNo;
  final String status;
  final DateTime? sampledAt;
  final List<QualityResultSnapshot> results;

  const QualitySampleSnapshot({
    required this.id,
    this.batchId,
    this.batchCode,
    required this.sampleNo,
    required this.status,
    this.sampledAt,
    this.results = const [],
  });

  bool get isCompleted => status == 'completed';
  bool get hasOutOfSpec => results.any((item) => item.isWithinRange == false);

  @override
  List<Object?> get props => [
    id,
    batchId,
    batchCode,
    sampleNo,
    status,
    sampledAt,
    results,
  ];
}

class QualityDecisionLine extends Equatable {
  final int id;
  final int batchId;
  final String decision;
  final String batchCode;
  final int acceptedBags;
  final int rejectedBags;
  final String disposition;

  const QualityDecisionLine({
    required this.id,
    required this.batchId,
    required this.decision,
    this.batchCode = '',
    required this.acceptedBags,
    required this.rejectedBags,
    required this.disposition,
  });

  bool get isOnHold => rejectedBags > 0 && disposition == 'hold';

  @override
  List<Object?> get props => [
    id,
    batchId,
    batchCode,
    decision,
    acceptedBags,
    rejectedBags,
    disposition,
  ];
}

class QualityDecisionRevision extends Equatable {
  final int revisionNumber;
  final int? checkedBy;
  final DateTime? checkedAt;
  final String comments;
  final List<QualityDecisionLine> lines;

  const QualityDecisionRevision({
    required this.revisionNumber,
    this.checkedBy,
    this.checkedAt,
    required this.comments,
    this.lines = const [],
  });

  @override
  List<Object?> get props => [
    revisionNumber,
    checkedBy,
    checkedAt,
    comments,
    lines,
  ];
}

class ProductQualityDecision extends Equatable {
  final int id;
  final int productionOrderId;
  final String overallDecision;
  final int currentRevision;
  final String checkedByName;
  final DateTime? checkedAt;
  final String comments;
  final List<QualityDecisionRevision> revisions;

  const ProductQualityDecision({
    required this.id,
    required this.productionOrderId,
    required this.overallDecision,
    required this.currentRevision,
    required this.checkedByName,
    this.checkedAt,
    required this.comments,
    this.revisions = const [],
  });

  QualityDecisionRevision? get latestRevision {
    for (final revision in revisions.reversed) {
      if (revision.revisionNumber == currentRevision) return revision;
    }
    return revisions.isEmpty ? null : revisions.last;
  }

  @override
  List<Object?> get props => [
    id,
    productionOrderId,
    overallDecision,
    currentRevision,
    checkedByName,
    checkedAt,
    comments,
    revisions,
  ];
}

class ProductQualityWorkspace extends Equatable {
  final int productionOrderId;
  final String orderNo;
  final List<QualityFinishedBatch> batches;
  final List<QualitySampleSnapshot> samples;
  final List<ProductQualityDecision> decisions;
  final bool decisionLockedBySales;
  final List<QualityWorkflowBlocker> blockers;

  const ProductQualityWorkspace({
    required this.productionOrderId,
    required this.orderNo,
    this.batches = const [],
    this.samples = const [],
    this.decisions = const [],
    required this.decisionLockedBySales,
    this.blockers = const [],
  });

  List<QualityFinishedBatch> get readyBatches => batches
      .where(
        (batch) =>
            batch.undecidedBags > 0 &&
            (batch.sampleStatus == 'completed' ||
                (batch.sampleStatus == null &&
                    samples.any(
                      (sample) =>
                          sample.isCompleted &&
                          (sample.batchId == batch.id ||
                              (sample.batchId == null && batches.length == 1)),
                    ))),
      )
      .toList(growable: false);

  ProductQualityWorkspace forBatch(int? id) {
    if (id == null) return this;
    final selected = batches.where((batch) => batch.id == id).toList();
    final linked =
        decisions
            .where(
              (decision) => decision.revisions.any(
                (rev) => rev.lines.any((line) => line.batchId == id),
              ),
            )
            .toList()
          ..sort((a, b) => a.id.compareTo(b.id));
    return ProductQualityWorkspace(
      productionOrderId: productionOrderId,
      orderNo: orderNo,
      batches: selected,
      decisions: linked,
      samples: samples
          .where(
            (s) => s.batchId == id || s.batchId == null && batches.length == 1,
          )
          .toList(),
      decisionLockedBySales: decisionLockedBySales,
      blockers: blockers,
    );
  }

  Iterable<QualityFinishedBatch> decisionBatches(int? selectedId) {
    if (isRevision) {
      return batches.where(
        (batch) =>
            (selectedId == null || batch.id == selectedId) &&
            batch.revisableBags > 0 &&
            (decisions.length <= 1 ||
                currentDecision!.revisions.any(
                  (revision) =>
                      revision.lines.any((line) => line.batchId == batch.id),
                )),
      );
    }
    return readyBatches.where(
      (batch) => selectedId == null || batch.id == selectedId,
    );
  }

  bool get isRevision =>
      !batches.any((batch) => batch.undecidedBags > 0) &&
      currentDecision != null;

  bool get canCreateDecision => isRevision
      ? !decisionLockedBySales && blockers.isEmpty && batches.isNotEmpty
      : readyBatches.isNotEmpty;

  ProductQualityDecision? get currentDecision =>
      decisions.isEmpty ? null : decisions.last;

  @override
  List<Object?> get props => [
    productionOrderId,
    orderNo,
    batches,
    samples,
    decisions,
    decisionLockedBySales,
    blockers,
  ];
}

class QualityDecisionBatchDraft extends Equatable {
  final int batchId;
  final String lineDecision;
  final int affectedRemainingBags;
  final int acceptedBags;
  final int rejectedBags;
  final String rejectionReason;
  final String disposition;
  final String overrideReason;

  const QualityDecisionBatchDraft({
    required this.batchId,
    required this.lineDecision,
    required this.affectedRemainingBags,
    this.acceptedBags = 0,
    this.rejectedBags = 0,
    this.rejectionReason = '',
    this.disposition = 'hold',
    this.overrideReason = '',
  });

  bool get isValid {
    if (batchId <= 0 || affectedRemainingBags <= 0) return false;
    if (lineDecision == 'accepted') return rejectedBags == 0;
    if (lineDecision == 'rejected') {
      return acceptedBags == 0 && rejectionReason.trim().isNotEmpty;
    }
    return lineDecision == 'partial_rejected' &&
        acceptedBags > 0 &&
        rejectedBags > 0 &&
        acceptedBags + rejectedBags == affectedRemainingBags &&
        rejectionReason.trim().isNotEmpty;
  }

  @override
  List<Object?> get props => [
    batchId,
    lineDecision,
    affectedRemainingBags,
    acceptedBags,
    rejectedBags,
    rejectionReason,
    disposition,
    overrideReason,
  ];
}

class QualityDecisionDraft extends Equatable {
  final int productionOrderId;
  final String overallDecision;
  final List<QualityDecisionBatchDraft> lines;
  final String comments;

  final Map<int, String> exclusions;
  const QualityDecisionDraft({
    this.exclusions = const {},
    required this.productionOrderId,
    required this.overallDecision,
    required this.lines,
    this.comments = '',
  });

  bool get isValid =>
      productionOrderId > 0 &&
      const {
        'accepted',
        'partial_rejected',
        'rejected',
      }.contains(overallDecision) &&
      lines.isNotEmpty &&
      lines.every((line) => line.isValid);

  @override
  List<Object?> get props => [
    productionOrderId,
    overallDecision,
    lines,
    comments,
    exclusions,
  ];
}

class QualityBatchTrace extends Equatable {
  final String batchCode;
  final String product;
  final String status;
  final String qcStatus;
  final int totalBags;
  final int availableBags;
  final List<Map<String, dynamic>> phases;
  final List<Map<String, dynamic>> rawMaterialSources;
  final List<Map<String, dynamic>> qualityDecisions;
  final List<Map<String, dynamic>> customerAllocations;
  final bool cycleWarning;
  final String error;

  const QualityBatchTrace({
    required this.batchCode,
    required this.product,
    required this.status,
    required this.qcStatus,
    required this.totalBags,
    required this.availableBags,
    this.phases = const [],
    this.rawMaterialSources = const [],
    this.qualityDecisions = const [],
    this.customerAllocations = const [],
    this.cycleWarning = false,
    this.error = '',
  });

  @override
  List<Object?> get props => [
    batchCode,
    product,
    status,
    qcStatus,
    totalBags,
    availableBags,
    phases,
    rawMaterialSources,
    qualityDecisions,
    customerAllocations,
    cycleWarning,
    error,
  ];
}
