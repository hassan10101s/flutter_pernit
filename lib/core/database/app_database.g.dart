// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WorkflowDraftsTable extends WorkflowDrafts
    with TableInfo<$WorkflowDraftsTable, WorkflowDraft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkflowDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _environmentMeta = const VerificationMeta(
    'environment',
  );
  @override
  late final GeneratedColumn<String> environment = GeneratedColumn<String>(
    'environment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workflowTypeMeta = const VerificationMeta(
    'workflowType',
  );
  @override
  late final GeneratedColumn<String> workflowType = GeneratedColumn<String>(
    'workflow_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityKeyMeta = const VerificationMeta(
    'entityKey',
  );
  @override
  late final GeneratedColumn<String> entityKey = GeneratedColumn<String>(
    'entity_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _masterSnapshotJsonMeta =
      const VerificationMeta('masterSnapshotJson');
  @override
  late final GeneratedColumn<String> masterSnapshotJson =
      GeneratedColumn<String>(
        'master_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _dirtyFieldsJsonMeta = const VerificationMeta(
    'dirtyFieldsJson',
  );
  @override
  late final GeneratedColumn<String> dirtyFieldsJson = GeneratedColumn<String>(
    'dirty_fields_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _payloadHashMeta = const VerificationMeta(
    'payloadHash',
  );
  @override
  late final GeneratedColumn<String> payloadHash = GeneratedColumn<String>(
    'payload_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _draftSchemaVersionMeta =
      const VerificationMeta('draftSchemaVersion');
  @override
  late final GeneratedColumn<int> draftSchemaVersion = GeneratedColumn<int>(
    'draft_schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    environment,
    userId,
    workflowType,
    entityKey,
    payloadJson,
    masterSnapshotJson,
    dirtyFieldsJson,
    payloadHash,
    idempotencyKey,
    draftSchemaVersion,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workflow_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkflowDraft> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('environment')) {
      context.handle(
        _environmentMeta,
        environment.isAcceptableOrUnknown(
          data['environment']!,
          _environmentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_environmentMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('workflow_type')) {
      context.handle(
        _workflowTypeMeta,
        workflowType.isAcceptableOrUnknown(
          data['workflow_type']!,
          _workflowTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workflowTypeMeta);
    }
    if (data.containsKey('entity_key')) {
      context.handle(
        _entityKeyMeta,
        entityKey.isAcceptableOrUnknown(data['entity_key']!, _entityKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_entityKeyMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('master_snapshot_json')) {
      context.handle(
        _masterSnapshotJsonMeta,
        masterSnapshotJson.isAcceptableOrUnknown(
          data['master_snapshot_json']!,
          _masterSnapshotJsonMeta,
        ),
      );
    }
    if (data.containsKey('dirty_fields_json')) {
      context.handle(
        _dirtyFieldsJsonMeta,
        dirtyFieldsJson.isAcceptableOrUnknown(
          data['dirty_fields_json']!,
          _dirtyFieldsJsonMeta,
        ),
      );
    }
    if (data.containsKey('payload_hash')) {
      context.handle(
        _payloadHashMeta,
        payloadHash.isAcceptableOrUnknown(
          data['payload_hash']!,
          _payloadHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadHashMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('draft_schema_version')) {
      context.handle(
        _draftSchemaVersionMeta,
        draftSchemaVersion.isAcceptableOrUnknown(
          data['draft_schema_version']!,
          _draftSchemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {environment, userId, workflowType, entityKey},
  ];
  @override
  WorkflowDraft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkflowDraft(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      environment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}environment'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      workflowType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workflow_type'],
      )!,
      entityKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_key'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      masterSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}master_snapshot_json'],
      )!,
      dirtyFieldsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dirty_fields_json'],
      )!,
      payloadHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_hash'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      draftSchemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}draft_schema_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WorkflowDraftsTable createAlias(String alias) {
    return $WorkflowDraftsTable(attachedDatabase, alias);
  }
}

class WorkflowDraft extends DataClass implements Insertable<WorkflowDraft> {
  final int id;
  final String environment;
  final int userId;
  final String workflowType;
  final String entityKey;
  final String payloadJson;
  final String masterSnapshotJson;
  final String dirtyFieldsJson;
  final String payloadHash;
  final String idempotencyKey;
  final int draftSchemaVersion;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WorkflowDraft({
    required this.id,
    required this.environment,
    required this.userId,
    required this.workflowType,
    required this.entityKey,
    required this.payloadJson,
    required this.masterSnapshotJson,
    required this.dirtyFieldsJson,
    required this.payloadHash,
    required this.idempotencyKey,
    required this.draftSchemaVersion,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['environment'] = Variable<String>(environment);
    map['user_id'] = Variable<int>(userId);
    map['workflow_type'] = Variable<String>(workflowType);
    map['entity_key'] = Variable<String>(entityKey);
    map['payload_json'] = Variable<String>(payloadJson);
    map['master_snapshot_json'] = Variable<String>(masterSnapshotJson);
    map['dirty_fields_json'] = Variable<String>(dirtyFieldsJson);
    map['payload_hash'] = Variable<String>(payloadHash);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['draft_schema_version'] = Variable<int>(draftSchemaVersion);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WorkflowDraftsCompanion toCompanion(bool nullToAbsent) {
    return WorkflowDraftsCompanion(
      id: Value(id),
      environment: Value(environment),
      userId: Value(userId),
      workflowType: Value(workflowType),
      entityKey: Value(entityKey),
      payloadJson: Value(payloadJson),
      masterSnapshotJson: Value(masterSnapshotJson),
      dirtyFieldsJson: Value(dirtyFieldsJson),
      payloadHash: Value(payloadHash),
      idempotencyKey: Value(idempotencyKey),
      draftSchemaVersion: Value(draftSchemaVersion),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WorkflowDraft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkflowDraft(
      id: serializer.fromJson<int>(json['id']),
      environment: serializer.fromJson<String>(json['environment']),
      userId: serializer.fromJson<int>(json['userId']),
      workflowType: serializer.fromJson<String>(json['workflowType']),
      entityKey: serializer.fromJson<String>(json['entityKey']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      masterSnapshotJson: serializer.fromJson<String>(
        json['masterSnapshotJson'],
      ),
      dirtyFieldsJson: serializer.fromJson<String>(json['dirtyFieldsJson']),
      payloadHash: serializer.fromJson<String>(json['payloadHash']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      draftSchemaVersion: serializer.fromJson<int>(json['draftSchemaVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'environment': serializer.toJson<String>(environment),
      'userId': serializer.toJson<int>(userId),
      'workflowType': serializer.toJson<String>(workflowType),
      'entityKey': serializer.toJson<String>(entityKey),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'masterSnapshotJson': serializer.toJson<String>(masterSnapshotJson),
      'dirtyFieldsJson': serializer.toJson<String>(dirtyFieldsJson),
      'payloadHash': serializer.toJson<String>(payloadHash),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'draftSchemaVersion': serializer.toJson<int>(draftSchemaVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WorkflowDraft copyWith({
    int? id,
    String? environment,
    int? userId,
    String? workflowType,
    String? entityKey,
    String? payloadJson,
    String? masterSnapshotJson,
    String? dirtyFieldsJson,
    String? payloadHash,
    String? idempotencyKey,
    int? draftSchemaVersion,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => WorkflowDraft(
    id: id ?? this.id,
    environment: environment ?? this.environment,
    userId: userId ?? this.userId,
    workflowType: workflowType ?? this.workflowType,
    entityKey: entityKey ?? this.entityKey,
    payloadJson: payloadJson ?? this.payloadJson,
    masterSnapshotJson: masterSnapshotJson ?? this.masterSnapshotJson,
    dirtyFieldsJson: dirtyFieldsJson ?? this.dirtyFieldsJson,
    payloadHash: payloadHash ?? this.payloadHash,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    draftSchemaVersion: draftSchemaVersion ?? this.draftSchemaVersion,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WorkflowDraft copyWithCompanion(WorkflowDraftsCompanion data) {
    return WorkflowDraft(
      id: data.id.present ? data.id.value : this.id,
      environment: data.environment.present
          ? data.environment.value
          : this.environment,
      userId: data.userId.present ? data.userId.value : this.userId,
      workflowType: data.workflowType.present
          ? data.workflowType.value
          : this.workflowType,
      entityKey: data.entityKey.present ? data.entityKey.value : this.entityKey,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      masterSnapshotJson: data.masterSnapshotJson.present
          ? data.masterSnapshotJson.value
          : this.masterSnapshotJson,
      dirtyFieldsJson: data.dirtyFieldsJson.present
          ? data.dirtyFieldsJson.value
          : this.dirtyFieldsJson,
      payloadHash: data.payloadHash.present
          ? data.payloadHash.value
          : this.payloadHash,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      draftSchemaVersion: data.draftSchemaVersion.present
          ? data.draftSchemaVersion.value
          : this.draftSchemaVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkflowDraft(')
          ..write('id: $id, ')
          ..write('environment: $environment, ')
          ..write('userId: $userId, ')
          ..write('workflowType: $workflowType, ')
          ..write('entityKey: $entityKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('masterSnapshotJson: $masterSnapshotJson, ')
          ..write('dirtyFieldsJson: $dirtyFieldsJson, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('draftSchemaVersion: $draftSchemaVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    environment,
    userId,
    workflowType,
    entityKey,
    payloadJson,
    masterSnapshotJson,
    dirtyFieldsJson,
    payloadHash,
    idempotencyKey,
    draftSchemaVersion,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkflowDraft &&
          other.id == this.id &&
          other.environment == this.environment &&
          other.userId == this.userId &&
          other.workflowType == this.workflowType &&
          other.entityKey == this.entityKey &&
          other.payloadJson == this.payloadJson &&
          other.masterSnapshotJson == this.masterSnapshotJson &&
          other.dirtyFieldsJson == this.dirtyFieldsJson &&
          other.payloadHash == this.payloadHash &&
          other.idempotencyKey == this.idempotencyKey &&
          other.draftSchemaVersion == this.draftSchemaVersion &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WorkflowDraftsCompanion extends UpdateCompanion<WorkflowDraft> {
  final Value<int> id;
  final Value<String> environment;
  final Value<int> userId;
  final Value<String> workflowType;
  final Value<String> entityKey;
  final Value<String> payloadJson;
  final Value<String> masterSnapshotJson;
  final Value<String> dirtyFieldsJson;
  final Value<String> payloadHash;
  final Value<String> idempotencyKey;
  final Value<int> draftSchemaVersion;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const WorkflowDraftsCompanion({
    this.id = const Value.absent(),
    this.environment = const Value.absent(),
    this.userId = const Value.absent(),
    this.workflowType = const Value.absent(),
    this.entityKey = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.masterSnapshotJson = const Value.absent(),
    this.dirtyFieldsJson = const Value.absent(),
    this.payloadHash = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.draftSchemaVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  WorkflowDraftsCompanion.insert({
    this.id = const Value.absent(),
    required String environment,
    required int userId,
    required String workflowType,
    required String entityKey,
    required String payloadJson,
    this.masterSnapshotJson = const Value.absent(),
    this.dirtyFieldsJson = const Value.absent(),
    required String payloadHash,
    required String idempotencyKey,
    this.draftSchemaVersion = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : environment = Value(environment),
       userId = Value(userId),
       workflowType = Value(workflowType),
       entityKey = Value(entityKey),
       payloadJson = Value(payloadJson),
       payloadHash = Value(payloadHash),
       idempotencyKey = Value(idempotencyKey),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WorkflowDraft> custom({
    Expression<int>? id,
    Expression<String>? environment,
    Expression<int>? userId,
    Expression<String>? workflowType,
    Expression<String>? entityKey,
    Expression<String>? payloadJson,
    Expression<String>? masterSnapshotJson,
    Expression<String>? dirtyFieldsJson,
    Expression<String>? payloadHash,
    Expression<String>? idempotencyKey,
    Expression<int>? draftSchemaVersion,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (environment != null) 'environment': environment,
      if (userId != null) 'user_id': userId,
      if (workflowType != null) 'workflow_type': workflowType,
      if (entityKey != null) 'entity_key': entityKey,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (masterSnapshotJson != null)
        'master_snapshot_json': masterSnapshotJson,
      if (dirtyFieldsJson != null) 'dirty_fields_json': dirtyFieldsJson,
      if (payloadHash != null) 'payload_hash': payloadHash,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (draftSchemaVersion != null)
        'draft_schema_version': draftSchemaVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  WorkflowDraftsCompanion copyWith({
    Value<int>? id,
    Value<String>? environment,
    Value<int>? userId,
    Value<String>? workflowType,
    Value<String>? entityKey,
    Value<String>? payloadJson,
    Value<String>? masterSnapshotJson,
    Value<String>? dirtyFieldsJson,
    Value<String>? payloadHash,
    Value<String>? idempotencyKey,
    Value<int>? draftSchemaVersion,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return WorkflowDraftsCompanion(
      id: id ?? this.id,
      environment: environment ?? this.environment,
      userId: userId ?? this.userId,
      workflowType: workflowType ?? this.workflowType,
      entityKey: entityKey ?? this.entityKey,
      payloadJson: payloadJson ?? this.payloadJson,
      masterSnapshotJson: masterSnapshotJson ?? this.masterSnapshotJson,
      dirtyFieldsJson: dirtyFieldsJson ?? this.dirtyFieldsJson,
      payloadHash: payloadHash ?? this.payloadHash,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      draftSchemaVersion: draftSchemaVersion ?? this.draftSchemaVersion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (environment.present) {
      map['environment'] = Variable<String>(environment.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (workflowType.present) {
      map['workflow_type'] = Variable<String>(workflowType.value);
    }
    if (entityKey.present) {
      map['entity_key'] = Variable<String>(entityKey.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (masterSnapshotJson.present) {
      map['master_snapshot_json'] = Variable<String>(masterSnapshotJson.value);
    }
    if (dirtyFieldsJson.present) {
      map['dirty_fields_json'] = Variable<String>(dirtyFieldsJson.value);
    }
    if (payloadHash.present) {
      map['payload_hash'] = Variable<String>(payloadHash.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (draftSchemaVersion.present) {
      map['draft_schema_version'] = Variable<int>(draftSchemaVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkflowDraftsCompanion(')
          ..write('id: $id, ')
          ..write('environment: $environment, ')
          ..write('userId: $userId, ')
          ..write('workflowType: $workflowType, ')
          ..write('entityKey: $entityKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('masterSnapshotJson: $masterSnapshotJson, ')
          ..write('dirtyFieldsJson: $dirtyFieldsJson, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('draftSchemaVersion: $draftSchemaVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DraftAttachmentsTable extends DraftAttachments
    with TableInfo<$DraftAttachmentsTable, DraftAttachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftAttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _draftIdMeta = const VerificationMeta(
    'draftId',
  );
  @override
  late final GeneratedColumn<int> draftId = GeneratedColumn<int>(
    'draft_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workflow_drafts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fieldNameMeta = const VerificationMeta(
    'fieldName',
  );
  @override
  late final GeneratedColumn<String> fieldName = GeneratedColumn<String>(
    'field_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<Uint8List> data = GeneratedColumn<Uint8List>(
    'data',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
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
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftAttachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('draft_id')) {
      context.handle(
        _draftIdMeta,
        draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta),
      );
    } else if (isInserting) {
      context.missing(_draftIdMeta);
    }
    if (data.containsKey('field_name')) {
      context.handle(
        _fieldNameMeta,
        fieldName.isAcceptableOrUnknown(data['field_name']!, _fieldNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldNameMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DraftAttachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftAttachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      draftId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}draft_id'],
      )!,
      fieldName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_name'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}data'],
      ),
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DraftAttachmentsTable createAlias(String alias) {
    return $DraftAttachmentsTable(attachedDatabase, alias);
  }
}

class DraftAttachment extends DataClass implements Insertable<DraftAttachment> {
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
    this.data,
    this.localPath,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['draft_id'] = Variable<int>(draftId);
    map['field_name'] = Variable<String>(fieldName);
    map['file_name'] = Variable<String>(fileName);
    map['mime_type'] = Variable<String>(mimeType);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['sha256'] = Variable<String>(sha256);
    if (!nullToAbsent || data != null) {
      map['data'] = Variable<Uint8List>(data);
    }
    if (!nullToAbsent || localPath != null) {
      map['local_path'] = Variable<String>(localPath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DraftAttachmentsCompanion toCompanion(bool nullToAbsent) {
    return DraftAttachmentsCompanion(
      id: Value(id),
      draftId: Value(draftId),
      fieldName: Value(fieldName),
      fileName: Value(fileName),
      mimeType: Value(mimeType),
      sizeBytes: Value(sizeBytes),
      sha256: Value(sha256),
      data: data == null && nullToAbsent ? const Value.absent() : Value(data),
      localPath: localPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPath),
      createdAt: Value(createdAt),
    );
  }

  factory DraftAttachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftAttachment(
      id: serializer.fromJson<int>(json['id']),
      draftId: serializer.fromJson<int>(json['draftId']),
      fieldName: serializer.fromJson<String>(json['fieldName']),
      fileName: serializer.fromJson<String>(json['fileName']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      data: serializer.fromJson<Uint8List?>(json['data']),
      localPath: serializer.fromJson<String?>(json['localPath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'draftId': serializer.toJson<int>(draftId),
      'fieldName': serializer.toJson<String>(fieldName),
      'fileName': serializer.toJson<String>(fileName),
      'mimeType': serializer.toJson<String>(mimeType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'sha256': serializer.toJson<String>(sha256),
      'data': serializer.toJson<Uint8List?>(data),
      'localPath': serializer.toJson<String?>(localPath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DraftAttachment copyWith({
    int? id,
    int? draftId,
    String? fieldName,
    String? fileName,
    String? mimeType,
    int? sizeBytes,
    String? sha256,
    Value<Uint8List?> data = const Value.absent(),
    Value<String?> localPath = const Value.absent(),
    DateTime? createdAt,
  }) => DraftAttachment(
    id: id ?? this.id,
    draftId: draftId ?? this.draftId,
    fieldName: fieldName ?? this.fieldName,
    fileName: fileName ?? this.fileName,
    mimeType: mimeType ?? this.mimeType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    sha256: sha256 ?? this.sha256,
    data: data.present ? data.value : this.data,
    localPath: localPath.present ? localPath.value : this.localPath,
    createdAt: createdAt ?? this.createdAt,
  );
  DraftAttachment copyWithCompanion(DraftAttachmentsCompanion data) {
    return DraftAttachment(
      id: data.id.present ? data.id.value : this.id,
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      fieldName: data.fieldName.present ? data.fieldName.value : this.fieldName,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      data: data.data.present ? data.data.value : this.data,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftAttachment(')
          ..write('id: $id, ')
          ..write('draftId: $draftId, ')
          ..write('fieldName: $fieldName, ')
          ..write('fileName: $fileName, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('data: $data, ')
          ..write('localPath: $localPath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    draftId,
    fieldName,
    fileName,
    mimeType,
    sizeBytes,
    sha256,
    $driftBlobEquality.hash(data),
    localPath,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftAttachment &&
          other.id == this.id &&
          other.draftId == this.draftId &&
          other.fieldName == this.fieldName &&
          other.fileName == this.fileName &&
          other.mimeType == this.mimeType &&
          other.sizeBytes == this.sizeBytes &&
          other.sha256 == this.sha256 &&
          $driftBlobEquality.equals(other.data, this.data) &&
          other.localPath == this.localPath &&
          other.createdAt == this.createdAt);
}

class DraftAttachmentsCompanion extends UpdateCompanion<DraftAttachment> {
  final Value<int> id;
  final Value<int> draftId;
  final Value<String> fieldName;
  final Value<String> fileName;
  final Value<String> mimeType;
  final Value<int> sizeBytes;
  final Value<String> sha256;
  final Value<Uint8List?> data;
  final Value<String?> localPath;
  final Value<DateTime> createdAt;
  const DraftAttachmentsCompanion({
    this.id = const Value.absent(),
    this.draftId = const Value.absent(),
    this.fieldName = const Value.absent(),
    this.fileName = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.data = const Value.absent(),
    this.localPath = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DraftAttachmentsCompanion.insert({
    this.id = const Value.absent(),
    required int draftId,
    required String fieldName,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
    required String sha256,
    this.data = const Value.absent(),
    this.localPath = const Value.absent(),
    required DateTime createdAt,
  }) : draftId = Value(draftId),
       fieldName = Value(fieldName),
       fileName = Value(fileName),
       mimeType = Value(mimeType),
       sizeBytes = Value(sizeBytes),
       sha256 = Value(sha256),
       createdAt = Value(createdAt);
  static Insertable<DraftAttachment> custom({
    Expression<int>? id,
    Expression<int>? draftId,
    Expression<String>? fieldName,
    Expression<String>? fileName,
    Expression<String>? mimeType,
    Expression<int>? sizeBytes,
    Expression<String>? sha256,
    Expression<Uint8List>? data,
    Expression<String>? localPath,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (draftId != null) 'draft_id': draftId,
      if (fieldName != null) 'field_name': fieldName,
      if (fileName != null) 'file_name': fileName,
      if (mimeType != null) 'mime_type': mimeType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (sha256 != null) 'sha256': sha256,
      if (data != null) 'data': data,
      if (localPath != null) 'local_path': localPath,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DraftAttachmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? draftId,
    Value<String>? fieldName,
    Value<String>? fileName,
    Value<String>? mimeType,
    Value<int>? sizeBytes,
    Value<String>? sha256,
    Value<Uint8List?>? data,
    Value<String?>? localPath,
    Value<DateTime>? createdAt,
  }) {
    return DraftAttachmentsCompanion(
      id: id ?? this.id,
      draftId: draftId ?? this.draftId,
      fieldName: fieldName ?? this.fieldName,
      fileName: fileName ?? this.fileName,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      sha256: sha256 ?? this.sha256,
      data: data ?? this.data,
      localPath: localPath ?? this.localPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (draftId.present) {
      map['draft_id'] = Variable<int>(draftId.value);
    }
    if (fieldName.present) {
      map['field_name'] = Variable<String>(fieldName.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (data.present) {
      map['data'] = Variable<Uint8List>(data.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftAttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('draftId: $draftId, ')
          ..write('fieldName: $fieldName, ')
          ..write('fileName: $fileName, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('data: $data, ')
          ..write('localPath: $localPath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WorkflowDraftsTable workflowDrafts = $WorkflowDraftsTable(this);
  late final $DraftAttachmentsTable draftAttachments = $DraftAttachmentsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    workflowDrafts,
    draftAttachments,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workflow_drafts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('draft_attachments', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$WorkflowDraftsTableCreateCompanionBuilder =
    WorkflowDraftsCompanion Function({
      Value<int> id,
      required String environment,
      required int userId,
      required String workflowType,
      required String entityKey,
      required String payloadJson,
      Value<String> masterSnapshotJson,
      Value<String> dirtyFieldsJson,
      required String payloadHash,
      required String idempotencyKey,
      Value<int> draftSchemaVersion,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$WorkflowDraftsTableUpdateCompanionBuilder =
    WorkflowDraftsCompanion Function({
      Value<int> id,
      Value<String> environment,
      Value<int> userId,
      Value<String> workflowType,
      Value<String> entityKey,
      Value<String> payloadJson,
      Value<String> masterSnapshotJson,
      Value<String> dirtyFieldsJson,
      Value<String> payloadHash,
      Value<String> idempotencyKey,
      Value<int> draftSchemaVersion,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$WorkflowDraftsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkflowDraftsTable, WorkflowDraft> {
  $$WorkflowDraftsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$DraftAttachmentsTable, List<DraftAttachment>>
  _draftAttachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.draftAttachments,
    aliasName: 'workflow_drafts__id__draft_attachments__draft_id',
  );

  $$DraftAttachmentsTableProcessedTableManager get draftAttachmentsRefs {
    final manager = $$DraftAttachmentsTableTableManager(
      $_db,
      $_db.draftAttachments,
    ).filter((f) => f.draftId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _draftAttachmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkflowDraftsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkflowDraftsTable> {
  $$WorkflowDraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get environment => $composableBuilder(
    column: $table.environment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workflowType => $composableBuilder(
    column: $table.workflowType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityKey => $composableBuilder(
    column: $table.entityKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get masterSnapshotJson => $composableBuilder(
    column: $table.masterSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dirtyFieldsJson => $composableBuilder(
    column: $table.dirtyFieldsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get draftSchemaVersion => $composableBuilder(
    column: $table.draftSchemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> draftAttachmentsRefs(
    Expression<bool> Function($$DraftAttachmentsTableFilterComposer f) f,
  ) {
    final $$DraftAttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.draftAttachments,
      getReferencedColumn: (t) => t.draftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftAttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.draftAttachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkflowDraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkflowDraftsTable> {
  $$WorkflowDraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get environment => $composableBuilder(
    column: $table.environment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workflowType => $composableBuilder(
    column: $table.workflowType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityKey => $composableBuilder(
    column: $table.entityKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get masterSnapshotJson => $composableBuilder(
    column: $table.masterSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dirtyFieldsJson => $composableBuilder(
    column: $table.dirtyFieldsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get draftSchemaVersion => $composableBuilder(
    column: $table.draftSchemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkflowDraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkflowDraftsTable> {
  $$WorkflowDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get environment => $composableBuilder(
    column: $table.environment,
    builder: (column) => column,
  );

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get workflowType => $composableBuilder(
    column: $table.workflowType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityKey =>
      $composableBuilder(column: $table.entityKey, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get masterSnapshotJson => $composableBuilder(
    column: $table.masterSnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dirtyFieldsJson => $composableBuilder(
    column: $table.dirtyFieldsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get draftSchemaVersion => $composableBuilder(
    column: $table.draftSchemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> draftAttachmentsRefs<T extends Object>(
    Expression<T> Function($$DraftAttachmentsTableAnnotationComposer a) f,
  ) {
    final $$DraftAttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.draftAttachments,
      getReferencedColumn: (t) => t.draftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftAttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.draftAttachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkflowDraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkflowDraftsTable,
          WorkflowDraft,
          $$WorkflowDraftsTableFilterComposer,
          $$WorkflowDraftsTableOrderingComposer,
          $$WorkflowDraftsTableAnnotationComposer,
          $$WorkflowDraftsTableCreateCompanionBuilder,
          $$WorkflowDraftsTableUpdateCompanionBuilder,
          (WorkflowDraft, $$WorkflowDraftsTableReferences),
          WorkflowDraft,
          PrefetchHooks Function({bool draftAttachmentsRefs})
        > {
  $$WorkflowDraftsTableTableManager(
    _$AppDatabase db,
    $WorkflowDraftsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkflowDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkflowDraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkflowDraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> environment = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<String> workflowType = const Value.absent(),
                Value<String> entityKey = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> masterSnapshotJson = const Value.absent(),
                Value<String> dirtyFieldsJson = const Value.absent(),
                Value<String> payloadHash = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<int> draftSchemaVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => WorkflowDraftsCompanion(
                id: id,
                environment: environment,
                userId: userId,
                workflowType: workflowType,
                entityKey: entityKey,
                payloadJson: payloadJson,
                masterSnapshotJson: masterSnapshotJson,
                dirtyFieldsJson: dirtyFieldsJson,
                payloadHash: payloadHash,
                idempotencyKey: idempotencyKey,
                draftSchemaVersion: draftSchemaVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String environment,
                required int userId,
                required String workflowType,
                required String entityKey,
                required String payloadJson,
                Value<String> masterSnapshotJson = const Value.absent(),
                Value<String> dirtyFieldsJson = const Value.absent(),
                required String payloadHash,
                required String idempotencyKey,
                Value<int> draftSchemaVersion = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => WorkflowDraftsCompanion.insert(
                id: id,
                environment: environment,
                userId: userId,
                workflowType: workflowType,
                entityKey: entityKey,
                payloadJson: payloadJson,
                masterSnapshotJson: masterSnapshotJson,
                dirtyFieldsJson: dirtyFieldsJson,
                payloadHash: payloadHash,
                idempotencyKey: idempotencyKey,
                draftSchemaVersion: draftSchemaVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WorkflowDraftsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({draftAttachmentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (draftAttachmentsRefs) db.draftAttachments,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (draftAttachmentsRefs)
                    await $_getPrefetchedData<
                      WorkflowDraft,
                      $WorkflowDraftsTable,
                      DraftAttachment
                    >(
                      currentTable: table,
                      referencedTable: $$WorkflowDraftsTableReferences
                          ._draftAttachmentsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WorkflowDraftsTableReferences(
                            db,
                            table,
                            p0,
                          ).draftAttachmentsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.draftId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WorkflowDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkflowDraftsTable,
      WorkflowDraft,
      $$WorkflowDraftsTableFilterComposer,
      $$WorkflowDraftsTableOrderingComposer,
      $$WorkflowDraftsTableAnnotationComposer,
      $$WorkflowDraftsTableCreateCompanionBuilder,
      $$WorkflowDraftsTableUpdateCompanionBuilder,
      (WorkflowDraft, $$WorkflowDraftsTableReferences),
      WorkflowDraft,
      PrefetchHooks Function({bool draftAttachmentsRefs})
    >;
typedef $$DraftAttachmentsTableCreateCompanionBuilder =
    DraftAttachmentsCompanion Function({
      Value<int> id,
      required int draftId,
      required String fieldName,
      required String fileName,
      required String mimeType,
      required int sizeBytes,
      required String sha256,
      Value<Uint8List?> data,
      Value<String?> localPath,
      required DateTime createdAt,
    });
typedef $$DraftAttachmentsTableUpdateCompanionBuilder =
    DraftAttachmentsCompanion Function({
      Value<int> id,
      Value<int> draftId,
      Value<String> fieldName,
      Value<String> fileName,
      Value<String> mimeType,
      Value<int> sizeBytes,
      Value<String> sha256,
      Value<Uint8List?> data,
      Value<String?> localPath,
      Value<DateTime> createdAt,
    });

final class $$DraftAttachmentsTableReferences
    extends
        BaseReferences<_$AppDatabase, $DraftAttachmentsTable, DraftAttachment> {
  $$DraftAttachmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkflowDraftsTable _draftIdTable(_$AppDatabase db) => db
      .workflowDrafts
      .createAlias('draft_attachments__draft_id__workflow_drafts__id');

  $$WorkflowDraftsTableProcessedTableManager get draftId {
    final $_column = $_itemColumn<int>('draft_id')!;

    final manager = $$WorkflowDraftsTableTableManager(
      $_db,
      $_db.workflowDrafts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_draftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DraftAttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $DraftAttachmentsTable> {
  $$DraftAttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkflowDraftsTableFilterComposer get draftId {
    final $$WorkflowDraftsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.workflowDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkflowDraftsTableFilterComposer(
            $db: $db,
            $table: $db.workflowDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftAttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftAttachmentsTable> {
  $$DraftAttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkflowDraftsTableOrderingComposer get draftId {
    final $$WorkflowDraftsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.workflowDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkflowDraftsTableOrderingComposer(
            $db: $db,
            $table: $db.workflowDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftAttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftAttachmentsTable> {
  $$DraftAttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fieldName =>
      $composableBuilder(column: $table.fieldName, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<Uint8List> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$WorkflowDraftsTableAnnotationComposer get draftId {
    final $$WorkflowDraftsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.workflowDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkflowDraftsTableAnnotationComposer(
            $db: $db,
            $table: $db.workflowDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftAttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftAttachmentsTable,
          DraftAttachment,
          $$DraftAttachmentsTableFilterComposer,
          $$DraftAttachmentsTableOrderingComposer,
          $$DraftAttachmentsTableAnnotationComposer,
          $$DraftAttachmentsTableCreateCompanionBuilder,
          $$DraftAttachmentsTableUpdateCompanionBuilder,
          (DraftAttachment, $$DraftAttachmentsTableReferences),
          DraftAttachment,
          PrefetchHooks Function({bool draftId})
        > {
  $$DraftAttachmentsTableTableManager(
    _$AppDatabase db,
    $DraftAttachmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftAttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftAttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftAttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> draftId = const Value.absent(),
                Value<String> fieldName = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<Uint8List?> data = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DraftAttachmentsCompanion(
                id: id,
                draftId: draftId,
                fieldName: fieldName,
                fileName: fileName,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                sha256: sha256,
                data: data,
                localPath: localPath,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int draftId,
                required String fieldName,
                required String fileName,
                required String mimeType,
                required int sizeBytes,
                required String sha256,
                Value<Uint8List?> data = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                required DateTime createdAt,
              }) => DraftAttachmentsCompanion.insert(
                id: id,
                draftId: draftId,
                fieldName: fieldName,
                fileName: fileName,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                sha256: sha256,
                data: data,
                localPath: localPath,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DraftAttachmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({draftId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (draftId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.draftId,
                                referencedTable:
                                    $$DraftAttachmentsTableReferences
                                        ._draftIdTable(db),
                                referencedColumn:
                                    $$DraftAttachmentsTableReferences
                                        ._draftIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DraftAttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftAttachmentsTable,
      DraftAttachment,
      $$DraftAttachmentsTableFilterComposer,
      $$DraftAttachmentsTableOrderingComposer,
      $$DraftAttachmentsTableAnnotationComposer,
      $$DraftAttachmentsTableCreateCompanionBuilder,
      $$DraftAttachmentsTableUpdateCompanionBuilder,
      (DraftAttachment, $$DraftAttachmentsTableReferences),
      DraftAttachment,
      PrefetchHooks Function({bool draftId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WorkflowDraftsTableTableManager get workflowDrafts =>
      $$WorkflowDraftsTableTableManager(_db, _db.workflowDrafts);
  $$DraftAttachmentsTableTableManager get draftAttachments =>
      $$DraftAttachmentsTableTableManager(_db, _db.draftAttachments);
}
