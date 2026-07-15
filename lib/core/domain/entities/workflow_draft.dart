import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class DraftScope extends Equatable {
  final String environment;
  final int userId;

  const DraftScope({required this.environment, required this.userId});

  @override
  List<Object?> get props => [environment, userId];
}

class WorkflowDraft extends Equatable {
  final int id;
  final DraftScope scope;
  final String workflowType;
  final String entityKey;
  final Map<String, Object?> payload;
  final Map<String, Object?> masterSnapshot;
  final Set<String> dirtyFields;
  final String payloadHash;
  final String idempotencyKey;
  final int schemaVersion;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<DraftAttachment> attachments;

  const WorkflowDraft({
    required this.id,
    required this.scope,
    required this.workflowType,
    required this.entityKey,
    required this.payload,
    required this.masterSnapshot,
    required this.dirtyFields,
    required this.payloadHash,
    required this.idempotencyKey,
    required this.schemaVersion,
    required this.createdAt,
    required this.updatedAt,
    this.attachments = const [],
  });

  @override
  List<Object?> get props => [
    id,
    scope,
    workflowType,
    entityKey,
    payload,
    masterSnapshot,
    dirtyFields,
    payloadHash,
    idempotencyKey,
    schemaVersion,
    createdAt,
    updatedAt,
    attachments,
  ];
}

class DraftAttachment extends Equatable {
  final int id;
  final int draftId;
  final String fieldName;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final String sha256;
  final Uint8List? data;
  final String? localPath;
  final DateTime createdAt;

  const DraftAttachment({
    required this.id,
    required this.draftId,
    required this.fieldName,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.sha256,
    required this.createdAt,
    this.data,
    this.localPath,
  });

  @override
  List<Object?> get props => [
    id,
    draftId,
    fieldName,
    fileName,
    mimeType,
    sizeBytes,
    sha256,
    data,
    localPath,
    createdAt,
  ];
}
