// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $ActivitiesTable extends Activities
    with TableInfo<$ActivitiesTable, Activity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _expectedEffortMeta = const VerificationMeta(
    'expectedEffort',
  );
  @override
  late final GeneratedColumn<int> expectedEffort = GeneratedColumn<int>(
    'expected_effort',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedMeta = const VerificationMeta('paused');
  @override
  late final GeneratedColumn<bool> paused = GeneratedColumn<bool>(
    'paused',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("paused" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    description,
    expectedEffort,
    paused,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<Activity> instance, {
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
    if (data.containsKey('expected_effort')) {
      context.handle(
        _expectedEffortMeta,
        expectedEffort.isAcceptableOrUnknown(
          data['expected_effort']!,
          _expectedEffortMeta,
        ),
      );
    }
    if (data.containsKey('paused')) {
      context.handle(
        _pausedMeta,
        paused.isAcceptableOrUnknown(data['paused']!, _pausedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Activity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Activity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      expectedEffort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_effort'],
      ),
      paused: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}paused'],
      )!,
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }
}

class Activity extends DataClass implements Insertable<Activity> {
  final int id;
  final String description;
  final int? expectedEffort;
  final bool paused;
  const Activity({
    required this.id,
    required this.description,
    this.expectedEffort,
    required this.paused,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || expectedEffort != null) {
      map['expected_effort'] = Variable<int>(expectedEffort);
    }
    map['paused'] = Variable<bool>(paused);
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      id: Value(id),
      description: Value(description),
      expectedEffort: expectedEffort == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedEffort),
      paused: Value(paused),
    );
  }

  factory Activity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Activity(
      id: serializer.fromJson<int>(json['id']),
      description: serializer.fromJson<String>(json['description']),
      expectedEffort: serializer.fromJson<int?>(json['expectedEffort']),
      paused: serializer.fromJson<bool>(json['paused']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'description': serializer.toJson<String>(description),
      'expectedEffort': serializer.toJson<int?>(expectedEffort),
      'paused': serializer.toJson<bool>(paused),
    };
  }

  Activity copyWith({
    int? id,
    String? description,
    Value<int?> expectedEffort = const Value.absent(),
    bool? paused,
  }) => Activity(
    id: id ?? this.id,
    description: description ?? this.description,
    expectedEffort: expectedEffort.present
        ? expectedEffort.value
        : this.expectedEffort,
    paused: paused ?? this.paused,
  );
  Activity copyWithCompanion(ActivitiesCompanion data) {
    return Activity(
      id: data.id.present ? data.id.value : this.id,
      description: data.description.present
          ? data.description.value
          : this.description,
      expectedEffort: data.expectedEffort.present
          ? data.expectedEffort.value
          : this.expectedEffort,
      paused: data.paused.present ? data.paused.value : this.paused,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Activity(')
          ..write('id: $id, ')
          ..write('description: $description, ')
          ..write('expectedEffort: $expectedEffort, ')
          ..write('paused: $paused')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, description, expectedEffort, paused);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Activity &&
          other.id == this.id &&
          other.description == this.description &&
          other.expectedEffort == this.expectedEffort &&
          other.paused == this.paused);
}

class ActivitiesCompanion extends UpdateCompanion<Activity> {
  final Value<int> id;
  final Value<String> description;
  final Value<int?> expectedEffort;
  final Value<bool> paused;
  const ActivitiesCompanion({
    this.id = const Value.absent(),
    this.description = const Value.absent(),
    this.expectedEffort = const Value.absent(),
    this.paused = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    this.id = const Value.absent(),
    required String description,
    this.expectedEffort = const Value.absent(),
    this.paused = const Value.absent(),
  }) : description = Value(description);
  static Insertable<Activity> custom({
    Expression<int>? id,
    Expression<String>? description,
    Expression<int>? expectedEffort,
    Expression<bool>? paused,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (description != null) 'description': description,
      if (expectedEffort != null) 'expected_effort': expectedEffort,
      if (paused != null) 'paused': paused,
    });
  }

  ActivitiesCompanion copyWith({
    Value<int>? id,
    Value<String>? description,
    Value<int?>? expectedEffort,
    Value<bool>? paused,
  }) {
    return ActivitiesCompanion(
      id: id ?? this.id,
      description: description ?? this.description,
      expectedEffort: expectedEffort ?? this.expectedEffort,
      paused: paused ?? this.paused,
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
    if (expectedEffort.present) {
      map['expected_effort'] = Variable<int>(expectedEffort.value);
    }
    if (paused.present) {
      map['paused'] = Variable<bool>(paused.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('description: $description, ')
          ..write('expectedEffort: $expectedEffort, ')
          ..write('paused: $paused')
          ..write(')'))
        .toString();
  }
}

class $ReflectionsTable extends Reflections
    with TableInfo<$ReflectionsTable, Reflection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReflectionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<int> activityId = GeneratedColumn<int>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES activities (id)',
    ),
  );
  static const VerificationMeta _benefitMeta = const VerificationMeta(
    'benefit',
  );
  @override
  late final GeneratedColumn<int> benefit = GeneratedColumn<int>(
    'benefit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _effortMeta = const VerificationMeta('effort');
  @override
  late final GeneratedColumn<int> effort = GeneratedColumn<int>(
    'effort',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startingDifficultyMeta =
      const VerificationMeta('startingDifficulty');
  @override
  late final GeneratedColumn<int> startingDifficulty = GeneratedColumn<int>(
    'starting_difficulty',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feltWorseLaterMeta = const VerificationMeta(
    'feltWorseLater',
  );
  @override
  late final GeneratedColumn<bool> feltWorseLater = GeneratedColumn<bool>(
    'felt_worse_later',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("felt_worse_later" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activityId,
    benefit,
    effort,
    startingDifficulty,
    feltWorseLater,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reflections';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reflection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('benefit')) {
      context.handle(
        _benefitMeta,
        benefit.isAcceptableOrUnknown(data['benefit']!, _benefitMeta),
      );
    }
    if (data.containsKey('effort')) {
      context.handle(
        _effortMeta,
        effort.isAcceptableOrUnknown(data['effort']!, _effortMeta),
      );
    }
    if (data.containsKey('starting_difficulty')) {
      context.handle(
        _startingDifficultyMeta,
        startingDifficulty.isAcceptableOrUnknown(
          data['starting_difficulty']!,
          _startingDifficultyMeta,
        ),
      );
    }
    if (data.containsKey('felt_worse_later')) {
      context.handle(
        _feltWorseLaterMeta,
        feltWorseLater.isAcceptableOrUnknown(
          data['felt_worse_later']!,
          _feltWorseLaterMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reflection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reflection(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}activity_id'],
      )!,
      benefit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}benefit'],
      ),
      effort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effort'],
      ),
      startingDifficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}starting_difficulty'],
      ),
      feltWorseLater: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}felt_worse_later'],
      )!,
    );
  }

  @override
  $ReflectionsTable createAlias(String alias) {
    return $ReflectionsTable(attachedDatabase, alias);
  }
}

