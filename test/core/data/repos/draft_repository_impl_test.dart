import 'dart:math';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/data/repos/draft_repository_impl.dart';
import 'package:flutter_pernit/core/database/app_database.dart';
import 'package:flutter_pernit/core/domain/entities/workflow_draft.dart';
import 'package:flutter_pernit/core/network/idempotency_interceptor.dart';

void main() {
  late AppDatabase database;
  late DraftRepositoryImpl repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DraftRepositoryImpl(
      database,
      IdempotencyKeyFactory(random: Random(7)),
    );
  });

  tearDown(() => database.close());

  test('isolates drafts by environment and user', () async {
    const devUser1 = DraftScope(environment: 'dev', userId: 1);
    const devUser2 = DraftScope(environment: 'dev', userId: 2);
    const prodUser1 = DraftScope(environment: 'prod', userId: 1);

    await repository.save(
      scope: devUser1,
      workflowType: 'purchase_order',
      entityKey: 'new',
      payload: const {'supplier': 12},
      masterSnapshot: const {'supplier_name': 'Supplier 12'},
      dirtyFields: const {'supplier'},
    );
    await repository.save(
      scope: devUser2,
      workflowType: 'purchase_order',
      entityKey: 'new',
      payload: const {'supplier': 22},
      masterSnapshot: const {},
      dirtyFields: const {'supplier'},
    );
    await repository.save(
      scope: prodUser1,
      workflowType: 'purchase_order',
      entityKey: 'new',
      payload: const {'supplier': 32},
      masterSnapshot: const {},
      dirtyFields: const {'supplier'},
    );

    expect((await repository.list(scope: devUser1)), hasLength(1));
    expect(
      (await repository.load(
        scope: devUser1,
        workflowType: 'purchase_order',
        entityKey: 'new',
      ))?.payload['supplier'],
      12,
    );
  });

  test(
    'autosave preserves identity, idempotency key, and attachments',
    () async {
      const scope = DraftScope(environment: 'dev', userId: 9);
      final first = await repository.save(
        scope: scope,
        workflowType: 'formula',
        entityKey: 'new',
        payload: const {'name': 'A'},
        masterSnapshot: const {},
        dirtyFields: const {'name'},
      );
      final attachment = await repository.addAttachment(
        draftId: first.id,
        fieldName: 'image',
        fileName: 'formula.jpg',
        mimeType: 'image/jpeg',
        content: Uint8List.fromList([1, 2, 3, 4]),
      );

      final updated = await repository.save(
        scope: scope,
        workflowType: 'formula',
        entityKey: 'new',
        payload: const {'name': 'B'},
        masterSnapshot: const {'product': 'Product A'},
        dirtyFields: const {'name', 'product'},
      );

      expect(updated.id, first.id);
      expect(updated.idempotencyKey, first.idempotencyKey);
      expect(updated.payloadHash, isNot(first.payloadHash));
      expect(updated.attachments.single.id, attachment.id);
      expect(updated.attachments.single.data, Uint8List.fromList([1, 2, 3, 4]));
    },
  );

  test(
    'stores native attachment metadata without duplicating file bytes',
    () async {
      const scope = DraftScope(environment: 'dev', userId: 3);
      final draft = await repository.save(
        scope: scope,
        workflowType: 'raw_receipt',
        entityKey: 'new',
        payload: const {},
        masterSnapshot: const {},
        dirtyFields: const {},
      );
      final attachment = await repository.addAttachment(
        draftId: draft.id,
        fieldName: 'invoice',
        fileName: 'invoice.jpg',
        mimeType: 'image/jpeg',
        content: Uint8List.fromList([8, 9]),
        localPath: r'C:\drafts\invoice.jpg',
      );

      expect(attachment.sizeBytes, 2);
      expect(attachment.sha256, hasLength(64));
      expect(attachment.data, isNull);
      expect(attachment.localPath, r'C:\drafts\invoice.jpg');
    },
  );

  test('discard cascades to draft attachments', () async {
    const scope = DraftScope(environment: 'dev', userId: 4);
    final draft = await repository.save(
      scope: scope,
      workflowType: 'production_order',
      entityKey: '44',
      payload: const {'quantity': '1000'},
      masterSnapshot: const {},
      dirtyFields: const {'quantity'},
    );
    await repository.addAttachment(
      draftId: draft.id,
      fieldName: 'evidence',
      fileName: 'evidence.jpg',
      mimeType: 'image/jpeg',
      content: Uint8List.fromList([5]),
    );

    await repository.discard(draft.id);

    expect(
      await repository.load(
        scope: scope,
        workflowType: 'production_order',
        entityKey: '44',
      ),
      isNull,
    );
    expect(await database.select(database.draftAttachments).get(), isEmpty);
  });
}
