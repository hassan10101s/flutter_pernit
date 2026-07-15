import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../config/env_config.dart';

part 'app_database.g.dart';

class WorkflowDrafts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get environment => text()();
  IntColumn get userId => integer()();
  TextColumn get workflowType => text()();
  TextColumn get entityKey => text()();
  TextColumn get payloadJson => text()();
  TextColumn get masterSnapshotJson =>
      text().withDefault(const Constant('{}'))();
  TextColumn get dirtyFieldsJson => text().withDefault(const Constant('[]'))();
  TextColumn get payloadHash => text()();
  TextColumn get idempotencyKey => text()();
  IntColumn get draftSchemaVersion =>
      integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {environment, userId, workflowType, entityKey},
  ];
}

class DraftAttachments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get draftId =>
      integer().references(WorkflowDrafts, #id, onDelete: KeyAction.cascade)();
  TextColumn get fieldName => text()();
  TextColumn get fileName => text()();
  TextColumn get mimeType => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get sha256 => text()();
  BlobColumn get data => blob().nullable()();
  TextColumn get localPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(tables: [WorkflowDrafts, DraftAttachments])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.defaults(EnvConfig envConfig)
    : super(
        driftDatabase(
          name: 'pernit_${envConfig.environmentName}_drafts',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.dart.js'),
          ),
        ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // Every future schema version must add an explicit, data-preserving
      // migration here. Drafts are never silently dropped during an upgrade.
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