class Reflection extends DataClass implements Insertable<Reflection> {
  final int id;
  final int activityId;
  final int? benefit;
  final int? effort;
  final int? startingDifficulty;
  final bool feltWorseLater;
  const Reflection({
    required this.id,
    required this.activityId,
    this.benefit,
    this.effort,
    this.startingDifficulty,
    required this.feltWorseLater,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['activity_id'] = Variable<int>(activityId);
    if (!nullToAbsent || benefit != null) {
      map['benefit'] = Variable<int>(benefit);
    }
    if (!nullToAbsent || effort != null) {
      map['effort'] = Variable<int>(effort);
    }
    if (!nullToAbsent || startingDifficulty != null) {
      map['starting_difficulty'] = Variable<int>(startingDifficulty);
    }
    map['felt_worse_later'] = Variable<bool>(feltWorseLater);
    return map;
  }

  ReflectionsCompanion toCompanion(bool nullToAbsent) {
    return ReflectionsCompanion(
      id: Value(id),
      activityId: Value(activityId),
      benefit: benefit == null && nullToAbsent
          ? const Value.absent()
          : Value(benefit),
      effort: effort == null && nullToAbsent
          ? const Value.absent()
          : Value(effort),
      startingDifficulty: startingDifficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(startingDifficulty),
      feltWorseLater: Value(feltWorseLater),
    );
  }

  factory Reflection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reflection(
      id: serializer.fromJson<int>(json['id']),
      activityId: serializer.fromJson<int>(json['activityId']),
      benefit: serializer.fromJson<int?>(json['benefit']),
      effort: serializer.fromJson<int?>(json['effort']),
      startingDifficulty: serializer.fromJson<int?>(json['startingDifficulty']),
      feltWorseLater: serializer.fromJson<bool>(json['feltWorseLater']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activityId': serializer.toJson<int>(activityId),
      'benefit': serializer.toJson<int?>(benefit),
      'effort': serializer.toJson<int?>(effort),
      'startingDifficulty': serializer.toJson<int?>(startingDifficulty),
      'feltWorseLater': serializer.toJson<bool>(feltWorseLater),
    };
  }

  Reflection copyWith({
    int? id,
    int? activityId,
    Value<int?> benefit = const Value.absent(),
    Value<int?> effort = const Value.absent(),
    Value<int?> startingDifficulty = const Value.absent(),
    bool? feltWorseLater,
  }) => Reflection(
    id: id ?? this.id,
    activityId: activityId ?? this.activityId,
    benefit: benefit.present ? benefit.value : this.benefit,
    effort: effort.present ? effort.value : this.effort,
    startingDifficulty: startingDifficulty.present
        ? startingDifficulty.value
        : this.startingDifficulty,
    feltWorseLater: feltWorseLater ?? this.feltWorseLater,
  );
  Reflection copyWithCompanion(ReflectionsCompanion data) {
    return Reflection(
      id: data.id.present ? data.id.value : this.id,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      benefit: data.benefit.present ? data.benefit.value : this.benefit,
      effort: data.effort.present ? data.effort.value : this.effort,
      startingDifficulty: data.startingDifficulty.present
          ? data.startingDifficulty.value
          : this.startingDifficulty,
      feltWorseLater: data.feltWorseLater.present
          ? data.feltWorseLater.value
          : this.feltWorseLater,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reflection(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('benefit: $benefit, ')
          ..write('effort: $effort, ')
          ..write('startingDifficulty: $startingDifficulty, ')
          ..write('feltWorseLater: $feltWorseLater')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    activityId,
    benefit,
    effort,
    startingDifficulty,
    feltWorseLater,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reflection &&
          other.id == this.id &&
          other.activityId == this.activityId &&
          other.benefit == this.benefit &&
          other.effort == this.effort &&
          other.startingDifficulty == this.startingDifficulty &&
          other.feltWorseLater == this.feltWorseLater);
}

class ReflectionsCompanion extends UpdateCompanion<Reflection> {
  final Value<int> id;
  final Value<int> activityId;
  final Value<int?> benefit;
  final Value<int?> effort;
  final Value<int?> startingDifficulty;
  final Value<bool> feltWorseLater;
  const ReflectionsCompanion({
    this.id = const Value.absent(),
    this.activityId = const Value.absent(),
    this.benefit = const Value.absent(),
    this.effort = const Value.absent(),
    this.startingDifficulty = const Value.absent(),
    this.feltWorseLater = const Value.absent(),
  });
  ReflectionsCompanion.insert({
    this.id = const Value.absent(),
    required int activityId,
    this.benefit = const Value.absent(),
    this.effort = const Value.absent(),
    this.startingDifficulty = const Value.absent(),
    this.feltWorseLater = const Value.absent(),
  }) : activityId = Value(activityId);
  static Insertable<Reflection> custom({
    Expression<int>? id,
    Expression<int>? activityId,
    Expression<int>? benefit,
    Expression<int>? effort,
    Expression<int>? startingDifficulty,
    Expression<bool>? feltWorseLater,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activityId != null) 'activity_id': activityId,
      if (benefit != null) 'benefit': benefit,
      if (effort != null) 'effort': effort,
      if (startingDifficulty != null) 'starting_difficulty': startingDifficulty,
      if (feltWorseLater != null) 'felt_worse_later': feltWorseLater,
    });
  }

  ReflectionsCompanion copyWith({
    Value<int>? id,
    Value<int>? activityId,
    Value<int?>? benefit,
    Value<int?>? effort,
    Value<int?>? startingDifficulty,
    Value<bool>? feltWorseLater,
  }) {
    return ReflectionsCompanion(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      benefit: benefit ?? this.benefit,
      effort: effort ?? this.effort,
      startingDifficulty: startingDifficulty ?? this.startingDifficulty,
      feltWorseLater: feltWorseLater ?? this.feltWorseLater,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<int>(activityId.value);
    }
    if (benefit.present) {
      map['benefit'] = Variable<int>(benefit.value);
    }
    if (effort.present) {
      map['effort'] = Variable<int>(effort.value);
    }
    if (startingDifficulty.present) {
      map['starting_difficulty'] = Variable<int>(startingDifficulty.value);
    }
    if (feltWorseLater.present) {
      map['felt_worse_later'] = Variable<bool>(feltWorseLater.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReflectionsCompanion(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('benefit: $benefit, ')
          ..write('effort: $effort, ')
          ..write('startingDifficulty: $startingDifficulty, ')
          ..write('feltWorseLater: $feltWorseLater')
          ..write(')'))
        .toString();
  }
}

class $DailyChoicesTable extends DailyChoices
    with TableInfo<$DailyChoicesTable, DailyChoice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyChoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capacityMeta = const VerificationMeta(
    'capacity',
  );
  @override
  late final GeneratedColumn<int> capacity = GeneratedColumn<int>(
    'capacity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _balanceMeta = const VerificationMeta(
    'balance',
  );
  @override
  late final GeneratedColumn<int> balance = GeneratedColumn<int>(
    'balance',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quietMeta = const VerificationMeta('quiet');
  @override
  late final GeneratedColumn<bool> quiet = GeneratedColumn<bool>(
    'quiet',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("quiet" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [day, capacity, balance, quiet];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_choices';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyChoice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('capacity')) {
      context.handle(
        _capacityMeta,
        capacity.isAcceptableOrUnknown(data['capacity']!, _capacityMeta),
      );
    }
    if (data.containsKey('balance')) {
      context.handle(
        _balanceMeta,
        balance.isAcceptableOrUnknown(data['balance']!, _balanceMeta),
      );
    }
    if (data.containsKey('quiet')) {
      context.handle(
        _quietMeta,
        quiet.isAcceptableOrUnknown(data['quiet']!, _quietMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  DailyChoice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyChoice(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      capacity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capacity'],
      ),
      balance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance'],
      ),
      quiet: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}quiet'],
      )!,
    );
  }

  @override
  $DailyChoicesTable createAlias(String alias) {
    return $DailyChoicesTable(attachedDatabase, alias);
  }
}

class DailyChoice extends DataClass implements Insertable<DailyChoice> {
  final String day;
  final int? capacity;
  final int? balance;
  final bool quiet;
  const DailyChoice({
    required this.day,
    this.capacity,
    this.balance,
    required this.quiet,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    if (!nullToAbsent || capacity != null) {
      map['capacity'] = Variable<int>(capacity);
    }
    if (!nullToAbsent || balance != null) {
      map['balance'] = Variable<int>(balance);
    }
    map['quiet'] = Variable<bool>(quiet);
    return map;
  }

  DailyChoicesCompanion toCompanion(bool nullToAbsent) {
    return DailyChoicesCompanion(
      day: Value(day),
      capacity: capacity == null && nullToAbsent
          ? const Value.absent()
          : Value(capacity),
      balance: balance == null && nullToAbsent
          ? const Value.absent()
          : Value(balance),
      quiet: Value(quiet),
    );
  }

  factory DailyChoice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyChoice(
      day: serializer.fromJson<String>(json['day']),
      capacity: serializer.fromJson<int?>(json['capacity']),
      balance: serializer.fromJson<int?>(json['balance']),
      quiet: serializer.fromJson<bool>(json['quiet']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'capacity': serializer.toJson<int?>(capacity),
      'balance': serializer.toJson<int?>(balance),
      'quiet': serializer.toJson<bool>(quiet),
    };
  }

  DailyChoice copyWith({
    String? day,
    Value<int?> capacity = const Value.absent(),
    Value<int?> balance = const Value.absent(),
    bool? quiet,
  }) => DailyChoice(
    day: day ?? this.day,
    capacity: capacity.present ? capacity.value : this.capacity,
    balance: balance.present ? balance.value : this.balance,
    quiet: quiet ?? this.quiet,
  );
  DailyChoice copyWithCompanion(DailyChoicesCompanion data) {
    return DailyChoice(
      day: data.day.present ? data.day.value : this.day,
      capacity: data.capacity.present ? data.capacity.value : this.capacity,
      balance: data.balance.present ? data.balance.value : this.balance,
      quiet: data.quiet.present ? data.quiet.value : this.quiet,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyChoice(')
          ..write('day: $day, ')
          ..write('capacity: $capacity, ')
          ..write('balance: $balance, ')
          ..write('quiet: $quiet')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, capacity, balance, quiet);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyChoice &&
          other.day == this.day &&
          other.capacity == this.capacity &&
          other.balance == this.balance &&
          other.quiet == this.quiet);
}

class DailyChoicesCompanion extends UpdateCompanion<DailyChoice> {
  final Value<String> day;
  final Value<int?> capacity;
  final Value<int?> balance;
  final Value<bool> quiet;
  final Value<int> rowid;
  const DailyChoicesCompanion({
    this.day = const Value.absent(),
    this.capacity = const Value.absent(),
    this.balance = const Value.absent(),
    this.quiet = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyChoicesCompanion.insert({
    required String day,
    this.capacity = const Value.absent(),
    this.balance = const Value.absent(),
    this.quiet = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day);
  static Insertable<DailyChoice> custom({
    Expression<String>? day,
    Expression<int>? capacity,
    Expression<int>? balance,
    Expression<bool>? quiet,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (capacity != null) 'capacity': capacity,
      if (balance != null) 'balance': balance,
      if (quiet != null) 'quiet': quiet,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyChoicesCompanion copyWith({
    Value<String>? day,
    Value<int?>? capacity,
    Value<int?>? balance,
    Value<bool>? quiet,
    Value<int>? rowid,
  }) {
    return DailyChoicesCompanion(
      day: day ?? this.day,
      capacity: capacity ?? this.capacity,
      balance: balance ?? this.balance,
      quiet: quiet ?? this.quiet,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (capacity.present) {
      map['capacity'] = Variable<int>(capacity.value);
    }
    if (balance.present) {
      map['balance'] = Variable<int>(balance.value);
    }
    if (quiet.present) {
      map['quiet'] = Variable<bool>(quiet.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyChoicesCompanion(')
          ..write('day: $day, ')
          ..write('capacity: $capacity, ')
          ..write('balance: $balance, ')
          ..write('quiet: $quiet, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppearancePreferencesTable extends AppearancePreferences
    with TableInfo<$AppearancePreferencesTable, AppearancePreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppearancePreferencesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _darkModeMeta = const VerificationMeta(
    'darkMode',
  );
  @override
  late final GeneratedColumn<bool> darkMode = GeneratedColumn<bool>(
    'dark_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dark_mode" IN (0, 1))',
    ),
  );
  static const VerificationMeta _showCapacityPointsMeta =
      const VerificationMeta('showCapacityPoints');
  @override
  late final GeneratedColumn<bool> showCapacityPoints = GeneratedColumn<bool>(
    'show_capacity_points',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_capacity_points" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nuppuIntroducedMeta = const VerificationMeta(
    'nuppuIntroduced',
  );
  @override
  late final GeneratedColumn<bool> nuppuIntroduced = GeneratedColumn<bool>(
    'nuppu_introduced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("nuppu_introduced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    darkMode,
    showCapacityPoints,
    nuppuIntroduced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'appearance_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppearancePreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dark_mode')) {
      context.handle(
        _darkModeMeta,
        darkMode.isAcceptableOrUnknown(data['dark_mode']!, _darkModeMeta),
      );
    } else if (isInserting) {
      context.missing(_darkModeMeta);
    }
    if (data.containsKey('show_capacity_points')) {
      context.handle(
        _showCapacityPointsMeta,
        showCapacityPoints.isAcceptableOrUnknown(
          data['show_capacity_points']!,
          _showCapacityPointsMeta,
        ),
      );
    }
    if (data.containsKey('nuppu_introduced')) {
      context.handle(
        _nuppuIntroducedMeta,
        nuppuIntroduced.isAcceptableOrUnknown(
          data['nuppu_introduced']!,
          _nuppuIntroducedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppearancePreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppearancePreference(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      darkMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dark_mode'],
      )!,
      showCapacityPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_capacity_points'],
      )!,
      nuppuIntroduced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}nuppu_introduced'],
      )!,
    );
  }

  @override
  $AppearancePreferencesTable createAlias(String alias) {
    return $AppearancePreferencesTable(attachedDatabase, alias);
  }
}

class AppearancePreference extends DataClass
    implements Insertable<AppearancePreference> {
  final int id;
  final bool darkMode;
  final bool showCapacityPoints;
  final bool nuppuIntroduced;
  const AppearancePreference({
    required this.id,
    required this.darkMode,
    required this.showCapacityPoints,
    required this.nuppuIntroduced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dark_mode'] = Variable<bool>(darkMode);
    map['show_capacity_points'] = Variable<bool>(showCapacityPoints);
    map['nuppu_introduced'] = Variable<bool>(nuppuIntroduced);
    return map;
  }

  AppearancePreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppearancePreferencesCompanion(
      id: Value(id),
      darkMode: Value(darkMode),
      showCapacityPoints: Value(showCapacityPoints),
      nuppuIntroduced: Value(nuppuIntroduced),
    );
  }

  factory AppearancePreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppearancePreference(
      id: serializer.fromJson<int>(json['id']),
      darkMode: serializer.fromJson<bool>(json['darkMode']),
      showCapacityPoints: serializer.fromJson<bool>(json['showCapacityPoints']),
      nuppuIntroduced: serializer.fromJson<bool>(json['nuppuIntroduced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'darkMode': serializer.toJson<bool>(darkMode),
      'showCapacityPoints': serializer.toJson<bool>(showCapacityPoints),
      'nuppuIntroduced': serializer.toJson<bool>(nuppuIntroduced),
    };
  }

  AppearancePreference copyWith({
    int? id,
    bool? darkMode,
    bool? showCapacityPoints,
    bool? nuppuIntroduced,
  }) => AppearancePreference(
    id: id ?? this.id,
    darkMode: darkMode ?? this.darkMode,
    showCapacityPoints: showCapacityPoints ?? this.showCapacityPoints,
    nuppuIntroduced: nuppuIntroduced ?? this.nuppuIntroduced,
  );
  AppearancePreference copyWithCompanion(AppearancePreferencesCompanion data) {
    return AppearancePreference(
      id: data.id.present ? data.id.value : this.id,
      darkMode: data.darkMode.present ? data.darkMode.value : this.darkMode,
      showCapacityPoints: data.showCapacityPoints.present
          ? data.showCapacityPoints.value
          : this.showCapacityPoints,
      nuppuIntroduced: data.nuppuIntroduced.present
          ? data.nuppuIntroduced.value
          : this.nuppuIntroduced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppearancePreference(')
          ..write('id: $id, ')
          ..write('darkMode: $darkMode, ')
          ..write('showCapacityPoints: $showCapacityPoints, ')
          ..write('nuppuIntroduced: $nuppuIntroduced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, darkMode, showCapacityPoints, nuppuIntroduced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppearancePreference &&
          other.id == this.id &&
          other.darkMode == this.darkMode &&
          other.showCapacityPoints == this.showCapacityPoints &&
          other.nuppuIntroduced == this.nuppuIntroduced);
}

class AppearancePreferencesCompanion
    extends UpdateCompanion<AppearancePreference> {
  final Value<int> id;
  final Value<bool> darkMode;
  final Value<bool> showCapacityPoints;
  final Value<bool> nuppuIntroduced;
  const AppearancePreferencesCompanion({
    this.id = const Value.absent(),
    this.darkMode = const Value.absent(),
    this.showCapacityPoints = const Value.absent(),
    this.nuppuIntroduced = const Value.absent(),
  });
  AppearancePreferencesCompanion.insert({
    this.id = const Value.absent(),
    required bool darkMode,
    this.showCapacityPoints = const Value.absent(),
    this.nuppuIntroduced = const Value.absent(),
  }) : darkMode = Value(darkMode);
  static Insertable<AppearancePreference> custom({
    Expression<int>? id,
    Expression<bool>? darkMode,
    Expression<bool>? showCapacityPoints,
    Expression<bool>? nuppuIntroduced,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (darkMode != null) 'dark_mode': darkMode,
      if (showCapacityPoints != null)
        'show_capacity_points': showCapacityPoints,
      if (nuppuIntroduced != null) 'nuppu_introduced': nuppuIntroduced,
    });
  }

  AppearancePreferencesCompanion copyWith({
    Value<int>? id,
    Value<bool>? darkMode,
    Value<bool>? showCapacityPoints,
    Value<bool>? nuppuIntroduced,
  }) {
    return AppearancePreferencesCompanion(
      id: id ?? this.id,
      darkMode: darkMode ?? this.darkMode,
      showCapacityPoints: showCapacityPoints ?? this.showCapacityPoints,
      nuppuIntroduced: nuppuIntroduced ?? this.nuppuIntroduced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (darkMode.present) {
      map['dark_mode'] = Variable<bool>(darkMode.value);
    }
    if (showCapacityPoints.present) {
      map['show_capacity_points'] = Variable<bool>(showCapacityPoints.value);
    }
    if (nuppuIntroduced.present) {
      map['nuppu_introduced'] = Variable<bool>(nuppuIntroduced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppearancePreferencesCompanion(')
          ..write('id: $id, ')
          ..write('darkMode: $darkMode, ')
          ..write('showCapacityPoints: $showCapacityPoints, ')
          ..write('nuppuIntroduced: $nuppuIntroduced')
          ..write(')'))
        .toString();
  }
}

class $SpendingEntriesTable extends SpendingEntries
    with TableInfo<$SpendingEntriesTable, SpendingEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpendingEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<int> points = GeneratedColumn<int>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, day, description, points];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'spending_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpendingEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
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
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpendingEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpendingEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}points'],
      )!,
    );
  }

  @override
  $SpendingEntriesTable createAlias(String alias) {
    return $SpendingEntriesTable(attachedDatabase, alias);
  }
}

class SpendingEntry extends DataClass implements Insertable<SpendingEntry> {
  final int id;
  final String day;
  final String description;
  final int points;
  const SpendingEntry({
    required this.id,
    required this.day,
    required this.description,
    required this.points,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['day'] = Variable<String>(day);
    map['description'] = Variable<String>(description);
    map['points'] = Variable<int>(points);
    return map;
  }

  SpendingEntriesCompanion toCompanion(bool nullToAbsent) {
    return SpendingEntriesCompanion(
      id: Value(id),
      day: Value(day),
      description: Value(description),
      points: Value(points),
    );
  }

  factory SpendingEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpendingEntry(
      id: serializer.fromJson<int>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      description: serializer.fromJson<String>(json['description']),
      points: serializer.fromJson<int>(json['points']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'day': serializer.toJson<String>(day),
      'description': serializer.toJson<String>(description),
      'points': serializer.toJson<int>(points),
    };
  }

  SpendingEntry copyWith({
    int? id,
    String? day,
    String? description,
    int? points,
  }) => SpendingEntry(
    id: id ?? this.id,
    day: day ?? this.day,
    description: description ?? this.description,
    points: points ?? this.points,
  );
  SpendingEntry copyWithCompanion(SpendingEntriesCompanion data) {
    return SpendingEntry(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      description: data.description.present
          ? data.description.value
          : this.description,
      points: data.points.present ? data.points.value : this.points,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpendingEntry(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('description: $description, ')
          ..write('points: $points')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, day, description, points);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpendingEntry &&
          other.id == this.id &&
          other.day == this.day &&
          other.description == this.description &&
          other.points == this.points);
}

class SpendingEntriesCompanion extends UpdateCompanion<SpendingEntry> {
  final Value<int> id;
  final Value<String> day;
  final Value<String> description;
  final Value<int> points;
  const SpendingEntriesCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.description = const Value.absent(),
    this.points = const Value.absent(),
  });
  SpendingEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String day,
    required String description,
    required int points,
  }) : day = Value(day),
       description = Value(description),
       points = Value(points);
  static Insertable<SpendingEntry> custom({
    Expression<int>? id,
    Expression<String>? day,
    Expression<String>? description,
    Expression<int>? points,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (description != null) 'description': description,
      if (points != null) 'points': points,
    });
  }

  SpendingEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? day,
    Value<String>? description,
    Value<int>? points,
  }) {
    return SpendingEntriesCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      description: description ?? this.description,
      points: points ?? this.points,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (points.present) {
      map['points'] = Variable<int>(points.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpendingEntriesCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('description: $description, ')
          ..write('points: $points')
          ..write(')'))
        .toString();
  }
}

class $ActionPhasePlansTable extends ActionPhasePlans
    with TableInfo<$ActionPhasePlansTable, ActionPhasePlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActionPhasePlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _actionKeyMeta = const VerificationMeta(
    'actionKey',
  );
  @override
  late final GeneratedColumn<String> actionKey = GeneratedColumn<String>(
    'action_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentStepMeta = const VerificationMeta(
    'currentStep',
  );
  @override
  late final GeneratedColumn<int> currentStep = GeneratedColumn<int>(
    'current_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _extraStepsJsonMeta = const VerificationMeta(
    'extraStepsJson',
  );
  @override
  late final GeneratedColumn<String> extraStepsJson = GeneratedColumn<String>(
    'extra_steps_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inProgressMeta = const VerificationMeta(
    'inProgress',
  );
  @override
  late final GeneratedColumn<bool> inProgress = GeneratedColumn<bool>(
    'in_progress',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("in_progress" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    actionKey,
    currentStep,
    extraStepsJson,
    inProgress,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'action_phase_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActionPhasePlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('action_key')) {
      context.handle(
        _actionKeyMeta,
        actionKey.isAcceptableOrUnknown(data['action_key']!, _actionKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_actionKeyMeta);
    }
    if (data.containsKey('current_step')) {
      context.handle(
        _currentStepMeta,
        currentStep.isAcceptableOrUnknown(
          data['current_step']!,
          _currentStepMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentStepMeta);
    }
    if (data.containsKey('extra_steps_json')) {
      context.handle(
        _extraStepsJsonMeta,
        extraStepsJson.isAcceptableOrUnknown(
          data['extra_steps_json']!,
          _extraStepsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_extraStepsJsonMeta);
    }
    if (data.containsKey('in_progress')) {
      context.handle(
        _inProgressMeta,
        inProgress.isAcceptableOrUnknown(data['in_progress']!, _inProgressMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {actionKey};
  @override
  ActionPhasePlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActionPhasePlan(
      actionKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_key'],
      )!,
      currentStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_step'],
      )!,
      extraStepsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extra_steps_json'],
      )!,
      inProgress: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}in_progress'],
      ),
    );
  }

  @override
  $ActionPhasePlansTable createAlias(String alias) {
    return $ActionPhasePlansTable(attachedDatabase, alias);
  }
}

class ActionPhasePlan extends DataClass implements Insertable<ActionPhasePlan> {
  final String actionKey;
  final int currentStep;
  final String extraStepsJson;
  final bool? inProgress;
  const ActionPhasePlan({
    required this.actionKey,
    required this.currentStep,
    required this.extraStepsJson,
    this.inProgress,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['action_key'] = Variable<String>(actionKey);
    map['current_step'] = Variable<int>(currentStep);
    map['extra_steps_json'] = Variable<String>(extraStepsJson);
    if (!nullToAbsent || inProgress != null) {
      map['in_progress'] = Variable<bool>(inProgress);
    }
    return map;
  }

  ActionPhasePlansCompanion toCompanion(bool nullToAbsent) {
    return ActionPhasePlansCompanion(
      actionKey: Value(actionKey),
      currentStep: Value(currentStep),
      extraStepsJson: Value(extraStepsJson),
      inProgress: inProgress == null && nullToAbsent
          ? const Value.absent()
          : Value(inProgress),
    );
  }

  factory ActionPhasePlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActionPhasePlan(
      actionKey: serializer.fromJson<String>(json['actionKey']),
      currentStep: serializer.fromJson<int>(json['currentStep']),
      extraStepsJson: serializer.fromJson<String>(json['extraStepsJson']),
      inProgress: serializer.fromJson<bool?>(json['inProgress']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'actionKey': serializer.toJson<String>(actionKey),
      'currentStep': serializer.toJson<int>(currentStep),
      'extraStepsJson': serializer.toJson<String>(extraStepsJson),
      'inProgress': serializer.toJson<bool?>(inProgress),
    };
  }

  ActionPhasePlan copyWith({
    String? actionKey,
    int? currentStep,
    String? extraStepsJson,
    Value<bool?> inProgress = const Value.absent(),
  }) => ActionPhasePlan(
    actionKey: actionKey ?? this.actionKey,
    currentStep: currentStep ?? this.currentStep,
    extraStepsJson: extraStepsJson ?? this.extraStepsJson,
    inProgress: inProgress.present ? inProgress.value : this.inProgress,
  );
  ActionPhasePlan copyWithCompanion(ActionPhasePlansCompanion data) {
    return ActionPhasePlan(
      actionKey: data.actionKey.present ? data.actionKey.value : this.actionKey,
      currentStep: data.currentStep.present
          ? data.currentStep.value
          : this.currentStep,
      extraStepsJson: data.extraStepsJson.present
          ? data.extraStepsJson.value
          : this.extraStepsJson,
      inProgress: data.inProgress.present
          ? data.inProgress.value
          : this.inProgress,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActionPhasePlan(')
          ..write('actionKey: $actionKey, ')
          ..write('currentStep: $currentStep, ')
          ..write('extraStepsJson: $extraStepsJson, ')
          ..write('inProgress: $inProgress')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(actionKey, currentStep, extraStepsJson, inProgress);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActionPhasePlan &&
          other.actionKey == this.actionKey &&
          other.currentStep == this.currentStep &&
          other.extraStepsJson == this.extraStepsJson &&
          other.inProgress == this.inProgress);
}

class ActionPhasePlansCompanion extends UpdateCompanion<ActionPhasePlan> {
  final Value<String> actionKey;
  final Value<int> currentStep;
  final Value<String> extraStepsJson;
  final Value<bool?> inProgress;
  final Value<int> rowid;
  const ActionPhasePlansCompanion({
    this.actionKey = const Value.absent(),
    this.currentStep = const Value.absent(),
    this.extraStepsJson = const Value.absent(),
    this.inProgress = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActionPhasePlansCompanion.insert({
    required String actionKey,
    required int currentStep,
    required String extraStepsJson,
    this.inProgress = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : actionKey = Value(actionKey),
       currentStep = Value(currentStep),
       extraStepsJson = Value(extraStepsJson);
  static Insertable<ActionPhasePlan> custom({
    Expression<String>? actionKey,
    Expression<int>? currentStep,
    Expression<String>? extraStepsJson,
    Expression<bool>? inProgress,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (actionKey != null) 'action_key': actionKey,
      if (currentStep != null) 'current_step': currentStep,
      if (extraStepsJson != null) 'extra_steps_json': extraStepsJson,
      if (inProgress != null) 'in_progress': inProgress,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActionPhasePlansCompanion copyWith({
    Value<String>? actionKey,
    Value<int>? currentStep,
    Value<String>? extraStepsJson,
    Value<bool?>? inProgress,
    Value<int>? rowid,
  }) {
    return ActionPhasePlansCompanion(
      actionKey: actionKey ?? this.actionKey,
      currentStep: currentStep ?? this.currentStep,
      extraStepsJson: extraStepsJson ?? this.extraStepsJson,
      inProgress: inProgress ?? this.inProgress,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (actionKey.present) {
      map['action_key'] = Variable<String>(actionKey.value);
    }
    if (currentStep.present) {
      map['current_step'] = Variable<int>(currentStep.value);
    }
    if (extraStepsJson.present) {
      map['extra_steps_json'] = Variable<String>(extraStepsJson.value);
    }
    if (inProgress.present) {
      map['in_progress'] = Variable<bool>(inProgress.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActionPhasePlansCompanion(')
          ..write('actionKey: $actionKey, ')
          ..write('currentStep: $currentStep, ')
          ..write('extraStepsJson: $extraStepsJson, ')
          ..write('inProgress: $inProgress, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActionFollowUpsTable extends ActionFollowUps
    with TableInfo<$ActionFollowUpsTable, ActionFollowUp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActionFollowUpsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _expiresAtMillisMeta = const VerificationMeta(
    'expiresAtMillis',
  );
  @override
  late final GeneratedColumn<int> expiresAtMillis = GeneratedColumn<int>(
    'expires_at_millis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<int> points = GeneratedColumn<int>(
    'points',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingPercentMeta = const VerificationMeta(
    'ratingPercent',
  );
  @override
  late final GeneratedColumn<int> ratingPercent = GeneratedColumn<int>(
    'rating_percent',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewedCapacityMeta = const VerificationMeta(
    'reviewedCapacity',
  );
  @override
  late final GeneratedColumn<int> reviewedCapacity = GeneratedColumn<int>(
    'reviewed_capacity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    day,
    description,
    expiresAtMillis,
    points,
    ratingPercent,
    reviewedCapacity,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'action_follow_ups';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActionFollowUp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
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
    if (data.containsKey('expires_at_millis')) {
      context.handle(
        _expiresAtMillisMeta,
        expiresAtMillis.isAcceptableOrUnknown(
          data['expires_at_millis']!,
          _expiresAtMillisMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMillisMeta);
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    }
    if (data.containsKey('rating_percent')) {
      context.handle(
        _ratingPercentMeta,
        ratingPercent.isAcceptableOrUnknown(
          data['rating_percent']!,
          _ratingPercentMeta,
        ),
      );
    }
    if (data.containsKey('reviewed_capacity')) {
      context.handle(
        _reviewedCapacityMeta,
        reviewedCapacity.isAcceptableOrUnknown(
          data['reviewed_capacity']!,
          _reviewedCapacityMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActionFollowUp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActionFollowUp(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      expiresAtMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at_millis'],
      )!,
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}points'],
      ),
      ratingPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating_percent'],
      ),
      reviewedCapacity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviewed_capacity'],
      ),
    );
  }

  @override
  $ActionFollowUpsTable createAlias(String alias) {
    return $ActionFollowUpsTable(attachedDatabase, alias);
  }
}

class ActionFollowUp extends DataClass implements Insertable<ActionFollowUp> {
  final int id;
  final String day;
  final String description;
  final int expiresAtMillis;
  final int? points;
  final int? ratingPercent;
  final int? reviewedCapacity;
  const ActionFollowUp({
    required this.id,
    required this.day,
    required this.description,
    required this.expiresAtMillis,
    this.points,
    this.ratingPercent,
    this.reviewedCapacity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['day'] = Variable<String>(day);
    map['description'] = Variable<String>(description);
    map['expires_at_millis'] = Variable<int>(expiresAtMillis);
    if (!nullToAbsent || points != null) {
      map['points'] = Variable<int>(points);
    }
    if (!nullToAbsent || ratingPercent != null) {
      map['rating_percent'] = Variable<int>(ratingPercent);
    }
    if (!nullToAbsent || reviewedCapacity != null) {
      map['reviewed_capacity'] = Variable<int>(reviewedCapacity);
    }
    return map;
  }

  ActionFollowUpsCompanion toCompanion(bool nullToAbsent) {
    return ActionFollowUpsCompanion(
      id: Value(id),
      day: Value(day),
      description: Value(description),
      expiresAtMillis: Value(expiresAtMillis),
      points: points == null && nullToAbsent
          ? const Value.absent()
          : Value(points),
      ratingPercent: ratingPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingPercent),
      reviewedCapacity: reviewedCapacity == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewedCapacity),
    );
  }

  factory ActionFollowUp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActionFollowUp(
      id: serializer.fromJson<int>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      description: serializer.fromJson<String>(json['description']),
      expiresAtMillis: serializer.fromJson<int>(json['expiresAtMillis']),
      points: serializer.fromJson<int?>(json['points']),
      ratingPercent: serializer.fromJson<int?>(json['ratingPercent']),
      reviewedCapacity: serializer.fromJson<int?>(json['reviewedCapacity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'day': serializer.toJson<String>(day),
      'description': serializer.toJson<String>(description),
      'expiresAtMillis': serializer.toJson<int>(expiresAtMillis),
      'points': serializer.toJson<int?>(points),
      'ratingPercent': serializer.toJson<int?>(ratingPercent),
      'reviewedCapacity': serializer.toJson<int?>(reviewedCapacity),
    };
  }

  ActionFollowUp copyWith({
    int? id,
    String? day,
    String? description,
    int? expiresAtMillis,
    Value<int?> points = const Value.absent(),
    Value<int?> ratingPercent = const Value.absent(),
    Value<int?> reviewedCapacity = const Value.absent(),
  }) => ActionFollowUp(
    id: id ?? this.id,
    day: day ?? this.day,
    description: description ?? this.description,
    expiresAtMillis: expiresAtMillis ?? this.expiresAtMillis,
    points: points.present ? points.value : this.points,
    ratingPercent: ratingPercent.present
        ? ratingPercent.value
        : this.ratingPercent,
    reviewedCapacity: reviewedCapacity.present
        ? reviewedCapacity.value
        : this.reviewedCapacity,
  );
  ActionFollowUp copyWithCompanion(ActionFollowUpsCompanion data) {
    return ActionFollowUp(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      description: data.description.present
          ? data.description.value
          : this.description,
      expiresAtMillis: data.expiresAtMillis.present
          ? data.expiresAtMillis.value
          : this.expiresAtMillis,
      points: data.points.present ? data.points.value : this.points,
      ratingPercent: data.ratingPercent.present
          ? data.ratingPercent.value
          : this.ratingPercent,
      reviewedCapacity: data.reviewedCapacity.present
          ? data.reviewedCapacity.value
          : this.reviewedCapacity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActionFollowUp(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('description: $description, ')
          ..write('expiresAtMillis: $expiresAtMillis, ')
          ..write('points: $points, ')
          ..write('ratingPercent: $ratingPercent, ')
          ..write('reviewedCapacity: $reviewedCapacity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    day,
    description,
    expiresAtMillis,
    points,
    ratingPercent,
    reviewedCapacity,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActionFollowUp &&
          other.id == this.id &&
          other.day == this.day &&
          other.description == this.description &&
          other.expiresAtMillis == this.expiresAtMillis &&
          other.points == this.points &&
          other.ratingPercent == this.ratingPercent &&
          other.reviewedCapacity == this.reviewedCapacity);
}

class ActionFollowUpsCompanion extends UpdateCompanion<ActionFollowUp> {
  final Value<int> id;
  final Value<String> day;
  final Value<String> description;
  final Value<int> expiresAtMillis;
  final Value<int?> points;
  final Value<int?> ratingPercent;
  final Value<int?> reviewedCapacity;
  const ActionFollowUpsCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.description = const Value.absent(),
    this.expiresAtMillis = const Value.absent(),
    this.points = const Value.absent(),
    this.ratingPercent = const Value.absent(),
    this.reviewedCapacity = const Value.absent(),
  });
  ActionFollowUpsCompanion.insert({
    this.id = const Value.absent(),
    required String day,
    required String description,
    required int expiresAtMillis,
    this.points = const Value.absent(),
    this.ratingPercent = const Value.absent(),
    this.reviewedCapacity = const Value.absent(),
  }) : day = Value(day),
       description = Value(description),
       expiresAtMillis = Value(expiresAtMillis);
  static Insertable<ActionFollowUp> custom({
    Expression<int>? id,
    Expression<String>? day,
    Expression<String>? description,
    Expression<int>? expiresAtMillis,
    Expression<int>? points,
    Expression<int>? ratingPercent,
    Expression<int>? reviewedCapacity,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (description != null) 'description': description,
      if (expiresAtMillis != null) 'expires_at_millis': expiresAtMillis,
      if (points != null) 'points': points,
      if (ratingPercent != null) 'rating_percent': ratingPercent,
      if (reviewedCapacity != null) 'reviewed_capacity': reviewedCapacity,
    });
  }

  ActionFollowUpsCompanion copyWith({
    Value<int>? id,
    Value<String>? day,
    Value<String>? description,
    Value<int>? expiresAtMillis,
    Value<int?>? points,
    Value<int?>? ratingPercent,
    Value<int?>? reviewedCapacity,
  }) {
    return ActionFollowUpsCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      description: description ?? this.description,
      expiresAtMillis: expiresAtMillis ?? this.expiresAtMillis,
      points: points ?? this.points,
      ratingPercent: ratingPercent ?? this.ratingPercent,
      reviewedCapacity: reviewedCapacity ?? this.reviewedCapacity,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (expiresAtMillis.present) {
      map['expires_at_millis'] = Variable<int>(expiresAtMillis.value);
    }
    if (points.present) {
      map['points'] = Variable<int>(points.value);
    }
    if (ratingPercent.present) {
      map['rating_percent'] = Variable<int>(ratingPercent.value);
    }
    if (reviewedCapacity.present) {
      map['reviewed_capacity'] = Variable<int>(reviewedCapacity.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActionFollowUpsCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('description: $description, ')
          ..write('expiresAtMillis: $expiresAtMillis, ')
          ..write('points: $points, ')
          ..write('ratingPercent: $ratingPercent, ')
          ..write('reviewedCapacity: $reviewedCapacity')
          ..write(')'))
        .toString();
  }
}

class $ActionRunsTable extends ActionRuns
    with TableInfo<$ActionRunsTable, ActionRun> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActionRunsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _actionKeyMeta = const VerificationMeta(
    'actionKey',
  );
  @override
  late final GeneratedColumn<String> actionKey = GeneratedColumn<String>(
    'action_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _shortcutDeltaMeta = const VerificationMeta(
    'shortcutDelta',
  );
  @override
  late final GeneratedColumn<int> shortcutDelta = GeneratedColumn<int>(
    'shortcut_delta',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMillisMeta = const VerificationMeta(
    'startedAtMillis',
  );
  @override
  late final GeneratedColumn<int> startedAtMillis = GeneratedColumn<int>(
    'started_at_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMillisMeta = const VerificationMeta(
    'completedAtMillis',
  );
  @override
  late final GeneratedColumn<int> completedAtMillis = GeneratedColumn<int>(
    'completed_at_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startingCapacityMeta = const VerificationMeta(
    'startingCapacity',
  );
  @override
  late final GeneratedColumn<int> startingCapacity = GeneratedColumn<int>(
    'starting_capacity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    actionKey,
    description,
    completed,
    shortcutDelta,
    startedAtMillis,
    completedAtMillis,
    startingCapacity,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'action_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActionRun> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('action_key')) {
      context.handle(
        _actionKeyMeta,
        actionKey.isAcceptableOrUnknown(data['action_key']!, _actionKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_actionKeyMeta);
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
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('shortcut_delta')) {
      context.handle(
        _shortcutDeltaMeta,
        shortcutDelta.isAcceptableOrUnknown(
          data['shortcut_delta']!,
          _shortcutDeltaMeta,
        ),
      );
    }
    if (data.containsKey('started_at_millis')) {
      context.handle(
        _startedAtMillisMeta,
        startedAtMillis.isAcceptableOrUnknown(
          data['started_at_millis']!,
          _startedAtMillisMeta,
        ),
      );
    }
    if (data.containsKey('completed_at_millis')) {
      context.handle(
        _completedAtMillisMeta,
        completedAtMillis.isAcceptableOrUnknown(
          data['completed_at_millis']!,
          _completedAtMillisMeta,
        ),
      );
    }
    if (data.containsKey('starting_capacity')) {
      context.handle(
        _startingCapacityMeta,
        startingCapacity.isAcceptableOrUnknown(
          data['starting_capacity']!,
          _startingCapacityMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActionRun map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActionRun(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      actionKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_key'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      shortcutDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shortcut_delta'],
      ),
      startedAtMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_millis'],
      ),
      completedAtMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_millis'],
      ),
      startingCapacity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}starting_capacity'],
      ),
    );
  }

  @override
  $ActionRunsTable createAlias(String alias) {
    return $ActionRunsTable(attachedDatabase, alias);
  }
}

class ActionRun extends DataClass implements Insertable<ActionRun> {
  final int id;
  final String actionKey;
  final String description;
  final bool completed;
  final int? shortcutDelta;
  final int? startedAtMillis;
  final int? completedAtMillis;
  final int? startingCapacity;
  const ActionRun({
    required this.id,
    required this.actionKey,
    required this.description,
    required this.completed,
    this.shortcutDelta,
    this.startedAtMillis,
    this.completedAtMillis,
    this.startingCapacity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['action_key'] = Variable<String>(actionKey);
    map['description'] = Variable<String>(description);
    map['completed'] = Variable<bool>(completed);
    if (!nullToAbsent || shortcutDelta != null) {
      map['shortcut_delta'] = Variable<int>(shortcutDelta);
    }
    if (!nullToAbsent || startedAtMillis != null) {
      map['started_at_millis'] = Variable<int>(startedAtMillis);
    }
    if (!nullToAbsent || completedAtMillis != null) {
      map['completed_at_millis'] = Variable<int>(completedAtMillis);
    }
    if (!nullToAbsent || startingCapacity != null) {
      map['starting_capacity'] = Variable<int>(startingCapacity);
    }
    return map;
  }

  ActionRunsCompanion toCompanion(bool nullToAbsent) {
    return ActionRunsCompanion(
      id: Value(id),
      actionKey: Value(actionKey),
      description: Value(description),
      completed: Value(completed),
      shortcutDelta: shortcutDelta == null && nullToAbsent
          ? const Value.absent()
          : Value(shortcutDelta),
      startedAtMillis: startedAtMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAtMillis),
      completedAtMillis: completedAtMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAtMillis),
      startingCapacity: startingCapacity == null && nullToAbsent
          ? const Value.absent()
          : Value(startingCapacity),
    );
  }

  factory ActionRun.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActionRun(
      id: serializer.fromJson<int>(json['id']),
      actionKey: serializer.fromJson<String>(json['actionKey']),
      description: serializer.fromJson<String>(json['description']),
      completed: serializer.fromJson<bool>(json['completed']),
      shortcutDelta: serializer.fromJson<int?>(json['shortcutDelta']),
      startedAtMillis: serializer.fromJson<int?>(json['startedAtMillis']),
      completedAtMillis: serializer.fromJson<int?>(json['completedAtMillis']),
      startingCapacity: serializer.fromJson<int?>(json['startingCapacity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'actionKey': serializer.toJson<String>(actionKey),
      'description': serializer.toJson<String>(description),
      'completed': serializer.toJson<bool>(completed),
      'shortcutDelta': serializer.toJson<int?>(shortcutDelta),
      'startedAtMillis': serializer.toJson<int?>(startedAtMillis),
      'completedAtMillis': serializer.toJson<int?>(completedAtMillis),
      'startingCapacity': serializer.toJson<int?>(startingCapacity),
    };
  }

  ActionRun copyWith({
    int? id,
    String? actionKey,
    String? description,
    bool? completed,
    Value<int?> shortcutDelta = const Value.absent(),
    Value<int?> startedAtMillis = const Value.absent(),
    Value<int?> completedAtMillis = const Value.absent(),
    Value<int?> startingCapacity = const Value.absent(),
  }) => ActionRun(
    id: id ?? this.id,
    actionKey: actionKey ?? this.actionKey,
    description: description ?? this.description,
    completed: completed ?? this.completed,
    shortcutDelta: shortcutDelta.present
        ? shortcutDelta.value
        : this.shortcutDelta,
    startedAtMillis: startedAtMillis.present
        ? startedAtMillis.value
        : this.startedAtMillis,
    completedAtMillis: completedAtMillis.present
        ? completedAtMillis.value
        : this.completedAtMillis,
    startingCapacity: startingCapacity.present
        ? startingCapacity.value
        : this.startingCapacity,
  );
  ActionRun copyWithCompanion(ActionRunsCompanion data) {
    return ActionRun(
      id: data.id.present ? data.id.value : this.id,
      actionKey: data.actionKey.present ? data.actionKey.value : this.actionKey,
      description: data.description.present
          ? data.description.value
          : this.description,
      completed: data.completed.present ? data.completed.value : this.completed,
      shortcutDelta: data.shortcutDelta.present
          ? data.shortcutDelta.value
          : this.shortcutDelta,
      startedAtMillis: data.startedAtMillis.present
          ? data.startedAtMillis.value
          : this.startedAtMillis,
      completedAtMillis: data.completedAtMillis.present
          ? data.completedAtMillis.value
          : this.completedAtMillis,
      startingCapacity: data.startingCapacity.present
          ? data.startingCapacity.value
          : this.startingCapacity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActionRun(')
          ..write('id: $id, ')
          ..write('actionKey: $actionKey, ')
          ..write('description: $description, ')
          ..write('completed: $completed, ')
          ..write('shortcutDelta: $shortcutDelta, ')
          ..write('startedAtMillis: $startedAtMillis, ')
          ..write('completedAtMillis: $completedAtMillis, ')
          ..write('startingCapacity: $startingCapacity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    actionKey,
    description,
    completed,
    shortcutDelta,
    startedAtMillis,
    completedAtMillis,
    startingCapacity,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActionRun &&
          other.id == this.id &&
          other.actionKey == this.actionKey &&
          other.description == this.description &&
          other.completed == this.completed &&
          other.shortcutDelta == this.shortcutDelta &&
          other.startedAtMillis == this.startedAtMillis &&
          other.completedAtMillis == this.completedAtMillis &&
          other.startingCapacity == this.startingCapacity);
}

class ActionRunsCompanion extends UpdateCompanion<ActionRun> {
  final Value<int> id;
  final Value<String> actionKey;
  final Value<String> description;
  final Value<bool> completed;
  final Value<int?> shortcutDelta;
  final Value<int?> startedAtMillis;
  final Value<int?> completedAtMillis;
  final Value<int?> startingCapacity;
  const ActionRunsCompanion({
    this.id = const Value.absent(),
    this.actionKey = const Value.absent(),
    this.description = const Value.absent(),
    this.completed = const Value.absent(),
    this.shortcutDelta = const Value.absent(),
    this.startedAtMillis = const Value.absent(),
    this.completedAtMillis = const Value.absent(),
    this.startingCapacity = const Value.absent(),
  });
  ActionRunsCompanion.insert({
    this.id = const Value.absent(),
    required String actionKey,
    required String description,
    this.completed = const Value.absent(),
    this.shortcutDelta = const Value.absent(),
    this.startedAtMillis = const Value.absent(),
    this.completedAtMillis = const Value.absent(),
    this.startingCapacity = const Value.absent(),
  }) : actionKey = Value(actionKey),
       description = Value(description);
  static Insertable<ActionRun> custom({
    Expression<int>? id,
    Expression<String>? actionKey,
    Expression<String>? description,
    Expression<bool>? completed,
    Expression<int>? shortcutDelta,
    Expression<int>? startedAtMillis,
    Expression<int>? completedAtMillis,
    Expression<int>? startingCapacity,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (actionKey != null) 'action_key': actionKey,
      if (description != null) 'description': description,
      if (completed != null) 'completed': completed,
      if (shortcutDelta != null) 'shortcut_delta': shortcutDelta,
      if (startedAtMillis != null) 'started_at_millis': startedAtMillis,
      if (completedAtMillis != null) 'completed_at_millis': completedAtMillis,
      if (startingCapacity != null) 'starting_capacity': startingCapacity,
    });
  }

  ActionRunsCompanion copyWith({
    Value<int>? id,
    Value<String>? actionKey,
    Value<String>? description,
    Value<bool>? completed,
    Value<int?>? shortcutDelta,
    Value<int?>? startedAtMillis,
    Value<int?>? completedAtMillis,
    Value<int?>? startingCapacity,
  }) {
    return ActionRunsCompanion(
      id: id ?? this.id,
      actionKey: actionKey ?? this.actionKey,
      description: description ?? this.description,
      completed: completed ?? this.completed,
      shortcutDelta: shortcutDelta ?? this.shortcutDelta,
      startedAtMillis: startedAtMillis ?? this.startedAtMillis,
      completedAtMillis: completedAtMillis ?? this.completedAtMillis,
      startingCapacity: startingCapacity ?? this.startingCapacity,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (actionKey.present) {
      map['action_key'] = Variable<String>(actionKey.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (shortcutDelta.present) {
      map['shortcut_delta'] = Variable<int>(shortcutDelta.value);
    }
    if (startedAtMillis.present) {
      map['started_at_millis'] = Variable<int>(startedAtMillis.value);
    }
    if (completedAtMillis.present) {
      map['completed_at_millis'] = Variable<int>(completedAtMillis.value);
    }
    if (startingCapacity.present) {
      map['starting_capacity'] = Variable<int>(startingCapacity.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActionRunsCompanion(')
          ..write('id: $id, ')
          ..write('actionKey: $actionKey, ')
          ..write('description: $description, ')
          ..write('completed: $completed, ')
          ..write('shortcutDelta: $shortcutDelta, ')
          ..write('startedAtMillis: $startedAtMillis, ')
          ..write('completedAtMillis: $completedAtMillis, ')
          ..write('startingCapacity: $startingCapacity')
          ..write(')'))
        .toString();
  }
}

class $ActionStepVisitsTable extends ActionStepVisits
    with TableInfo<$ActionStepVisitsTable, ActionStepVisit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActionStepVisitsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  @override
  late final GeneratedColumn<int> runId = GeneratedColumn<int>(
    'run_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES action_runs (id)',
    ),
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deltaMeta = const VerificationMeta('delta');
  @override
  late final GeneratedColumn<int> delta = GeneratedColumn<int>(
    'delta',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, runId, step, completed, delta];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'action_step_visits';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActionStepVisit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('run_id')) {
      context.handle(
        _runIdMeta,
        runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta),
      );
    } else if (isInserting) {
      context.missing(_runIdMeta);
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    } else if (isInserting) {
      context.missing(_stepMeta);
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('delta')) {
      context.handle(
        _deltaMeta,
        delta.isAcceptableOrUnknown(data['delta']!, _deltaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActionStepVisit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActionStepVisit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      runId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}run_id'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      delta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta'],
      ),
    );
  }

  @override
  $ActionStepVisitsTable createAlias(String alias) {
    return $ActionStepVisitsTable(attachedDatabase, alias);
  }
}

class ActionStepVisit extends DataClass implements Insertable<ActionStepVisit> {
  final int id;
  final int runId;
  final int step;
  final bool completed;
  final int? delta;
  const ActionStepVisit({
    required this.id,
    required this.runId,
    required this.step,
    required this.completed,
    this.delta,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['run_id'] = Variable<int>(runId);
    map['step'] = Variable<int>(step);
    map['completed'] = Variable<bool>(completed);
    if (!nullToAbsent || delta != null) {
      map['delta'] = Variable<int>(delta);
    }
    return map;
  }

  ActionStepVisitsCompanion toCompanion(bool nullToAbsent) {
    return ActionStepVisitsCompanion(
      id: Value(id),
      runId: Value(runId),
      step: Value(step),
      completed: Value(completed),
      delta: delta == null && nullToAbsent
          ? const Value.absent()
          : Value(delta),
    );
  }

  factory ActionStepVisit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActionStepVisit(
      id: serializer.fromJson<int>(json['id']),
      runId: serializer.fromJson<int>(json['runId']),
      step: serializer.fromJson<int>(json['step']),
      completed: serializer.fromJson<bool>(json['completed']),
      delta: serializer.fromJson<int?>(json['delta']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'runId': serializer.toJson<int>(runId),
      'step': serializer.toJson<int>(step),
      'completed': serializer.toJson<bool>(completed),
      'delta': serializer.toJson<int?>(delta),
    };
  }

  ActionStepVisit copyWith({
    int? id,
    int? runId,
    int? step,
    bool? completed,
    Value<int?> delta = const Value.absent(),
  }) => ActionStepVisit(
    id: id ?? this.id,
    runId: runId ?? this.runId,
    step: step ?? this.step,
    completed: completed ?? this.completed,
    delta: delta.present ? delta.value : this.delta,
  );
  ActionStepVisit copyWithCompanion(ActionStepVisitsCompanion data) {
    return ActionStepVisit(
      id: data.id.present ? data.id.value : this.id,
      runId: data.runId.present ? data.runId.value : this.runId,
      step: data.step.present ? data.step.value : this.step,
      completed: data.completed.present ? data.completed.value : this.completed,
      delta: data.delta.present ? data.delta.value : this.delta,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActionStepVisit(')
          ..write('id: $id, ')
          ..write('runId: $runId, ')
          ..write('step: $step, ')
          ..write('completed: $completed, ')
          ..write('delta: $delta')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, runId, step, completed, delta);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActionStepVisit &&
          other.id == this.id &&
          other.runId == this.runId &&
          other.step == this.step &&
          other.completed == this.completed &&
          other.delta == this.delta);
}

class ActionStepVisitsCompanion extends UpdateCompanion<ActionStepVisit> {
  final Value<int> id;
  final Value<int> runId;
  final Value<int> step;
  final Value<bool> completed;
  final Value<int?> delta;
  const ActionStepVisitsCompanion({
    this.id = const Value.absent(),
    this.runId = const Value.absent(),
    this.step = const Value.absent(),
    this.completed = const Value.absent(),
    this.delta = const Value.absent(),
  });
  ActionStepVisitsCompanion.insert({
    this.id = const Value.absent(),
    required int runId,
    required int step,
    this.completed = const Value.absent(),
    this.delta = const Value.absent(),
  }) : runId = Value(runId),
       step = Value(step);
  static Insertable<ActionStepVisit> custom({
    Expression<int>? id,
    Expression<int>? runId,
    Expression<int>? step,
    Expression<bool>? completed,
    Expression<int>? delta,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (runId != null) 'run_id': runId,
      if (step != null) 'step': step,
      if (completed != null) 'completed': completed,
      if (delta != null) 'delta': delta,
    });
  }

  ActionStepVisitsCompanion copyWith({
    Value<int>? id,
    Value<int>? runId,
    Value<int>? step,
    Value<bool>? completed,
    Value<int?>? delta,
  }) {
    return ActionStepVisitsCompanion(
      id: id ?? this.id,
      runId: runId ?? this.runId,
      step: step ?? this.step,
      completed: completed ?? this.completed,
      delta: delta ?? this.delta,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (runId.present) {
      map['run_id'] = Variable<int>(runId.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (delta.present) {
      map['delta'] = Variable<int>(delta.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActionStepVisitsCompanion(')
          ..write('id: $id, ')
          ..write('runId: $runId, ')
          ..write('step: $step, ')
          ..write('completed: $completed, ')
          ..write('delta: $delta')
          ..write(')'))
        .toString();
  }
}

class $ActionPreparationsTable extends ActionPreparations
    with TableInfo<$ActionPreparationsTable, ActionPreparation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActionPreparationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _actionKeyMeta = const VerificationMeta(
    'actionKey',
  );
  @override
  late final GeneratedColumn<String> actionKey = GeneratedColumn<String>(
    'action_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preparationKeyMeta = const VerificationMeta(
    'preparationKey',
  );
  @override
  late final GeneratedColumn<String> preparationKey = GeneratedColumn<String>(
    'preparation_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [actionKey, preparationKey];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'action_preparations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActionPreparation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('action_key')) {
      context.handle(
        _actionKeyMeta,
        actionKey.isAcceptableOrUnknown(data['action_key']!, _actionKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_actionKeyMeta);
    }
    if (data.containsKey('preparation_key')) {
      context.handle(
        _preparationKeyMeta,
        preparationKey.isAcceptableOrUnknown(
          data['preparation_key']!,
          _preparationKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_preparationKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {actionKey};
  @override
  ActionPreparation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActionPreparation(
      actionKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_key'],
      )!,
      preparationKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preparation_key'],
      )!,
    );
  }

  @override
  $ActionPreparationsTable createAlias(String alias) {
    return $ActionPreparationsTable(attachedDatabase, alias);
  }
}

class ActionPreparation extends DataClass
    implements Insertable<ActionPreparation> {
  final String actionKey;
  final String preparationKey;
  const ActionPreparation({
    required this.actionKey,
    required this.preparationKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['action_key'] = Variable<String>(actionKey);
    map['preparation_key'] = Variable<String>(preparationKey);
    return map;
  }

  ActionPreparationsCompanion toCompanion(bool nullToAbsent) {
    return ActionPreparationsCompanion(
      actionKey: Value(actionKey),
      preparationKey: Value(preparationKey),
    );
  }

  factory ActionPreparation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActionPreparation(
      actionKey: serializer.fromJson<String>(json['actionKey']),
      preparationKey: serializer.fromJson<String>(json['preparationKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'actionKey': serializer.toJson<String>(actionKey),
      'preparationKey': serializer.toJson<String>(preparationKey),
    };
  }

  ActionPreparation copyWith({String? actionKey, String? preparationKey}) =>
      ActionPreparation(
        actionKey: actionKey ?? this.actionKey,
        preparationKey: preparationKey ?? this.preparationKey,
      );
  ActionPreparation copyWithCompanion(ActionPreparationsCompanion data) {
    return ActionPreparation(
      actionKey: data.actionKey.present ? data.actionKey.value : this.actionKey,
      preparationKey: data.preparationKey.present
          ? data.preparationKey.value
          : this.preparationKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActionPreparation(')
          ..write('actionKey: $actionKey, ')
          ..write('preparationKey: $preparationKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(actionKey, preparationKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActionPreparation &&
          other.actionKey == this.actionKey &&
          other.preparationKey == this.preparationKey);
}

class ActionPreparationsCompanion extends UpdateCompanion<ActionPreparation> {
  final Value<String> actionKey;
  final Value<String> preparationKey;
  final Value<int> rowid;
  const ActionPreparationsCompanion({
    this.actionKey = const Value.absent(),
    this.preparationKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActionPreparationsCompanion.insert({
    required String actionKey,
    required String preparationKey,
    this.rowid = const Value.absent(),
  }) : actionKey = Value(actionKey),
       preparationKey = Value(preparationKey);
  static Insertable<ActionPreparation> custom({
    Expression<String>? actionKey,
    Expression<String>? preparationKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (actionKey != null) 'action_key': actionKey,
      if (preparationKey != null) 'preparation_key': preparationKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActionPreparationsCompanion copyWith({
    Value<String>? actionKey,
    Value<String>? preparationKey,
    Value<int>? rowid,
  }) {
    return ActionPreparationsCompanion(
      actionKey: actionKey ?? this.actionKey,
      preparationKey: preparationKey ?? this.preparationKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (actionKey.present) {
      map['action_key'] = Variable<String>(actionKey.value);
    }
    if (preparationKey.present) {
      map['preparation_key'] = Variable<String>(preparationKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActionPreparationsCompanion(')
          ..write('actionKey: $actionKey, ')
          ..write('preparationKey: $preparationKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $ActivitiesTable activities = $ActivitiesTable(this);
  late final $ReflectionsTable reflections = $ReflectionsTable(this);
  late final $DailyChoicesTable dailyChoices = $DailyChoicesTable(this);
  late final $AppearancePreferencesTable appearancePreferences =
      $AppearancePreferencesTable(this);
  late final $SpendingEntriesTable spendingEntries = $SpendingEntriesTable(
    this,
  );
  late final $ActionPhasePlansTable actionPhasePlans = $ActionPhasePlansTable(
    this,
  );
  late final $ActionFollowUpsTable actionFollowUps = $ActionFollowUpsTable(
    this,
  );
  late final $ActionRunsTable actionRuns = $ActionRunsTable(this);
  late final $ActionStepVisitsTable actionStepVisits = $ActionStepVisitsTable(
    this,
  );
  late final $ActionPreparationsTable actionPreparations =
      $ActionPreparationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    activities,
    reflections,
    dailyChoices,
    appearancePreferences,
    spendingEntries,
    actionPhasePlans,
    actionFollowUps,
    actionRuns,
    actionStepVisits,
    actionPreparations,
  ];
}

typedef $$ActivitiesTableCreateCompanionBuilder = ActivitiesCompanion Function({
  Value<int> id,
  required String description,
  Value<int?> expectedEffort,
  Value<bool> paused,
});
typedef $$ActivitiesTableUpdateCompanionBuilder = ActivitiesCompanion Function({
  Value<int> id,
  Value<String> description,
  Value<int?> expectedEffort,
  Value<bool> paused,
});

final class $$ActivitiesTableReferences
    extends BaseReferences<_$LocalDatabase, $ActivitiesTable, Activity> {
  $$ActivitiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ReflectionsTable, List<Reflection>>
  _reflectionsRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.reflections,
    aliasName: 'activities__id__reflections__activity_id',
  );

  $$ReflectionsTableProcessedTableManager get reflectionsRefs {
    final manager = $$ReflectionsTableTableManager(
      $_db,
      $_db.reflections,
    ).filter((f) => f.activityId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_reflectionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ActivitiesTableFilterComposer
    extends Composer<_$LocalDatabase, $ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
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

  ColumnFilters<int> get expectedEffort => $composableBuilder(
    column: $table.expectedEffort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get paused => $composableBuilder(
    column: $table.paused,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> reflectionsRefs(
    Expression<bool> Function($$ReflectionsTableFilterComposer f) f,
  ) {
    final $$ReflectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reflections,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReflectionsTableFilterComposer(
            $db: $db,
            $table: $db.reflections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ActivitiesTableOrderingComposer
    extends Composer<_$LocalDatabase, $ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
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

  ColumnOrderings<int> get expectedEffort => $composableBuilder(
    column: $table.expectedEffort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get paused => $composableBuilder(
    column: $table.paused,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivitiesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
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

  GeneratedColumn<int> get expectedEffort => $composableBuilder(
    column: $table.expectedEffort,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get paused =>
      $composableBuilder(column: $table.paused, builder: (column) => column);

  Expression<T> reflectionsRefs<T extends Object>(
    Expression<T> Function($$ReflectionsTableAnnotationComposer a) f,
  ) {
    final $$ReflectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reflections,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReflectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.reflections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ActivitiesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ActivitiesTable,
          Activity,
          $$ActivitiesTableFilterComposer,
          $$ActivitiesTableOrderingComposer,
          $$ActivitiesTableAnnotationComposer,
          $$ActivitiesTableCreateCompanionBuilder,
          $$ActivitiesTableUpdateCompanionBuilder,
          (Activity, $$ActivitiesTableReferences),
          Activity,
          PrefetchHooks Function({bool reflectionsRefs})
        > {
  $$ActivitiesTableTableManager(_$LocalDatabase db, $ActivitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int?> expectedEffort = const Value.absent(),
                Value<bool> paused = const Value.absent(),
              }) => ActivitiesCompanion(
                id: id,
                description: description,
                expectedEffort: expectedEffort,
                paused: paused,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String description,
                Value<int?> expectedEffort = const Value.absent(),
                Value<bool> paused = const Value.absent(),
              }) => ActivitiesCompanion.insert(
                id: id,
                description: description,
                expectedEffort: expectedEffort,
                paused: paused,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivitiesTable, Activity>(table),
                  $$ActivitiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reflectionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (reflectionsRefs) db.reflections],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (reflectionsRefs)
                    await $_getPrefetchedDataByColumns<
                      Activity,
                      $ActivitiesTable,
                      Reflection,
                      $ReflectionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ActivitiesTableReferences
                          ._reflectionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ActivitiesTableReferences(
                            db,
                            table,
                            p0,
                          ).reflectionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'activity_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ActivitiesTable,
      Activity,
      $$ActivitiesTableFilterComposer,
      $$ActivitiesTableOrderingComposer,
      $$ActivitiesTableAnnotationComposer,
      $$ActivitiesTableCreateCompanionBuilder,
      $$ActivitiesTableUpdateCompanionBuilder,
      (Activity, $$ActivitiesTableReferences),
      Activity,
      PrefetchHooks Function({bool reflectionsRefs})
    >;
typedef $$ReflectionsTableCreateCompanionBuilder =
    ReflectionsCompanion Function({
      Value<int> id,
      required int activityId,
      Value<int?> benefit,
      Value<int?> effort,
      Value<int?> startingDifficulty,
      Value<bool> feltWorseLater,
    });
typedef $$ReflectionsTableUpdateCompanionBuilder =
    ReflectionsCompanion Function({
      Value<int> id,
      Value<int> activityId,
      Value<int?> benefit,
      Value<int?> effort,
      Value<int?> startingDifficulty,
      Value<bool> feltWorseLater,
    });

final class $$ReflectionsTableReferences
    extends BaseReferences<_$LocalDatabase, $ReflectionsTable, Reflection> {
  $$ReflectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ActivitiesTable _activityIdTable(_$LocalDatabase db) =>
      db.activities.createAlias('reflections__activity_id__activities__id');

  $$ActivitiesTableProcessedTableManager get activityId {
    final $_column = $_itemColumn<int>('activity_id')!;

    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReflectionsTableFilterComposer
    extends Composer<_$LocalDatabase, $ReflectionsTable> {
  $$ReflectionsTableFilterComposer({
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

  ColumnFilters<int> get benefit => $composableBuilder(
    column: $table.benefit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startingDifficulty => $composableBuilder(
    column: $table.startingDifficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get feltWorseLater => $composableBuilder(
    column: $table.feltWorseLater,
    builder: (column) => ColumnFilters(column),
  );

  $$ActivitiesTableFilterComposer get activityId {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReflectionsTableOrderingComposer
    extends Composer<_$LocalDatabase, $ReflectionsTable> {
  $$ReflectionsTableOrderingComposer({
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

  ColumnOrderings<int> get benefit => $composableBuilder(
    column: $table.benefit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startingDifficulty => $composableBuilder(
    column: $table.startingDifficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get feltWorseLater => $composableBuilder(
    column: $table.feltWorseLater,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActivitiesTableOrderingComposer get activityId {
    final $$ActivitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableOrderingComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReflectionsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $ReflectionsTable> {
  $$ReflectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get benefit =>
      $composableBuilder(column: $table.benefit, builder: (column) => column);

  GeneratedColumn<int> get effort =>
      $composableBuilder(column: $table.effort, builder: (column) => column);

  GeneratedColumn<int> get startingDifficulty => $composableBuilder(
    column: $table.startingDifficulty,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get feltWorseLater => $composableBuilder(
    column: $table.feltWorseLater,
    builder: (column) => column,
  );

  $$ActivitiesTableAnnotationComposer get activityId {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReflectionsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ReflectionsTable,
          Reflection,
          $$ReflectionsTableFilterComposer,
          $$ReflectionsTableOrderingComposer,
          $$ReflectionsTableAnnotationComposer,
          $$ReflectionsTableCreateCompanionBuilder,
          $$ReflectionsTableUpdateCompanionBuilder,
          (Reflection, $$ReflectionsTableReferences),
          Reflection,
          PrefetchHooks Function({bool activityId})
        > {
  $$ReflectionsTableTableManager(_$LocalDatabase db, $ReflectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReflectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReflectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReflectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> activityId = const Value.absent(),
                Value<int?> benefit = const Value.absent(),
                Value<int?> effort = const Value.absent(),
                Value<int?> startingDifficulty = const Value.absent(),
                Value<bool> feltWorseLater = const Value.absent(),
              }) => ReflectionsCompanion(
                id: id,
                activityId: activityId,
                benefit: benefit,
                effort: effort,
                startingDifficulty: startingDifficulty,
                feltWorseLater: feltWorseLater,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int activityId,
                Value<int?> benefit = const Value.absent(),
                Value<int?> effort = const Value.absent(),
                Value<int?> startingDifficulty = const Value.absent(),
                Value<bool> feltWorseLater = const Value.absent(),
              }) => ReflectionsCompanion.insert(
                id: id,
                activityId: activityId,
                benefit: benefit,
                effort: effort,
                startingDifficulty: startingDifficulty,
                feltWorseLater: feltWorseLater,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReflectionsTable, Reflection>(table),
                  $$ReflectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({activityId = false}) {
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
                    if (activityId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.activityId,
                        referencedTable: $$ReflectionsTableReferences
                            ._activityIdTable(db),
                        referencedColumn: $$ReflectionsTableReferences
                            ._activityIdTable(db)
                            .id,
                      ) as T;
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

typedef $$ReflectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ReflectionsTable,
      Reflection,
      $$ReflectionsTableFilterComposer,
      $$ReflectionsTableOrderingComposer,
      $$ReflectionsTableAnnotationComposer,
      $$ReflectionsTableCreateCompanionBuilder,
      $$ReflectionsTableUpdateCompanionBuilder,
      (Reflection, $$ReflectionsTableReferences),
      Reflection,
      PrefetchHooks Function({bool activityId})
    >;
typedef $$DailyChoicesTableCreateCompanionBuilder =
    DailyChoicesCompanion Function({
      required String day,
      Value<int?> capacity,
      Value<int?> balance,
      Value<bool> quiet,
      Value<int> rowid,
    });
typedef $$DailyChoicesTableUpdateCompanionBuilder =
    DailyChoicesCompanion Function({
      Value<String> day,
      Value<int?> capacity,
      Value<int?> balance,
      Value<bool> quiet,
      Value<int> rowid,
    });

class $$DailyChoicesTableFilterComposer
    extends Composer<_$LocalDatabase, $DailyChoicesTable> {
  $$DailyChoicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get quiet => $composableBuilder(
    column: $table.quiet,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyChoicesTableOrderingComposer
    extends Composer<_$LocalDatabase, $DailyChoicesTable> {
  $$DailyChoicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get quiet => $composableBuilder(
    column: $table.quiet,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyChoicesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $DailyChoicesTable> {
  $$DailyChoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get capacity =>
      $composableBuilder(column: $table.capacity, builder: (column) => column);

  GeneratedColumn<int> get balance =>
      $composableBuilder(column: $table.balance, builder: (column) => column);

  GeneratedColumn<bool> get quiet =>
      $composableBuilder(column: $table.quiet, builder: (column) => column);
}

class $$DailyChoicesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $DailyChoicesTable,
          DailyChoice,
          $$DailyChoicesTableFilterComposer,
          $$DailyChoicesTableOrderingComposer,
          $$DailyChoicesTableAnnotationComposer,
          $$DailyChoicesTableCreateCompanionBuilder,
          $$DailyChoicesTableUpdateCompanionBuilder,
          (
            DailyChoice,
            BaseReferences<_$LocalDatabase, $DailyChoicesTable, DailyChoice>,
          ),
          DailyChoice,
          PrefetchHooks Function()
        > {
  $$DailyChoicesTableTableManager(_$LocalDatabase db, $DailyChoicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyChoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyChoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyChoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<int?> capacity = const Value.absent(),
                Value<int?> balance = const Value.absent(),
                Value<bool> quiet = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyChoicesCompanion(
                day: day,
                capacity: capacity,
                balance: balance,
                quiet: quiet,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                Value<int?> capacity = const Value.absent(),
                Value<int?> balance = const Value.absent(),
                Value<bool> quiet = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyChoicesCompanion.insert(
                day: day,
                capacity: capacity,
                balance: balance,
                quiet: quiet,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyChoicesTable, DailyChoice>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $DailyChoicesTable,
                    DailyChoice
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyChoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $DailyChoicesTable,
      DailyChoice,
      $$DailyChoicesTableFilterComposer,
      $$DailyChoicesTableOrderingComposer,
      $$DailyChoicesTableAnnotationComposer,
      $$DailyChoicesTableCreateCompanionBuilder,
      $$DailyChoicesTableUpdateCompanionBuilder,
      (
        DailyChoice,
        BaseReferences<_$LocalDatabase, $DailyChoicesTable, DailyChoice>,
      ),
      DailyChoice,
      PrefetchHooks Function()
    >;
typedef $$AppearancePreferencesTableCreateCompanionBuilder =
    AppearancePreferencesCompanion Function({
      Value<int> id,
      required bool darkMode,
      Value<bool> showCapacityPoints,
      Value<bool> nuppuIntroduced,
    });
typedef $$AppearancePreferencesTableUpdateCompanionBuilder =
    AppearancePreferencesCompanion Function({
      Value<int> id,
      Value<bool> darkMode,
      Value<bool> showCapacityPoints,
      Value<bool> nuppuIntroduced,
    });

class $$AppearancePreferencesTableFilterComposer
    extends Composer<_$LocalDatabase, $AppearancePreferencesTable> {
  $$AppearancePreferencesTableFilterComposer({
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

  ColumnFilters<bool> get darkMode => $composableBuilder(
    column: $table.darkMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showCapacityPoints => $composableBuilder(
    column: $table.showCapacityPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get nuppuIntroduced => $composableBuilder(
    column: $table.nuppuIntroduced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppearancePreferencesTableOrderingComposer
    extends Composer<_$LocalDatabase, $AppearancePreferencesTable> {
  $$AppearancePreferencesTableOrderingComposer({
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

  ColumnOrderings<bool> get darkMode => $composableBuilder(
    column: $table.darkMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showCapacityPoints => $composableBuilder(
    column: $table.showCapacityPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get nuppuIntroduced => $composableBuilder(
    column: $table.nuppuIntroduced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppearancePreferencesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $AppearancePreferencesTable> {
  $$AppearancePreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get darkMode =>
      $composableBuilder(column: $table.darkMode, builder: (column) => column);

  GeneratedColumn<bool> get showCapacityPoints => $composableBuilder(
    column: $table.showCapacityPoints,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get nuppuIntroduced => $composableBuilder(
    column: $table.nuppuIntroduced,
    builder: (column) => column,
  );
}

class $$AppearancePreferencesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $AppearancePreferencesTable,
          AppearancePreference,
          $$AppearancePreferencesTableFilterComposer,
          $$AppearancePreferencesTableOrderingComposer,
          $$AppearancePreferencesTableAnnotationComposer,
          $$AppearancePreferencesTableCreateCompanionBuilder,
          $$AppearancePreferencesTableUpdateCompanionBuilder,
          (
            AppearancePreference,
            BaseReferences<
              _$LocalDatabase,
              $AppearancePreferencesTable,
              AppearancePreference
            >,
          ),
          AppearancePreference,
          PrefetchHooks Function()
        > {
  $$AppearancePreferencesTableTableManager(
    _$LocalDatabase db,
    $AppearancePreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppearancePreferencesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AppearancePreferencesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AppearancePreferencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> darkMode = const Value.absent(),
                Value<bool> showCapacityPoints = const Value.absent(),
                Value<bool> nuppuIntroduced = const Value.absent(),
              }) => AppearancePreferencesCompanion(
                id: id,
                darkMode: darkMode,
                showCapacityPoints: showCapacityPoints,
                nuppuIntroduced: nuppuIntroduced,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required bool darkMode,
                Value<bool> showCapacityPoints = const Value.absent(),
                Value<bool> nuppuIntroduced = const Value.absent(),
              }) => AppearancePreferencesCompanion.insert(
                id: id,
                darkMode: darkMode,
                showCapacityPoints: showCapacityPoints,
                nuppuIntroduced: nuppuIntroduced,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AppearancePreferencesTable,
                    AppearancePreference
                  >(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $AppearancePreferencesTable,
                    AppearancePreference
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppearancePreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $AppearancePreferencesTable,
      AppearancePreference,
      $$AppearancePreferencesTableFilterComposer,
      $$AppearancePreferencesTableOrderingComposer,
      $$AppearancePreferencesTableAnnotationComposer,
      $$AppearancePreferencesTableCreateCompanionBuilder,
      $$AppearancePreferencesTableUpdateCompanionBuilder,
      (
        AppearancePreference,
        BaseReferences<
          _$LocalDatabase,
          $AppearancePreferencesTable,
          AppearancePreference
        >,
      ),
      AppearancePreference,
      PrefetchHooks Function()
    >;
typedef $$SpendingEntriesTableCreateCompanionBuilder =
    SpendingEntriesCompanion Function({
      Value<int> id,
      required String day,
      required String description,
      required int points,
    });
typedef $$SpendingEntriesTableUpdateCompanionBuilder =
    SpendingEntriesCompanion Function({
      Value<int> id,
      Value<String> day,
      Value<String> description,
      Value<int> points,
    });

class $$SpendingEntriesTableFilterComposer
    extends Composer<_$LocalDatabase, $SpendingEntriesTable> {
  $$SpendingEntriesTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SpendingEntriesTableOrderingComposer
    extends Composer<_$LocalDatabase, $SpendingEntriesTable> {
  $$SpendingEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpendingEntriesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $SpendingEntriesTable> {
  $$SpendingEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);
}

class $$SpendingEntriesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SpendingEntriesTable,
          SpendingEntry,
          $$SpendingEntriesTableFilterComposer,
          $$SpendingEntriesTableOrderingComposer,
          $$SpendingEntriesTableAnnotationComposer,
          $$SpendingEntriesTableCreateCompanionBuilder,
          $$SpendingEntriesTableUpdateCompanionBuilder,
          (
            SpendingEntry,
            BaseReferences<
              _$LocalDatabase,
              $SpendingEntriesTable,
              SpendingEntry
            >,
          ),
          SpendingEntry,
          PrefetchHooks Function()
        > {
  $$SpendingEntriesTableTableManager(
    _$LocalDatabase db,
    $SpendingEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpendingEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpendingEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpendingEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> points = const Value.absent(),
              }) => SpendingEntriesCompanion(
                id: id,
                day: day,
                description: description,
                points: points,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String day,
                required String description,
                required int points,
              }) => SpendingEntriesCompanion.insert(
                id: id,
                day: day,
                description: description,
                points: points,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpendingEntriesTable, SpendingEntry>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $SpendingEntriesTable,
                    SpendingEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SpendingEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SpendingEntriesTable,
      SpendingEntry,
      $$SpendingEntriesTableFilterComposer,
      $$SpendingEntriesTableOrderingComposer,
      $$SpendingEntriesTableAnnotationComposer,
      $$SpendingEntriesTableCreateCompanionBuilder,
      $$SpendingEntriesTableUpdateCompanionBuilder,
      (
        SpendingEntry,
        BaseReferences<_$LocalDatabase, $SpendingEntriesTable, SpendingEntry>,
      ),
      SpendingEntry,
      PrefetchHooks Function()
    >;
typedef $$ActionPhasePlansTableCreateCompanionBuilder =
    ActionPhasePlansCompanion Function({
      required String actionKey,
      required int currentStep,
      required String extraStepsJson,
      Value<bool?> inProgress,
      Value<int> rowid,
    });
typedef $$ActionPhasePlansTableUpdateCompanionBuilder =
    ActionPhasePlansCompanion Function({
      Value<String> actionKey,
      Value<int> currentStep,
      Value<String> extraStepsJson,
      Value<bool?> inProgress,
      Value<int> rowid,
    });

class $$ActionPhasePlansTableFilterComposer
    extends Composer<_$LocalDatabase, $ActionPhasePlansTable> {
  $$ActionPhasePlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get actionKey => $composableBuilder(
    column: $table.actionKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extraStepsJson => $composableBuilder(
    column: $table.extraStepsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get inProgress => $composableBuilder(
    column: $table.inProgress,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActionPhasePlansTableOrderingComposer
    extends Composer<_$LocalDatabase, $ActionPhasePlansTable> {
  $$ActionPhasePlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get actionKey => $composableBuilder(
    column: $table.actionKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extraStepsJson => $composableBuilder(
    column: $table.extraStepsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inProgress => $composableBuilder(
    column: $table.inProgress,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActionPhasePlansTableAnnotationComposer
    extends Composer<_$LocalDatabase, $ActionPhasePlansTable> {
  $$ActionPhasePlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get actionKey =>
      $composableBuilder(column: $table.actionKey, builder: (column) => column);

  GeneratedColumn<int> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extraStepsJson => $composableBuilder(
    column: $table.extraStepsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get inProgress => $composableBuilder(
    column: $table.inProgress,
    builder: (column) => column,
  );
}

class $$ActionPhasePlansTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ActionPhasePlansTable,
          ActionPhasePlan,
          $$ActionPhasePlansTableFilterComposer,
          $$ActionPhasePlansTableOrderingComposer,
          $$ActionPhasePlansTableAnnotationComposer,
          $$ActionPhasePlansTableCreateCompanionBuilder,
          $$ActionPhasePlansTableUpdateCompanionBuilder,
          (
            ActionPhasePlan,
            BaseReferences<
              _$LocalDatabase,
              $ActionPhasePlansTable,
              ActionPhasePlan
            >,
          ),
          ActionPhasePlan,
          PrefetchHooks Function()
        > {
  $$ActionPhasePlansTableTableManager(
    _$LocalDatabase db,
    $ActionPhasePlansTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActionPhasePlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActionPhasePlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActionPhasePlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> actionKey = const Value.absent(),
                Value<int> currentStep = const Value.absent(),
                Value<String> extraStepsJson = const Value.absent(),
                Value<bool?> inProgress = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActionPhasePlansCompanion(
                actionKey: actionKey,
                currentStep: currentStep,
                extraStepsJson: extraStepsJson,
                inProgress: inProgress,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String actionKey,
                required int currentStep,
                required String extraStepsJson,
                Value<bool?> inProgress = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActionPhasePlansCompanion.insert(
                actionKey: actionKey,
                currentStep: currentStep,
                extraStepsJson: extraStepsJson,
                inProgress: inProgress,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActionPhasePlansTable, ActionPhasePlan>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $ActionPhasePlansTable,
                    ActionPhasePlan
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActionPhasePlansTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ActionPhasePlansTable,
      ActionPhasePlan,
      $$ActionPhasePlansTableFilterComposer,
      $$ActionPhasePlansTableOrderingComposer,
      $$ActionPhasePlansTableAnnotationComposer,
      $$ActionPhasePlansTableCreateCompanionBuilder,
      $$ActionPhasePlansTableUpdateCompanionBuilder,
      (
        ActionPhasePlan,
        BaseReferences<
          _$LocalDatabase,
          $ActionPhasePlansTable,
          ActionPhasePlan
        >,
      ),
      ActionPhasePlan,
      PrefetchHooks Function()
    >;
typedef $$ActionFollowUpsTableCreateCompanionBuilder =
    ActionFollowUpsCompanion Function({
      Value<int> id,
      required String day,
      required String description,
      required int expiresAtMillis,
      Value<int?> points,
      Value<int?> ratingPercent,
      Value<int?> reviewedCapacity,
    });
typedef $$ActionFollowUpsTableUpdateCompanionBuilder =
    ActionFollowUpsCompanion Function({
      Value<int> id,
      Value<String> day,
      Value<String> description,
      Value<int> expiresAtMillis,
      Value<int?> points,
      Value<int?> ratingPercent,
      Value<int?> reviewedCapacity,
    });

class $$ActionFollowUpsTableFilterComposer
    extends Composer<_$LocalDatabase, $ActionFollowUpsTable> {
  $$ActionFollowUpsTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAtMillis => $composableBuilder(
    column: $table.expiresAtMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ratingPercent => $composableBuilder(
    column: $table.ratingPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewedCapacity => $composableBuilder(
    column: $table.reviewedCapacity,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActionFollowUpsTableOrderingComposer
    extends Composer<_$LocalDatabase, $ActionFollowUpsTable> {
  $$ActionFollowUpsTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAtMillis => $composableBuilder(
    column: $table.expiresAtMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ratingPercent => $composableBuilder(
    column: $table.ratingPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewedCapacity => $composableBuilder(
    column: $table.reviewedCapacity,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActionFollowUpsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $ActionFollowUpsTable> {
  $$ActionFollowUpsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expiresAtMillis => $composableBuilder(
    column: $table.expiresAtMillis,
    builder: (column) => column,
  );

  GeneratedColumn<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<int> get ratingPercent => $composableBuilder(
    column: $table.ratingPercent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reviewedCapacity => $composableBuilder(
    column: $table.reviewedCapacity,
    builder: (column) => column,
  );
}

class $$ActionFollowUpsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ActionFollowUpsTable,
          ActionFollowUp,
          $$ActionFollowUpsTableFilterComposer,
          $$ActionFollowUpsTableOrderingComposer,
          $$ActionFollowUpsTableAnnotationComposer,
          $$ActionFollowUpsTableCreateCompanionBuilder,
          $$ActionFollowUpsTableUpdateCompanionBuilder,
          (
            ActionFollowUp,
            BaseReferences<
              _$LocalDatabase,
              $ActionFollowUpsTable,
              ActionFollowUp
            >,
          ),
          ActionFollowUp,
          PrefetchHooks Function()
        > {
  $$ActionFollowUpsTableTableManager(
    _$LocalDatabase db,
    $ActionFollowUpsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActionFollowUpsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActionFollowUpsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActionFollowUpsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> expiresAtMillis = const Value.absent(),
                Value<int?> points = const Value.absent(),
                Value<int?> ratingPercent = const Value.absent(),
                Value<int?> reviewedCapacity = const Value.absent(),
              }) => ActionFollowUpsCompanion(
                id: id,
                day: day,
                description: description,
                expiresAtMillis: expiresAtMillis,
                points: points,
                ratingPercent: ratingPercent,
                reviewedCapacity: reviewedCapacity,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String day,
                required String description,
                required int expiresAtMillis,
                Value<int?> points = const Value.absent(),
                Value<int?> ratingPercent = const Value.absent(),
                Value<int?> reviewedCapacity = const Value.absent(),
              }) => ActionFollowUpsCompanion.insert(
                id: id,
                day: day,
                description: description,
                expiresAtMillis: expiresAtMillis,
                points: points,
                ratingPercent: ratingPercent,
                reviewedCapacity: reviewedCapacity,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActionFollowUpsTable, ActionFollowUp>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $ActionFollowUpsTable,
                    ActionFollowUp
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActionFollowUpsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ActionFollowUpsTable,
      ActionFollowUp,
      $$ActionFollowUpsTableFilterComposer,
      $$ActionFollowUpsTableOrderingComposer,
      $$ActionFollowUpsTableAnnotationComposer,
      $$ActionFollowUpsTableCreateCompanionBuilder,
      $$ActionFollowUpsTableUpdateCompanionBuilder,
      (
        ActionFollowUp,
        BaseReferences<_$LocalDatabase, $ActionFollowUpsTable, ActionFollowUp>,
      ),
      ActionFollowUp,
      PrefetchHooks Function()
    >;
typedef $$ActionRunsTableCreateCompanionBuilder = ActionRunsCompanion Function({
  Value<int> id,
  required String actionKey,
  required String description,
  Value<bool> completed,
  Value<int?> shortcutDelta,
  Value<int?> startedAtMillis,
  Value<int?> completedAtMillis,
  Value<int?> startingCapacity,
});
typedef $$ActionRunsTableUpdateCompanionBuilder = ActionRunsCompanion Function({
  Value<int> id,
  Value<String> actionKey,
  Value<String> description,
  Value<bool> completed,
  Value<int?> shortcutDelta,
  Value<int?> startedAtMillis,
  Value<int?> completedAtMillis,
  Value<int?> startingCapacity,
});

final class $$ActionRunsTableReferences
    extends BaseReferences<_$LocalDatabase, $ActionRunsTable, ActionRun> {
  $$ActionRunsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ActionStepVisitsTable, List<ActionStepVisit>>
  _actionStepVisitsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.actionStepVisits,
        aliasName: 'action_runs__id__action_step_visits__run_id',
      );

  $$ActionStepVisitsTableProcessedTableManager get actionStepVisitsRefs {
    final manager = $$ActionStepVisitsTableTableManager(
      $_db,
      $_db.actionStepVisits,
    ).filter((f) => f.runId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _actionStepVisitsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ActionRunsTableFilterComposer
    extends Composer<_$LocalDatabase, $ActionRunsTable> {
  $$ActionRunsTableFilterComposer({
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

  ColumnFilters<String> get actionKey => $composableBuilder(
    column: $table.actionKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shortcutDelta => $composableBuilder(
    column: $table.shortcutDelta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtMillis => $composableBuilder(
    column: $table.startedAtMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtMillis => $composableBuilder(
    column: $table.completedAtMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startingCapacity => $composableBuilder(
    column: $table.startingCapacity,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> actionStepVisitsRefs(
    Expression<bool> Function($$ActionStepVisitsTableFilterComposer f) f,
  ) {
    final $$ActionStepVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.actionStepVisits,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionStepVisitsTableFilterComposer(
            $db: $db,
            $table: $db.actionStepVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ActionRunsTableOrderingComposer
    extends Composer<_$LocalDatabase, $ActionRunsTable> {
  $$ActionRunsTableOrderingComposer({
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

  ColumnOrderings<String> get actionKey => $composableBuilder(
    column: $table.actionKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shortcutDelta => $composableBuilder(
    column: $table.shortcutDelta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtMillis => $composableBuilder(
    column: $table.startedAtMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtMillis => $composableBuilder(
    column: $table.completedAtMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startingCapacity => $composableBuilder(
    column: $table.startingCapacity,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActionRunsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $ActionRunsTable> {
  $$ActionRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get actionKey =>
      $composableBuilder(column: $table.actionKey, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<int> get shortcutDelta => $composableBuilder(
    column: $table.shortcutDelta,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedAtMillis => $composableBuilder(
    column: $table.startedAtMillis,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAtMillis => $composableBuilder(
    column: $table.completedAtMillis,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startingCapacity => $composableBuilder(
    column: $table.startingCapacity,
    builder: (column) => column,
  );

  Expression<T> actionStepVisitsRefs<T extends Object>(
    Expression<T> Function($$ActionStepVisitsTableAnnotationComposer a) f,
  ) {
    final $$ActionStepVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.actionStepVisits,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionStepVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.actionStepVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ActionRunsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ActionRunsTable,
          ActionRun,
          $$ActionRunsTableFilterComposer,
          $$ActionRunsTableOrderingComposer,
          $$ActionRunsTableAnnotationComposer,
          $$ActionRunsTableCreateCompanionBuilder,
          $$ActionRunsTableUpdateCompanionBuilder,
          (ActionRun, $$ActionRunsTableReferences),
          ActionRun,
          PrefetchHooks Function({bool actionStepVisitsRefs})
        > {
  $$ActionRunsTableTableManager(_$LocalDatabase db, $ActionRunsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActionRunsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActionRunsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActionRunsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> actionKey = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<int?> shortcutDelta = const Value.absent(),
                Value<int?> startedAtMillis = const Value.absent(),
                Value<int?> completedAtMillis = const Value.absent(),
                Value<int?> startingCapacity = const Value.absent(),
              }) => ActionRunsCompanion(
                id: id,
                actionKey: actionKey,
                description: description,
                completed: completed,
                shortcutDelta: shortcutDelta,
                startedAtMillis: startedAtMillis,
                completedAtMillis: completedAtMillis,
                startingCapacity: startingCapacity,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String actionKey,
                required String description,
                Value<bool> completed = const Value.absent(),
                Value<int?> shortcutDelta = const Value.absent(),
                Value<int?> startedAtMillis = const Value.absent(),
                Value<int?> completedAtMillis = const Value.absent(),
                Value<int?> startingCapacity = const Value.absent(),
              }) => ActionRunsCompanion.insert(
                id: id,
                actionKey: actionKey,
                description: description,
                completed: completed,
                shortcutDelta: shortcutDelta,
                startedAtMillis: startedAtMillis,
                completedAtMillis: completedAtMillis,
                startingCapacity: startingCapacity,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActionRunsTable, ActionRun>(table),
                  $$ActionRunsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({actionStepVisitsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (actionStepVisitsRefs) db.actionStepVisits,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (actionStepVisitsRefs)
                    await $_getPrefetchedDataByColumns<
                      ActionRun,
                      $ActionRunsTable,
                      ActionStepVisit,
                      $ActionStepVisitsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ActionRunsTableReferences
                          ._actionStepVisitsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ActionRunsTableReferences(
                            db,
                            table,
                            p0,
                          ).actionStepVisitsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'run_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ActionRunsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ActionRunsTable,
      ActionRun,
      $$ActionRunsTableFilterComposer,
      $$ActionRunsTableOrderingComposer,
      $$ActionRunsTableAnnotationComposer,
      $$ActionRunsTableCreateCompanionBuilder,
      $$ActionRunsTableUpdateCompanionBuilder,
      (ActionRun, $$ActionRunsTableReferences),
      ActionRun,
      PrefetchHooks Function({bool actionStepVisitsRefs})
    >;
typedef $$ActionStepVisitsTableCreateCompanionBuilder =
    ActionStepVisitsCompanion Function({
      Value<int> id,
      required int runId,
      required int step,
      Value<bool> completed,
      Value<int?> delta,
    });
typedef $$ActionStepVisitsTableUpdateCompanionBuilder =
    ActionStepVisitsCompanion Function({
      Value<int> id,
      Value<int> runId,
      Value<int> step,
      Value<bool> completed,
      Value<int?> delta,
    });

final class $$ActionStepVisitsTableReferences
    extends
        BaseReferences<
          _$LocalDatabase,
          $ActionStepVisitsTable,
          ActionStepVisit
        > {
  $$ActionStepVisitsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ActionRunsTable _runIdTable(_$LocalDatabase db) =>
      db.actionRuns.createAlias('action_step_visits__run_id__action_runs__id');

  $$ActionRunsTableProcessedTableManager get runId {
    final $_column = $_itemColumn<int>('run_id')!;

    final manager = $$ActionRunsTableTableManager(
      $_db,
      $_db.actionRuns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_runIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ActionStepVisitsTableFilterComposer
    extends Composer<_$LocalDatabase, $ActionStepVisitsTable> {
  $$ActionStepVisitsTableFilterComposer({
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

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnFilters(column),
  );

  $$ActionRunsTableFilterComposer get runId {
    final $$ActionRunsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.actionRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionRunsTableFilterComposer(
            $db: $db,
            $table: $db.actionRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActionStepVisitsTableOrderingComposer
    extends Composer<_$LocalDatabase, $ActionStepVisitsTable> {
  $$ActionStepVisitsTableOrderingComposer({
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

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActionRunsTableOrderingComposer get runId {
    final $$ActionRunsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.actionRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionRunsTableOrderingComposer(
            $db: $db,
            $table: $db.actionRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActionStepVisitsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $ActionStepVisitsTable> {
  $$ActionStepVisitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<int> get delta =>
      $composableBuilder(column: $table.delta, builder: (column) => column);

  $$ActionRunsTableAnnotationComposer get runId {
    final $$ActionRunsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.actionRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionRunsTableAnnotationComposer(
            $db: $db,
            $table: $db.actionRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActionStepVisitsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ActionStepVisitsTable,
          ActionStepVisit,
          $$ActionStepVisitsTableFilterComposer,
          $$ActionStepVisitsTableOrderingComposer,
          $$ActionStepVisitsTableAnnotationComposer,
          $$ActionStepVisitsTableCreateCompanionBuilder,
          $$ActionStepVisitsTableUpdateCompanionBuilder,
          (ActionStepVisit, $$ActionStepVisitsTableReferences),
          ActionStepVisit,
          PrefetchHooks Function({bool runId})
        > {
  $$ActionStepVisitsTableTableManager(
    _$LocalDatabase db,
    $ActionStepVisitsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActionStepVisitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActionStepVisitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActionStepVisitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> runId = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<int?> delta = const Value.absent(),
              }) => ActionStepVisitsCompanion(
                id: id,
                runId: runId,
                step: step,
                completed: completed,
                delta: delta,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int runId,
                required int step,
                Value<bool> completed = const Value.absent(),
                Value<int?> delta = const Value.absent(),
              }) => ActionStepVisitsCompanion.insert(
                id: id,
                runId: runId,
                step: step,
                completed: completed,
                delta: delta,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActionStepVisitsTable, ActionStepVisit>(table),
                  $$ActionStepVisitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({runId = false}) {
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
                    if (runId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.runId,
                        referencedTable: $$ActionStepVisitsTableReferences
                            ._runIdTable(db),
                        referencedColumn: $$ActionStepVisitsTableReferences
                            ._runIdTable(db)
                            .id,
                      ) as T;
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

typedef $$ActionStepVisitsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ActionStepVisitsTable,
      ActionStepVisit,
      $$ActionStepVisitsTableFilterComposer,
      $$ActionStepVisitsTableOrderingComposer,
      $$ActionStepVisitsTableAnnotationComposer,
      $$ActionStepVisitsTableCreateCompanionBuilder,
      $$ActionStepVisitsTableUpdateCompanionBuilder,
      (ActionStepVisit, $$ActionStepVisitsTableReferences),
      ActionStepVisit,
      PrefetchHooks Function({bool runId})
    >;
typedef $$ActionPreparationsTableCreateCompanionBuilder =
    ActionPreparationsCompanion Function({
      required String actionKey,
      required String preparationKey,
      Value<int> rowid,
    });
typedef $$ActionPreparationsTableUpdateCompanionBuilder =
    ActionPreparationsCompanion Function({
      Value<String> actionKey,
      Value<String> preparationKey,
      Value<int> rowid,
    });

class $$ActionPreparationsTableFilterComposer
    extends Composer<_$LocalDatabase, $ActionPreparationsTable> {
  $$ActionPreparationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get actionKey => $composableBuilder(
    column: $table.actionKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preparationKey => $composableBuilder(
    column: $table.preparationKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActionPreparationsTableOrderingComposer
    extends Composer<_$LocalDatabase, $ActionPreparationsTable> {
  $$ActionPreparationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get actionKey => $composableBuilder(
    column: $table.actionKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preparationKey => $composableBuilder(
    column: $table.preparationKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActionPreparationsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $ActionPreparationsTable> {
  $$ActionPreparationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get actionKey =>
      $composableBuilder(column: $table.actionKey, builder: (column) => column);

  GeneratedColumn<String> get preparationKey => $composableBuilder(
    column: $table.preparationKey,
    builder: (column) => column,
  );
}

class $$ActionPreparationsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ActionPreparationsTable,
          ActionPreparation,
          $$ActionPreparationsTableFilterComposer,
          $$ActionPreparationsTableOrderingComposer,
          $$ActionPreparationsTableAnnotationComposer,
          $$ActionPreparationsTableCreateCompanionBuilder,
          $$ActionPreparationsTableUpdateCompanionBuilder,
          (
            ActionPreparation,
            BaseReferences<
              _$LocalDatabase,
              $ActionPreparationsTable,
              ActionPreparation
            >,
          ),
          ActionPreparation,
          PrefetchHooks Function()
        > {
  $$ActionPreparationsTableTableManager(
    _$LocalDatabase db,
    $ActionPreparationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActionPreparationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActionPreparationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActionPreparationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> actionKey = const Value.absent(),
                Value<String> preparationKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActionPreparationsCompanion(
                actionKey: actionKey,
                preparationKey: preparationKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String actionKey,
                required String preparationKey,
                Value<int> rowid = const Value.absent(),
              }) => ActionPreparationsCompanion.insert(
                actionKey: actionKey,
                preparationKey: preparationKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActionPreparationsTable, ActionPreparation>(
                    table,
                  ),
                  BaseReferences<
                    _$LocalDatabase,
                    $ActionPreparationsTable,
                    ActionPreparation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActionPreparationsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ActionPreparationsTable,
      ActionPreparation,
      $$ActionPreparationsTableFilterComposer,
      $$ActionPreparationsTableOrderingComposer,
      $$ActionPreparationsTableAnnotationComposer,
      $$ActionPreparationsTableCreateCompanionBuilder,
      $$ActionPreparationsTableUpdateCompanionBuilder,
      (
        ActionPreparation,
        BaseReferences<
          _$LocalDatabase,
          $ActionPreparationsTable,
          ActionPreparation
        >,
      ),
      ActionPreparation,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$ActivitiesTableTableManager get activities =>
      $$ActivitiesTableTableManager(_db, _db.activities);
  $$ReflectionsTableTableManager get reflections =>
      $$ReflectionsTableTableManager(_db, _db.reflections);
  $$DailyChoicesTableTableManager get dailyChoices =>
      $$DailyChoicesTableTableManager(_db, _db.dailyChoices);
  $$AppearancePreferencesTableTableManager get appearancePreferences =>
      $$AppearancePreferencesTableTableManager(_db, _db.appearancePreferences);
  $$SpendingEntriesTableTableManager get spendingEntries =>
      $$SpendingEntriesTableTableManager(_db, _db.spendingEntries);
  $$ActionPhasePlansTableTableManager get actionPhasePlans =>
      $$ActionPhasePlansTableTableManager(_db, _db.actionPhasePlans);
  $$ActionFollowUpsTableTableManager get actionFollowUps =>
      $$ActionFollowUpsTableTableManager(_db, _db.actionFollowUps);
  $$ActionRunsTableTableManager get actionRuns =>
      $$ActionRunsTableTableManager(_db, _db.actionRuns);
  $$ActionStepVisitsTableTableManager get actionStepVisits =>
      $$ActionStepVisitsTableTableManager(_db, _db.actionStepVisits);
  $$ActionPreparationsTableTableManager get actionPreparations =>
      $$ActionPreparationsTableTableManager(_db, _db.actionPreparations);
}
