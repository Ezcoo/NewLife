// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $NextStepsTable extends NextSteps
    with TableInfo<$NextStepsTable, NextStep> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NextStepsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL CHECK (id = 1)',
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, description];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'next_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<NextStep> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NextStep map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NextStep(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
    );
  }

  @override
  $NextStepsTable createAlias(String alias) {
    return $NextStepsTable(attachedDatabase, alias);
  }
}

class NextStep extends DataClass implements Insertable<NextStep> {
  final int id;
  final String description;
  const NextStep({required this.id, required this.description});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['description'] = Variable<String>(description);
    return map;
  }

  NextStepsCompanion toCompanion(bool nullToAbsent) {
    return NextStepsCompanion(id: Value(id), description: Value(description));
  }

  factory NextStep.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NextStep(
      id: serializer.fromJson<int>(json['id']),
      description: serializer.fromJson<String>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'description': serializer.toJson<String>(description),
    };
  }

  NextStep copyWith({int? id, String? description}) =>
      NextStep(id: id ?? this.id, description: description ?? this.description);
  NextStep copyWithCompanion(NextStepsCompanion data) {
    return NextStep(
      id: data.id.present ? data.id.value : this.id,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NextStep(')
          ..write('id: $id, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, description);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NextStep &&
          other.id == this.id &&
          other.description == this.description);
}

class NextStepsCompanion extends UpdateCompanion<NextStep> {
  final Value<int> id;
  final Value<String> description;
  const NextStepsCompanion({
    this.id = const Value.absent(),
    this.description = const Value.absent(),
  });
  NextStepsCompanion.insert({
    this.id = const Value.absent(),
    required String description,
  }) : description = Value(description);
  static Insertable<NextStep> custom({
    Expression<int>? id,
    Expression<String>? description,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (description != null) 'description': description,
    });
  }

  NextStepsCompanion copyWith({Value<int>? id, Value<String>? description}) {
    return NextStepsCompanion(
      id: id ?? this.id,
      description: description ?? this.description,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NextStepsCompanion(')
          ..write('id: $id, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $NextStepsTable nextSteps = $NextStepsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [nextSteps];
}

typedef $$NextStepsTableCreateCompanionBuilder = NextStepsCompanion Function({
  Value<int> id,
  required String description,
});
typedef $$NextStepsTableUpdateCompanionBuilder = NextStepsCompanion Function({
  Value<int> id,
  Value<String> description,
});

class $$NextStepsTableFilterComposer
    extends Composer<_$LocalDatabase, $NextStepsTable> {
  $$NextStepsTableFilterComposer({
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

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NextStepsTableOrderingComposer
    extends Composer<_$LocalDatabase, $NextStepsTable> {
  $$NextStepsTableOrderingComposer({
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

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NextStepsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $NextStepsTable> {
  $$NextStepsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );
}

class $$NextStepsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $NextStepsTable,
          NextStep,
          $$NextStepsTableFilterComposer,
          $$NextStepsTableOrderingComposer,
          $$NextStepsTableAnnotationComposer,
          $$NextStepsTableCreateCompanionBuilder,
          $$NextStepsTableUpdateCompanionBuilder,
          (
            NextStep,
            BaseReferences<_$LocalDatabase, $NextStepsTable, NextStep>,
          ),
          NextStep,
          PrefetchHooks Function()
        > {
  $$NextStepsTableTableManager(_$LocalDatabase db, $NextStepsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NextStepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NextStepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NextStepsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> description = const Value.absent(),
          }) => NextStepsCompanion(id: id, description: description),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String description,
          }) => NextStepsCompanion.insert(id: id, description: description),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NextStepsTable, NextStep>(table),
                  BaseReferences<_$LocalDatabase, $NextStepsTable, NextStep>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NextStepsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $NextStepsTable,
      NextStep,
      $$NextStepsTableFilterComposer,
      $$NextStepsTableOrderingComposer,
      $$NextStepsTableAnnotationComposer,
      $$NextStepsTableCreateCompanionBuilder,
      $$NextStepsTableUpdateCompanionBuilder,
      (NextStep, BaseReferences<_$LocalDatabase, $NextStepsTable, NextStep>),
      NextStep,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$NextStepsTableTableManager get nextSteps =>
      $$NextStepsTableTableManager(_db, _db.nextSteps);
}
