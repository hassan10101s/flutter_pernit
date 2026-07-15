import 'dart:typed_data';

import '../entities/workflow_draft.dart';

abstract class DraftRepository {
  Future<WorkflowDraft> save({
    required DraftScope scope,
    required String workflowType,
    required String entityKey,
    required Map<String, Object?> payload,
    required Map<String, Object?> masterSnapshot,
    required Set<String> dirtyFields,
    int schemaVersion = 1,
  });

  Future<WorkflowDraft?> load({
    required DraftScope scope,
    required String workflowType,
    required String entityKey,
  });

  Future<List<WorkflowDraft>> list({
    required DraftScope scope,
    String? workflowType,
  });

  Future<DraftAttachment> addAttachment({
    required int draftId,
    required String fieldName,
    required String fileName,
    required String mimeType,
    required Uint8List content,
    String? localPath,
  });

  Future<void> removeAttachment(int attachmentId);

  /// Call only after the server confirms a successful submission, or after an
  /// explicit discard action from the user.
  Future<void> discard(int draftId);
}
