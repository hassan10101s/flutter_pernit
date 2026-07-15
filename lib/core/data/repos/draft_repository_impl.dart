import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../../domain/entities/workflow_draft.dart' as domain;
import '../../domain/repos/draft_repository.dart';
import '../../network/idempotency_interceptor.dart';

class DraftRepositoryImpl implements DraftRepository {
  final AppDatabase _database;
  final IdempotencyKeyFactory _keyFactory;

  DraftRepositoryImpl(this._database, this._keyFactory);

  @override
  Future<domain.WorkflowDraft> save({
    required domain.DraftScope scope,
    required String workflowType,
    required String entityKey,
    required Map<String, Object?> payload,
    required Map<String, Object?> masterSnapshot,
    required Set<String> dirtyFields,
    int schemaVersion = 1,
  }) async {
    final normalizedWorkflow = _required(workflowType, 'workflowType');
    final normalizedEntity = _required(entityKey, 'entityKey');
    final payloadJson = jsonEncode(payload);
    final payloadHash = sha256.convert(utf8.encode(payloadJson)).toString();
    final existing = await _findRow(
      scope: scope,
      workflowType: normalizedWorkflow,
      entityKey: normalizedEntity,
    );
    final now = DateTime.now().toUtc();
    final idempotencyKey =
        existing?.idempotencyKey ?? _keyFactory.startOperation().key;

    late final int id;
    if (existing == null) {
      id = await _database
          .into(_database.workflowDrafts)
          .insert(
            WorkflowDraftsCompanion.insert(
              environment: scope.environment,
              userId: scope.userId,
              workflowType: normalizedWorkflow,
              entityKey: normalizedEntity,
              payloadJson: payloadJson,
              masterSnapshotJson: Value(jsonEncode(masterSnapshot)),
              dirtyFieldsJson: Value(jsonEncode(dirtyFields.toList()..sort())),
              payloadHash: payloadHash,
              idempotencyKey: idempotencyKey,
              draftSchemaVersion: Value(schemaVersion),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      id = existing.id;
      await (_database.update(
        _database.workflowDrafts,
      )..where((row) => row.id.equals(existing.id))).write(
        WorkflowDraftsCompanion(
          payloadJson: Value(payloadJson),
          masterSnapshotJson: Value(jsonEncode(masterSnapshot)),
          dirtyFieldsJson: Value(jsonEncode(dirtyFields.toList()..sort())),
          payloadHash: Value(payloadHash),
          draftSchemaVersion: Value(schemaVersion),
          updatedAt: Value(now),
        ),
      );
    }

    return (await _loadById(id))!;
  }

  @override
  Future<domain.WorkflowDraft?> load({
    required domain.DraftScope scope,
    required String workflowType,
    required String entityKey,
  }) async {
    final row = await _findRow(
      scope: scope,
      workflowType: workflowType,
      entityKey: entityKey,
    );
    return row == null ? null : _loadById(row.id);
  }

  @override
  Future<List<domain.WorkflowDraft>> list({
    required domain.DraftScope scope,
    String? workflowType,
  }) async {
    final query = _database.select(_database.workflowDrafts)
      ..where(
        (row) =>
            row.environment.equals(scope.environment) &
            row.userId.equals(scope.userId),
      )
      ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]);
    if (workflowType != null) {
      query.where((row) => row.workflowType.equals(workflowType));
    }
    final rows = await query.get();
    return Future.wait(
      rows.map((row) => _loadById(row.id)),
    ).then((values) => values.whereType<domain.WorkflowDraft>().toList());
  }

  @override
  Future<domain.DraftAttachment> addAttachment({
    required int draftId,
    required String fieldName,
    required String fileName,
    required String mimeType,
    required Uint8List content,
    String? localPath,
  }) async {
    final digest = sha256.convert(content).toString();
    final persistedData = localPath == null ? content : null;
    final id = await _database
        .into(_database.draftAttachments)
        .insert(
          DraftAttachmentsCompanion.insert(
            draftId: draftId,
            fieldName: _required(fieldName, 'fieldName'),
            fileName: _required(fileName, 'fileName'),
            mimeType: _required(mimeType, 'mimeType'),
            sizeBytes: content.length,
            sha256: digest,
            data: Value(persistedData),
            localPath: Value(localPath),
            createdAt: DateTime.now().toUtc(),
          ),
        );
    final row = await (_database.select(
      _database.draftAttachments,
    )..where((item) => item.id.equals(id))).getSingle();
    return _mapAttachment(row);
  }

  @override
  Future<void> removeAttachment(int attachmentId) async {
    await (_database.delete(
      _database.draftAttachments,
    )..where((row) => row.id.equals(attachmentId))).go();
  }

  @override
  Future<void> discard(int draftId) async {
    await (_database.delete(
      _database.workflowDrafts,
    )..where((row) => row.id.equals(draftId))).go();
  }

  Future<WorkflowDraft?> _findRow({
    required domain.DraftScope scope,
    required String workflowType,
    required String entityKey,
  }) {
    return (_database.select(_database.workflowDrafts)..where(
          (row) =>
              row.environment.equals(scope.environment) &
              row.userId.equals(scope.userId) &
              row.workflowType.equals(workflowType) &
              row.entityKey.equals(entityKey),
        ))
        .getSingleOrNull();
  }

  Future<domain.WorkflowDraft?> _loadById(int id) async {
    final row = await (_database.select(
      _database.workflowDrafts,
    )..where((item) => item.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final attachments =
        await (_database.select(_database.draftAttachments)
              ..where((item) => item.draftId.equals(id))
              ..orderBy([(item) => OrderingTerm.asc(item.createdAt)]))
            .get();
    return domain.WorkflowDraft(
      id: row.id,
      scope: domain.DraftScope(
        environment: row.environment,
        userId: row.userId,
      ),
      workflowType: row.workflowType,
      entityKey: row.entityKey,
      payload: _decodeMap(row.payloadJson),
      masterSnapshot: _decodeMap(row.masterSnapshotJson),
      dirtyFields: _decodeStringSet(row.dirtyFieldsJson),
      payloadHash: row.payloadHash,
      idempotencyKey: row.idempotencyKey,
      schemaVersion: row.draftSchemaVersion,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      attachments: attachments.map(_mapAttachment).toList(),
    );
  }

  domain.DraftAttachment _mapAttachment(DraftAttachment row) {
    return domain.DraftAttachment(
      id: row.id,
      draftId: row.draftId,
      fieldName: row.fieldName,
      fileName: row.fileName,
      mimeType: row.mimeType,
      sizeBytes: row.sizeBytes,
      sha256: row.sha256,
      data: row.data,
      localPath: row.localPath,
      createdAt: row.createdAt,
    );
  }

  Map<String, Object?> _decodeMap(String source) {
    return Map<String, Object?>.from(jsonDecode(source) as Map);
  }

  Set<String> _decodeStringSet(String source) {
    return (jsonDecode(source) as List).map((value) => '$value').toSet();
  }

  String _required(String value, String name) {
    final normalized = value.trim();
    if (normalized.isEmpty) throw ArgumentError.value(value, name, 'required');
    return normalized;
  }
}
