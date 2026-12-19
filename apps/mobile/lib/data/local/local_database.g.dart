// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $StoredCatalogsTable extends StoredCatalogs
    with TableInfo<$StoredCatalogsTable, StoredCatalog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredCatalogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta(
    'contract',
  );
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refreshedAtMeta = const VerificationMeta(
    'refreshedAt',
  );
  @override
  late final GeneratedColumn<DateTime> refreshedAt = GeneratedColumn<DateTime>(
    'refreshed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, contract, refreshedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_catalogs';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredCatalog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(
        _contractMeta,
        contract.isAcceptableOrUnknown(data['contract']!, _contractMeta),
      );
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    if (data.containsKey('refreshed_at')) {
      context.handle(
        _refreshedAtMeta,
        refreshedAt.isAcceptableOrUnknown(
          data['refreshed_at']!,
          _refreshedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_refreshedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  StoredCatalog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredCatalog(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      contract: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract'],
      )!,
      refreshedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}refreshed_at'],
      )!,
    );
  }

  @override
  $StoredCatalogsTable createAlias(String alias) {
    return $StoredCatalogsTable(attachedDatabase, alias);
  }
}

class StoredCatalog extends DataClass implements Insertable<StoredCatalog> {
  final String userId;
  final String contract;
  final DateTime refreshedAt;
  const StoredCatalog({
    required this.userId,
    required this.contract,
    required this.refreshedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['contract'] = Variable<String>(contract);
    map['refreshed_at'] = Variable<DateTime>(refreshedAt);
    return map;
  }

  StoredCatalogsCompanion toCompanion(bool nullToAbsent) {
    return StoredCatalogsCompanion(
      userId: Value(userId),
      contract: Value(contract),
      refreshedAt: Value(refreshedAt),
    );
  }

  factory StoredCatalog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredCatalog(
      userId: serializer.fromJson<String>(json['userId']),
      contract: serializer.fromJson<String>(json['contract']),
      refreshedAt: serializer.fromJson<DateTime>(json['refreshedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'contract': serializer.toJson<String>(contract),
      'refreshedAt': serializer.toJson<DateTime>(refreshedAt),
    };
  }

  StoredCatalog copyWith({
    String? userId,
    String? contract,
    DateTime? refreshedAt,
  }) => StoredCatalog(
    userId: userId ?? this.userId,
    contract: contract ?? this.contract,
    refreshedAt: refreshedAt ?? this.refreshedAt,
  );
  StoredCatalog copyWithCompanion(StoredCatalogsCompanion data) {
    return StoredCatalog(
      userId: data.userId.present ? data.userId.value : this.userId,
      contract: data.contract.present ? data.contract.value : this.contract,
      refreshedAt: data.refreshedAt.present
          ? data.refreshedAt.value
          : this.refreshedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredCatalog(')
          ..write('userId: $userId, ')
          ..write('contract: $contract, ')
          ..write('refreshedAt: $refreshedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, contract, refreshedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredCatalog &&
          other.userId == this.userId &&
          other.contract == this.contract &&
          other.refreshedAt == this.refreshedAt);
}

class StoredCatalogsCompanion extends UpdateCompanion<StoredCatalog> {
  final Value<String> userId;
  final Value<String> contract;
  final Value<DateTime> refreshedAt;
  final Value<int> rowid;
  const StoredCatalogsCompanion({
    this.userId = const Value.absent(),
    this.contract = const Value.absent(),
    this.refreshedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredCatalogsCompanion.insert({
    required String userId,
    required String contract,
    required DateTime refreshedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       contract = Value(contract),
       refreshedAt = Value(refreshedAt);
  static Insertable<StoredCatalog> custom({
    Expression<String>? userId,
    Expression<String>? contract,
    Expression<DateTime>? refreshedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (contract != null) 'contract': contract,
      if (refreshedAt != null) 'refreshed_at': refreshedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredCatalogsCompanion copyWith({
    Value<String>? userId,
    Value<String>? contract,
    Value<DateTime>? refreshedAt,
    Value<int>? rowid,
  }) {
    return StoredCatalogsCompanion(
      userId: userId ?? this.userId,
      contract: contract ?? this.contract,
      refreshedAt: refreshedAt ?? this.refreshedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (refreshedAt.present) {
      map['refreshed_at'] = Variable<DateTime>(refreshedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredCatalogsCompanion(')
          ..write('userId: $userId, ')
          ..write('contract: $contract, ')
          ..write('refreshedAt: $refreshedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoredListsTable extends StoredLists
    with TableInfo<$StoredListsTable, StoredList> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta(
    'contract',
  );
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, userId, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredList> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(
        _contractMeta,
        contract.isAcceptableOrUnknown(data['contract']!, _contractMeta),
      );
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredList map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredList(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      contract: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract'],
      )!,
    );
  }

  @override
  $StoredListsTable createAlias(String alias) {
    return $StoredListsTable(attachedDatabase, alias);
  }
}

class StoredList extends DataClass implements Insertable<StoredList> {
  final String id;
  final String userId;
  final String contract;
  const StoredList({
    required this.id,
    required this.userId,
    required this.contract,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredListsCompanion toCompanion(bool nullToAbsent) {
    return StoredListsCompanion(
      id: Value(id),
      userId: Value(userId),
      contract: Value(contract),
    );
  }

  factory StoredList.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredList(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'contract': serializer.toJson<String>(contract),
    };
  }

  StoredList copyWith({String? id, String? userId, String? contract}) =>
      StoredList(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        contract: contract ?? this.contract,
      );
  StoredList copyWithCompanion(StoredListsCompanion data) {
    return StoredList(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredList(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredList &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.contract == this.contract);
}

class StoredListsCompanion extends UpdateCompanion<StoredList> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredListsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredListsCompanion.insert({
    required String id,
    required String userId,
    required String contract,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       contract = Value(contract);
  static Insertable<StoredList> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredListsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? contract,
    Value<int>? rowid,
  }) {
    return StoredListsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      contract: contract ?? this.contract,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredListsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SignedInUsersTable extends SignedInUsers
    with TableInfo<$SignedInUsersTable, SignedInUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignedInUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta(
    'contract',
  );
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signed_in_users';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignedInUser> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(
        _contractMeta,
        contract.isAcceptableOrUnknown(data['contract']!, _contractMeta),
      );
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SignedInUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignedInUser(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      contract: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract'],
      )!,
    );
  }

  @override
  $SignedInUsersTable createAlias(String alias) {
    return $SignedInUsersTable(attachedDatabase, alias);
  }
}

class SignedInUser extends DataClass implements Insertable<SignedInUser> {
  final String id;
  final String contract;
  const SignedInUser({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  SignedInUsersCompanion toCompanion(bool nullToAbsent) {
    return SignedInUsersCompanion(id: Value(id), contract: Value(contract));
  }

  factory SignedInUser.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignedInUser(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contract': serializer.toJson<String>(contract),
    };
  }

  SignedInUser copyWith({String? id, String? contract}) =>
      SignedInUser(id: id ?? this.id, contract: contract ?? this.contract);
  SignedInUser copyWithCompanion(SignedInUsersCompanion data) {
    return SignedInUser(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUser(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignedInUser &&
          other.id == this.id &&
          other.contract == this.contract);
}

class SignedInUsersCompanion extends UpdateCompanion<SignedInUser> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const SignedInUsersCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignedInUsersCompanion.insert({
    required String id,
    required String contract,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       contract = Value(contract);
  static Insertable<SignedInUser> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignedInUsersCompanion copyWith({
    Value<String>? id,
    Value<String>? contract,
    Value<int>? rowid,
  }) {
    return SignedInUsersCompanion(
      id: id ?? this.id,
      contract: contract ?? this.contract,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUsersCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $StoredCatalogsTable storedCatalogs = $StoredCatalogsTable(this);
  late final $StoredListsTable storedLists = $StoredListsTable(this);
  late final $SignedInUsersTable signedInUsers = $SignedInUsersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    storedCatalogs,
    storedLists,
    signedInUsers,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$StoredCatalogsTableCreateCompanionBuilder =
    StoredCatalogsCompanion Function({
      required String userId,
      required String contract,
      required DateTime refreshedAt,
      Value<int> rowid,
    });
typedef $$StoredCatalogsTableUpdateCompanionBuilder =
    StoredCatalogsCompanion Function({
      Value<String> userId,
      Value<String> contract,
      Value<DateTime> refreshedAt,
      Value<int> rowid,
    });

class $$StoredCatalogsTableFilterComposer
    extends Composer<_$LocalDatabase, $StoredCatalogsTable> {
  $$StoredCatalogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get refreshedAt => $composableBuilder(
    column: $table.refreshedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredCatalogsTableOrderingComposer
    extends Composer<_$LocalDatabase, $StoredCatalogsTable> {
  $$StoredCatalogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get refreshedAt => $composableBuilder(
    column: $table.refreshedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredCatalogsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $StoredCatalogsTable> {
  $$StoredCatalogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => column);

  GeneratedColumn<DateTime> get refreshedAt => $composableBuilder(
    column: $table.refreshedAt,
    builder: (column) => column,
  );
}

class $$StoredCatalogsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredCatalogsTable,
          StoredCatalog,
          $$StoredCatalogsTableFilterComposer,
          $$StoredCatalogsTableOrderingComposer,
          $$StoredCatalogsTableAnnotationComposer,
          $$StoredCatalogsTableCreateCompanionBuilder,
          $$StoredCatalogsTableUpdateCompanionBuilder,
          (
            StoredCatalog,
            BaseReferences<
              _$LocalDatabase,
              $StoredCatalogsTable,
              StoredCatalog
            >,
          ),
          StoredCatalog,
          PrefetchHooks Function()
        > {
  $$StoredCatalogsTableTableManager(
    _$LocalDatabase db,
    $StoredCatalogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredCatalogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredCatalogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredCatalogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> contract = const Value.absent(),
                Value<DateTime> refreshedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoredCatalogsCompanion(
                userId: userId,
                contract: contract,
                refreshedAt: refreshedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String contract,
                required DateTime refreshedAt,
                Value<int> rowid = const Value.absent(),
              }) => StoredCatalogsCompanion.insert(
                userId: userId,
                contract: contract,
                refreshedAt: refreshedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredCatalogsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredCatalogsTable,
      StoredCatalog,
      $$StoredCatalogsTableFilterComposer,
      $$StoredCatalogsTableOrderingComposer,
      $$StoredCatalogsTableAnnotationComposer,
      $$StoredCatalogsTableCreateCompanionBuilder,
      $$StoredCatalogsTableUpdateCompanionBuilder,
      (
        StoredCatalog,
        BaseReferences<_$LocalDatabase, $StoredCatalogsTable, StoredCatalog>,
      ),
      StoredCatalog,
      PrefetchHooks Function()
    >;
typedef $$StoredListsTableCreateCompanionBuilder =
    StoredListsCompanion Function({
      required String id,
      required String userId,
      required String contract,
      Value<int> rowid,
    });
typedef $$StoredListsTableUpdateCompanionBuilder =
    StoredListsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> contract,
      Value<int> rowid,
    });

class $$StoredListsTableFilterComposer
    extends Composer<_$LocalDatabase, $StoredListsTable> {
  $$StoredListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredListsTableOrderingComposer
    extends Composer<_$LocalDatabase, $StoredListsTable> {
  $$StoredListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredListsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $StoredListsTable> {
  $$StoredListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredListsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredListsTable,
          StoredList,
          $$StoredListsTableFilterComposer,
          $$StoredListsTableOrderingComposer,
          $$StoredListsTableAnnotationComposer,
          $$StoredListsTableCreateCompanionBuilder,
          $$StoredListsTableUpdateCompanionBuilder,
          (
            StoredList,
            BaseReferences<_$LocalDatabase, $StoredListsTable, StoredList>,
          ),
          StoredList,
          PrefetchHooks Function()
        > {
  $$StoredListsTableTableManager(_$LocalDatabase db, $StoredListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> contract = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoredListsCompanion(
                id: id,
                userId: userId,
                contract: contract,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String contract,
                Value<int> rowid = const Value.absent(),
              }) => StoredListsCompanion.insert(
                id: id,
                userId: userId,
                contract: contract,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredListsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredListsTable,
      StoredList,
      $$StoredListsTableFilterComposer,
      $$StoredListsTableOrderingComposer,
      $$StoredListsTableAnnotationComposer,
      $$StoredListsTableCreateCompanionBuilder,
      $$StoredListsTableUpdateCompanionBuilder,
      (
        StoredList,
        BaseReferences<_$LocalDatabase, $StoredListsTable, StoredList>,
      ),
      StoredList,
      PrefetchHooks Function()
    >;
typedef $$SignedInUsersTableCreateCompanionBuilder =
    SignedInUsersCompanion Function({
      required String id,
      required String contract,
      Value<int> rowid,
    });
typedef $$SignedInUsersTableUpdateCompanionBuilder =
    SignedInUsersCompanion Function({
      Value<String> id,
      Value<String> contract,
      Value<int> rowid,
    });

class $$SignedInUsersTableFilterComposer
    extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SignedInUsersTableOrderingComposer
    extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignedInUsersTableAnnotationComposer
    extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$SignedInUsersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SignedInUsersTable,
          SignedInUser,
          $$SignedInUsersTableFilterComposer,
          $$SignedInUsersTableOrderingComposer,
          $$SignedInUsersTableAnnotationComposer,
          $$SignedInUsersTableCreateCompanionBuilder,
          $$SignedInUsersTableUpdateCompanionBuilder,
          (
            SignedInUser,
            BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>,
          ),
          SignedInUser,
          PrefetchHooks Function()
        > {
  $$SignedInUsersTableTableManager(
    _$LocalDatabase db,
    $SignedInUsersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignedInUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignedInUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignedInUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> contract = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SignedInUsersCompanion(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String contract,
                Value<int> rowid = const Value.absent(),
              }) => SignedInUsersCompanion.insert(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignedInUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SignedInUsersTable,
      SignedInUser,
      $$SignedInUsersTableFilterComposer,
      $$SignedInUsersTableOrderingComposer,
      $$SignedInUsersTableAnnotationComposer,
      $$SignedInUsersTableCreateCompanionBuilder,
      $$SignedInUsersTableUpdateCompanionBuilder,
      (
        SignedInUser,
        BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>,
      ),
      SignedInUser,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$StoredCatalogsTableTableManager get storedCatalogs =>
      $$StoredCatalogsTableTableManager(_db, _db.storedCatalogs);
  $$StoredListsTableTableManager get storedLists =>
      $$StoredListsTableTableManager(_db, _db.storedLists);
  $$SignedInUsersTableTableManager get signedInUsers =>
      $$SignedInUsersTableTableManager(_db, _db.signedInUsers);
}
