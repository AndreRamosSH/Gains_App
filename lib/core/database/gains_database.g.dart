// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gains_database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
    'avatar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<int> heightCm = GeneratedColumn<int>(
    'height_cm',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetWeightKgMeta = const VerificationMeta(
    'targetWeightKg',
  );
  @override
  late final GeneratedColumn<double> targetWeightKg = GeneratedColumn<double>(
    'target_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trainingDaysMeta = const VerificationMeta(
    'trainingDays',
  );
  @override
  late final GeneratedColumn<int> trainingDays = GeneratedColumn<int>(
    'training_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _membershipExpiryMeta = const VerificationMeta(
    'membershipExpiry',
  );
  @override
  late final GeneratedColumn<String> membershipExpiry = GeneratedColumn<String>(
    'membership_expiry',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    avatar,
    age,
    heightCm,
    weightKg,
    targetWeightKg,
    trainingDays,
    membershipExpiry,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    } else if (isInserting) {
      context.missing(_avatarMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    } else if (isInserting) {
      context.missing(_ageMeta);
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    } else if (isInserting) {
      context.missing(_heightCmMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('target_weight_kg')) {
      context.handle(
        _targetWeightKgMeta,
        targetWeightKg.isAcceptableOrUnknown(
          data['target_weight_kg']!,
          _targetWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetWeightKgMeta);
    }
    if (data.containsKey('training_days')) {
      context.handle(
        _trainingDaysMeta,
        trainingDays.isAcceptableOrUnknown(
          data['training_days']!,
          _trainingDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trainingDaysMeta);
    }
    if (data.containsKey('membership_expiry')) {
      context.handle(
        _membershipExpiryMeta,
        membershipExpiry.isAcceptableOrUnknown(
          data['membership_expiry']!,
          _membershipExpiryMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar'],
      )!,
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      )!,
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height_cm'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      targetWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_weight_kg'],
      )!,
      trainingDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}training_days'],
      )!,
      membershipExpiry: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_expiry'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfileRow extends DataClass implements Insertable<UserProfileRow> {
  final int id;
  final String name;
  final String avatar;
  final int age;
  final int heightCm;
  final double weightKg;
  final double targetWeightKg;
  final int trainingDays;
  final String membershipExpiry;
  final DateTime updatedAt;
  const UserProfileRow({
    required this.id,
    required this.name,
    required this.avatar,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.targetWeightKg,
    required this.trainingDays,
    required this.membershipExpiry,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['avatar'] = Variable<String>(avatar);
    map['age'] = Variable<int>(age);
    map['height_cm'] = Variable<int>(heightCm);
    map['weight_kg'] = Variable<double>(weightKg);
    map['target_weight_kg'] = Variable<double>(targetWeightKg);
    map['training_days'] = Variable<int>(trainingDays);
    map['membership_expiry'] = Variable<String>(membershipExpiry);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      name: Value(name),
      avatar: Value(avatar),
      age: Value(age),
      heightCm: Value(heightCm),
      weightKg: Value(weightKg),
      targetWeightKg: Value(targetWeightKg),
      trainingDays: Value(trainingDays),
      membershipExpiry: Value(membershipExpiry),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      avatar: serializer.fromJson<String>(json['avatar']),
      age: serializer.fromJson<int>(json['age']),
      heightCm: serializer.fromJson<int>(json['heightCm']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      targetWeightKg: serializer.fromJson<double>(json['targetWeightKg']),
      trainingDays: serializer.fromJson<int>(json['trainingDays']),
      membershipExpiry: serializer.fromJson<String>(json['membershipExpiry']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'avatar': serializer.toJson<String>(avatar),
      'age': serializer.toJson<int>(age),
      'heightCm': serializer.toJson<int>(heightCm),
      'weightKg': serializer.toJson<double>(weightKg),
      'targetWeightKg': serializer.toJson<double>(targetWeightKg),
      'trainingDays': serializer.toJson<int>(trainingDays),
      'membershipExpiry': serializer.toJson<String>(membershipExpiry),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserProfileRow copyWith({
    int? id,
    String? name,
    String? avatar,
    int? age,
    int? heightCm,
    double? weightKg,
    double? targetWeightKg,
    int? trainingDays,
    String? membershipExpiry,
    DateTime? updatedAt,
  }) => UserProfileRow(
    id: id ?? this.id,
    name: name ?? this.name,
    avatar: avatar ?? this.avatar,
    age: age ?? this.age,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    targetWeightKg: targetWeightKg ?? this.targetWeightKg,
    trainingDays: trainingDays ?? this.trainingDays,
    membershipExpiry: membershipExpiry ?? this.membershipExpiry,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserProfileRow copyWithCompanion(UserProfilesCompanion data) {
    return UserProfileRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      age: data.age.present ? data.age.value : this.age,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      targetWeightKg: data.targetWeightKg.present
          ? data.targetWeightKg.value
          : this.targetWeightKg,
      trainingDays: data.trainingDays.present
          ? data.trainingDays.value
          : this.trainingDays,
      membershipExpiry: data.membershipExpiry.present
          ? data.membershipExpiry.value
          : this.membershipExpiry,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('age: $age, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('trainingDays: $trainingDays, ')
          ..write('membershipExpiry: $membershipExpiry, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    avatar,
    age,
    heightCm,
    weightKg,
    targetWeightKg,
    trainingDays,
    membershipExpiry,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.avatar == this.avatar &&
          other.age == this.age &&
          other.heightCm == this.heightCm &&
          other.weightKg == this.weightKg &&
          other.targetWeightKg == this.targetWeightKg &&
          other.trainingDays == this.trainingDays &&
          other.membershipExpiry == this.membershipExpiry &&
          other.updatedAt == this.updatedAt);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfileRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> avatar;
  final Value<int> age;
  final Value<int> heightCm;
  final Value<double> weightKg;
  final Value<double> targetWeightKg;
  final Value<int> trainingDays;
  final Value<String> membershipExpiry;
  final Value<DateTime> updatedAt;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.avatar = const Value.absent(),
    this.age = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.trainingDays = const Value.absent(),
    this.membershipExpiry = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String avatar,
    required int age,
    required int heightCm,
    required double weightKg,
    required double targetWeightKg,
    required int trainingDays,
    this.membershipExpiry = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name),
       avatar = Value(avatar),
       age = Value(age),
       heightCm = Value(heightCm),
       weightKg = Value(weightKg),
       targetWeightKg = Value(targetWeightKg),
       trainingDays = Value(trainingDays);
  static Insertable<UserProfileRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? avatar,
    Expression<int>? age,
    Expression<int>? heightCm,
    Expression<double>? weightKg,
    Expression<double>? targetWeightKg,
    Expression<int>? trainingDays,
    Expression<String>? membershipExpiry,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (avatar != null) 'avatar': avatar,
      if (age != null) 'age': age,
      if (heightCm != null) 'height_cm': heightCm,
      if (weightKg != null) 'weight_kg': weightKg,
      if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
      if (trainingDays != null) 'training_days': trainingDays,
      if (membershipExpiry != null) 'membership_expiry': membershipExpiry,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UserProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? avatar,
    Value<int>? age,
    Value<int>? heightCm,
    Value<double>? weightKg,
    Value<double>? targetWeightKg,
    Value<int>? trainingDays,
    Value<String>? membershipExpiry,
    Value<DateTime>? updatedAt,
  }) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      trainingDays: trainingDays ?? this.trainingDays,
      membershipExpiry: membershipExpiry ?? this.membershipExpiry,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<int>(heightCm.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (targetWeightKg.present) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg.value);
    }
    if (trainingDays.present) {
      map['training_days'] = Variable<int>(trainingDays.value);
    }
    if (membershipExpiry.present) {
      map['membership_expiry'] = Variable<String>(membershipExpiry.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('age: $age, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('trainingDays: $trainingDays, ')
          ..write('membershipExpiry: $membershipExpiry, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $UserSettingsTableTable extends UserSettingsTable
    with TableInfo<$UserSettingsTableTable, UserSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _weightUnitMeta = const VerificationMeta(
    'weightUnit',
  );
  @override
  late final GeneratedColumn<String> weightUnit = GeneratedColumn<String>(
    'weight_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  );
  static const VerificationMeta _restTimerSecondsMeta = const VerificationMeta(
    'restTimerSeconds',
  );
  @override
  late final GeneratedColumn<int> restTimerSeconds = GeneratedColumn<int>(
    'rest_timer_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(90),
  );
  static const VerificationMeta _autoStartRestMeta = const VerificationMeta(
    'autoStartRest',
  );
  @override
  late final GeneratedColumn<bool> autoStartRest = GeneratedColumn<bool>(
    'auto_start_rest',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_start_rest" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _hapticFeedbackMeta = const VerificationMeta(
    'hapticFeedback',
  );
  @override
  late final GeneratedColumn<bool> hapticFeedback = GeneratedColumn<bool>(
    'haptic_feedback',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("haptic_feedback" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('light'),
  );
  static const VerificationMeta _coachmarkSeenMeta = const VerificationMeta(
    'coachmarkSeen',
  );
  @override
  late final GeneratedColumn<bool> coachmarkSeen = GeneratedColumn<bool>(
    'coachmark_seen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("coachmark_seen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _homeCoachmarkSeenMeta = const VerificationMeta(
    'homeCoachmarkSeen',
  );
  @override
  late final GeneratedColumn<bool> homeCoachmarkSeen = GeneratedColumn<bool>(
    'home_coachmark_seen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("home_coachmark_seen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _progressCoachmarkSeenMeta =
      const VerificationMeta('progressCoachmarkSeen');
  @override
  late final GeneratedColumn<bool> progressCoachmarkSeen =
      GeneratedColumn<bool>(
        'progress_coachmark_seen',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("progress_coachmark_seen" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    weightUnit,
    restTimerSeconds,
    autoStartRest,
    hapticFeedback,
    themeMode,
    coachmarkSeen,
    homeCoachmarkSeen,
    progressCoachmarkSeen,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('weight_unit')) {
      context.handle(
        _weightUnitMeta,
        weightUnit.isAcceptableOrUnknown(data['weight_unit']!, _weightUnitMeta),
      );
    }
    if (data.containsKey('rest_timer_seconds')) {
      context.handle(
        _restTimerSecondsMeta,
        restTimerSeconds.isAcceptableOrUnknown(
          data['rest_timer_seconds']!,
          _restTimerSecondsMeta,
        ),
      );
    }
    if (data.containsKey('auto_start_rest')) {
      context.handle(
        _autoStartRestMeta,
        autoStartRest.isAcceptableOrUnknown(
          data['auto_start_rest']!,
          _autoStartRestMeta,
        ),
      );
    }
    if (data.containsKey('haptic_feedback')) {
      context.handle(
        _hapticFeedbackMeta,
        hapticFeedback.isAcceptableOrUnknown(
          data['haptic_feedback']!,
          _hapticFeedbackMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('coachmark_seen')) {
      context.handle(
        _coachmarkSeenMeta,
        coachmarkSeen.isAcceptableOrUnknown(
          data['coachmark_seen']!,
          _coachmarkSeenMeta,
        ),
      );
    }
    if (data.containsKey('home_coachmark_seen')) {
      context.handle(
        _homeCoachmarkSeenMeta,
        homeCoachmarkSeen.isAcceptableOrUnknown(
          data['home_coachmark_seen']!,
          _homeCoachmarkSeenMeta,
        ),
      );
    }
    if (data.containsKey('progress_coachmark_seen')) {
      context.handle(
        _progressCoachmarkSeenMeta,
        progressCoachmarkSeen.isAcceptableOrUnknown(
          data['progress_coachmark_seen']!,
          _progressCoachmarkSeenMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      weightUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weight_unit'],
      )!,
      restTimerSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_timer_seconds'],
      )!,
      autoStartRest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_start_rest'],
      )!,
      hapticFeedback: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}haptic_feedback'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      coachmarkSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}coachmark_seen'],
      )!,
      homeCoachmarkSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}home_coachmark_seen'],
      )!,
      progressCoachmarkSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}progress_coachmark_seen'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserSettingsTableTable createAlias(String alias) {
    return $UserSettingsTableTable(attachedDatabase, alias);
  }
}

class UserSettingsRow extends DataClass implements Insertable<UserSettingsRow> {
  final int id;

  /// Unidad de carga preferida: `'kg'` o `'lb'`.
  final String weightUnit;
  final int restTimerSeconds;
  final bool autoStartRest;
  final bool hapticFeedback;

  /// Tema visual: `'light'`, `'dark'` o `'system'`.
  final String themeMode;
  final bool coachmarkSeen;
  final bool homeCoachmarkSeen;
  final bool progressCoachmarkSeen;
  final DateTime updatedAt;
  const UserSettingsRow({
    required this.id,
    required this.weightUnit,
    required this.restTimerSeconds,
    required this.autoStartRest,
    required this.hapticFeedback,
    required this.themeMode,
    required this.coachmarkSeen,
    required this.homeCoachmarkSeen,
    required this.progressCoachmarkSeen,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['weight_unit'] = Variable<String>(weightUnit);
    map['rest_timer_seconds'] = Variable<int>(restTimerSeconds);
    map['auto_start_rest'] = Variable<bool>(autoStartRest);
    map['haptic_feedback'] = Variable<bool>(hapticFeedback);
    map['theme_mode'] = Variable<String>(themeMode);
    map['coachmark_seen'] = Variable<bool>(coachmarkSeen);
    map['home_coachmark_seen'] = Variable<bool>(homeCoachmarkSeen);
    map['progress_coachmark_seen'] = Variable<bool>(progressCoachmarkSeen);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsTableCompanion(
      id: Value(id),
      weightUnit: Value(weightUnit),
      restTimerSeconds: Value(restTimerSeconds),
      autoStartRest: Value(autoStartRest),
      hapticFeedback: Value(hapticFeedback),
      themeMode: Value(themeMode),
      coachmarkSeen: Value(coachmarkSeen),
      homeCoachmarkSeen: Value(homeCoachmarkSeen),
      progressCoachmarkSeen: Value(progressCoachmarkSeen),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      weightUnit: serializer.fromJson<String>(json['weightUnit']),
      restTimerSeconds: serializer.fromJson<int>(json['restTimerSeconds']),
      autoStartRest: serializer.fromJson<bool>(json['autoStartRest']),
      hapticFeedback: serializer.fromJson<bool>(json['hapticFeedback']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      coachmarkSeen: serializer.fromJson<bool>(json['coachmarkSeen']),
      homeCoachmarkSeen: serializer.fromJson<bool>(json['homeCoachmarkSeen']),
      progressCoachmarkSeen: serializer.fromJson<bool>(
        json['progressCoachmarkSeen'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'weightUnit': serializer.toJson<String>(weightUnit),
      'restTimerSeconds': serializer.toJson<int>(restTimerSeconds),
      'autoStartRest': serializer.toJson<bool>(autoStartRest),
      'hapticFeedback': serializer.toJson<bool>(hapticFeedback),
      'themeMode': serializer.toJson<String>(themeMode),
      'coachmarkSeen': serializer.toJson<bool>(coachmarkSeen),
      'homeCoachmarkSeen': serializer.toJson<bool>(homeCoachmarkSeen),
      'progressCoachmarkSeen': serializer.toJson<bool>(progressCoachmarkSeen),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserSettingsRow copyWith({
    int? id,
    String? weightUnit,
    int? restTimerSeconds,
    bool? autoStartRest,
    bool? hapticFeedback,
    String? themeMode,
    bool? coachmarkSeen,
    bool? homeCoachmarkSeen,
    bool? progressCoachmarkSeen,
    DateTime? updatedAt,
  }) => UserSettingsRow(
    id: id ?? this.id,
    weightUnit: weightUnit ?? this.weightUnit,
    restTimerSeconds: restTimerSeconds ?? this.restTimerSeconds,
    autoStartRest: autoStartRest ?? this.autoStartRest,
    hapticFeedback: hapticFeedback ?? this.hapticFeedback,
    themeMode: themeMode ?? this.themeMode,
    coachmarkSeen: coachmarkSeen ?? this.coachmarkSeen,
    homeCoachmarkSeen: homeCoachmarkSeen ?? this.homeCoachmarkSeen,
    progressCoachmarkSeen: progressCoachmarkSeen ?? this.progressCoachmarkSeen,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserSettingsRow copyWithCompanion(UserSettingsTableCompanion data) {
    return UserSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      weightUnit: data.weightUnit.present
          ? data.weightUnit.value
          : this.weightUnit,
      restTimerSeconds: data.restTimerSeconds.present
          ? data.restTimerSeconds.value
          : this.restTimerSeconds,
      autoStartRest: data.autoStartRest.present
          ? data.autoStartRest.value
          : this.autoStartRest,
      hapticFeedback: data.hapticFeedback.present
          ? data.hapticFeedback.value
          : this.hapticFeedback,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      coachmarkSeen: data.coachmarkSeen.present
          ? data.coachmarkSeen.value
          : this.coachmarkSeen,
      homeCoachmarkSeen: data.homeCoachmarkSeen.present
          ? data.homeCoachmarkSeen.value
          : this.homeCoachmarkSeen,
      progressCoachmarkSeen: data.progressCoachmarkSeen.present
          ? data.progressCoachmarkSeen.value
          : this.progressCoachmarkSeen,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsRow(')
          ..write('id: $id, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('restTimerSeconds: $restTimerSeconds, ')
          ..write('autoStartRest: $autoStartRest, ')
          ..write('hapticFeedback: $hapticFeedback, ')
          ..write('themeMode: $themeMode, ')
          ..write('coachmarkSeen: $coachmarkSeen, ')
          ..write('homeCoachmarkSeen: $homeCoachmarkSeen, ')
          ..write('progressCoachmarkSeen: $progressCoachmarkSeen, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    weightUnit,
    restTimerSeconds,
    autoStartRest,
    hapticFeedback,
    themeMode,
    coachmarkSeen,
    homeCoachmarkSeen,
    progressCoachmarkSeen,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSettingsRow &&
          other.id == this.id &&
          other.weightUnit == this.weightUnit &&
          other.restTimerSeconds == this.restTimerSeconds &&
          other.autoStartRest == this.autoStartRest &&
          other.hapticFeedback == this.hapticFeedback &&
          other.themeMode == this.themeMode &&
          other.coachmarkSeen == this.coachmarkSeen &&
          other.homeCoachmarkSeen == this.homeCoachmarkSeen &&
          other.progressCoachmarkSeen == this.progressCoachmarkSeen &&
          other.updatedAt == this.updatedAt);
}

class UserSettingsTableCompanion extends UpdateCompanion<UserSettingsRow> {
  final Value<int> id;
  final Value<String> weightUnit;
  final Value<int> restTimerSeconds;
  final Value<bool> autoStartRest;
  final Value<bool> hapticFeedback;
  final Value<String> themeMode;
  final Value<bool> coachmarkSeen;
  final Value<bool> homeCoachmarkSeen;
  final Value<bool> progressCoachmarkSeen;
  final Value<DateTime> updatedAt;
  const UserSettingsTableCompanion({
    this.id = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.restTimerSeconds = const Value.absent(),
    this.autoStartRest = const Value.absent(),
    this.hapticFeedback = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.coachmarkSeen = const Value.absent(),
    this.homeCoachmarkSeen = const Value.absent(),
    this.progressCoachmarkSeen = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UserSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.restTimerSeconds = const Value.absent(),
    this.autoStartRest = const Value.absent(),
    this.hapticFeedback = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.coachmarkSeen = const Value.absent(),
    this.homeCoachmarkSeen = const Value.absent(),
    this.progressCoachmarkSeen = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<UserSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? weightUnit,
    Expression<int>? restTimerSeconds,
    Expression<bool>? autoStartRest,
    Expression<bool>? hapticFeedback,
    Expression<String>? themeMode,
    Expression<bool>? coachmarkSeen,
    Expression<bool>? homeCoachmarkSeen,
    Expression<bool>? progressCoachmarkSeen,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (weightUnit != null) 'weight_unit': weightUnit,
      if (restTimerSeconds != null) 'rest_timer_seconds': restTimerSeconds,
      if (autoStartRest != null) 'auto_start_rest': autoStartRest,
      if (hapticFeedback != null) 'haptic_feedback': hapticFeedback,
      if (themeMode != null) 'theme_mode': themeMode,
      if (coachmarkSeen != null) 'coachmark_seen': coachmarkSeen,
      if (homeCoachmarkSeen != null) 'home_coachmark_seen': homeCoachmarkSeen,
      if (progressCoachmarkSeen != null)
        'progress_coachmark_seen': progressCoachmarkSeen,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UserSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? weightUnit,
    Value<int>? restTimerSeconds,
    Value<bool>? autoStartRest,
    Value<bool>? hapticFeedback,
    Value<String>? themeMode,
    Value<bool>? coachmarkSeen,
    Value<bool>? homeCoachmarkSeen,
    Value<bool>? progressCoachmarkSeen,
    Value<DateTime>? updatedAt,
  }) {
    return UserSettingsTableCompanion(
      id: id ?? this.id,
      weightUnit: weightUnit ?? this.weightUnit,
      restTimerSeconds: restTimerSeconds ?? this.restTimerSeconds,
      autoStartRest: autoStartRest ?? this.autoStartRest,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      themeMode: themeMode ?? this.themeMode,
      coachmarkSeen: coachmarkSeen ?? this.coachmarkSeen,
      homeCoachmarkSeen: homeCoachmarkSeen ?? this.homeCoachmarkSeen,
      progressCoachmarkSeen:
          progressCoachmarkSeen ?? this.progressCoachmarkSeen,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (weightUnit.present) {
      map['weight_unit'] = Variable<String>(weightUnit.value);
    }
    if (restTimerSeconds.present) {
      map['rest_timer_seconds'] = Variable<int>(restTimerSeconds.value);
    }
    if (autoStartRest.present) {
      map['auto_start_rest'] = Variable<bool>(autoStartRest.value);
    }
    if (hapticFeedback.present) {
      map['haptic_feedback'] = Variable<bool>(hapticFeedback.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (coachmarkSeen.present) {
      map['coachmark_seen'] = Variable<bool>(coachmarkSeen.value);
    }
    if (homeCoachmarkSeen.present) {
      map['home_coachmark_seen'] = Variable<bool>(homeCoachmarkSeen.value);
    }
    if (progressCoachmarkSeen.present) {
      map['progress_coachmark_seen'] = Variable<bool>(
        progressCoachmarkSeen.value,
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('restTimerSeconds: $restTimerSeconds, ')
          ..write('autoStartRest: $autoStartRest, ')
          ..write('hapticFeedback: $hapticFeedback, ')
          ..write('themeMode: $themeMode, ')
          ..write('coachmarkSeen: $coachmarkSeen, ')
          ..write('homeCoachmarkSeen: $homeCoachmarkSeen, ')
          ..write('progressCoachmarkSeen: $progressCoachmarkSeen, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $RoutinesTableTable extends RoutinesTable
    with TableInfo<$RoutinesTableTable, RoutineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutinesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _focusJsonMeta = const VerificationMeta(
    'focusJson',
  );
  @override
  late final GeneratedColumn<String> focusJson = GeneratedColumn<String>(
    'focus_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    focusJson,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('focus_json')) {
      context.handle(
        _focusJsonMeta,
        focusJson.isAcceptableOrUnknown(data['focus_json']!, _focusJsonMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      focusJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus_json'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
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
  $RoutinesTableTable createAlias(String alias) {
    return $RoutinesTableTable(attachedDatabase, alias);
  }
}

class RoutineRow extends DataClass implements Insertable<RoutineRow> {
  final String id;
  final String name;

  /// Lista de grupos musculares objetivo serializada como JSON (`["Pecho", ...]`).
  final String focusJson;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  const RoutineRow({
    required this.id,
    required this.name,
    required this.focusJson,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['focus_json'] = Variable<String>(focusJson);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RoutinesTableCompanion toCompanion(bool nullToAbsent) {
    return RoutinesTableCompanion(
      id: Value(id),
      name: Value(name),
      focusJson: Value(focusJson),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RoutineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      focusJson: serializer.fromJson<String>(json['focusJson']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'focusJson': serializer.toJson<String>(focusJson),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RoutineRow copyWith({
    String? id,
    String? name,
    String? focusJson,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => RoutineRow(
    id: id ?? this.id,
    name: name ?? this.name,
    focusJson: focusJson ?? this.focusJson,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RoutineRow copyWithCompanion(RoutinesTableCompanion data) {
    return RoutineRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      focusJson: data.focusJson.present ? data.focusJson.value : this.focusJson,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('focusJson: $focusJson, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, focusJson, sortOrder, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.focusJson == this.focusJson &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RoutinesTableCompanion extends UpdateCompanion<RoutineRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> focusJson;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RoutinesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.focusJson = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutinesTableCompanion.insert({
    required String id,
    required String name,
    this.focusJson = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<RoutineRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? focusJson,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (focusJson != null) 'focus_json': focusJson,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutinesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? focusJson,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return RoutinesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      focusJson: focusJson ?? this.focusJson,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (focusJson.present) {
      map['focus_json'] = Variable<String>(focusJson.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('focusJson: $focusJson, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineExercisesTableTable extends RoutineExercisesTable
    with TableInfo<$RoutineExercisesTableTable, RoutineExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineExercisesTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseNameMeta = const VerificationMeta(
    'exerciseName',
  );
  @override
  late final GeneratedColumn<String> exerciseName = GeneratedColumn<String>(
    'exercise_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _muscleMeta = const VerificationMeta('muscle');
  @override
  late final GeneratedColumn<String> muscle = GeneratedColumn<String>(
    'muscle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyPartMeta = const VerificationMeta(
    'bodyPart',
  );
  @override
  late final GeneratedColumn<String> bodyPart = GeneratedColumn<String>(
    'body_part',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loadTypeMeta = const VerificationMeta(
    'loadType',
  );
  @override
  late final GeneratedColumn<String> loadType = GeneratedColumn<String>(
    'load_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Barra'),
  );
  static const VerificationMeta _setsCountMeta = const VerificationMeta(
    'setsCount',
  );
  @override
  late final GeneratedColumn<int> setsCount = GeneratedColumn<int>(
    'sets_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(90),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    exerciseId,
    exerciseName,
    muscle,
    bodyPart,
    equipment,
    loadType,
    setsCount,
    reps,
    weightKg,
    restSeconds,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('exercise_name')) {
      context.handle(
        _exerciseNameMeta,
        exerciseName.isAcceptableOrUnknown(
          data['exercise_name']!,
          _exerciseNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseNameMeta);
    }
    if (data.containsKey('muscle')) {
      context.handle(
        _muscleMeta,
        muscle.isAcceptableOrUnknown(data['muscle']!, _muscleMeta),
      );
    } else if (isInserting) {
      context.missing(_muscleMeta);
    }
    if (data.containsKey('body_part')) {
      context.handle(
        _bodyPartMeta,
        bodyPart.isAcceptableOrUnknown(data['body_part']!, _bodyPartMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyPartMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    } else if (isInserting) {
      context.missing(_equipmentMeta);
    }
    if (data.containsKey('load_type')) {
      context.handle(
        _loadTypeMeta,
        loadType.isAcceptableOrUnknown(data['load_type']!, _loadTypeMeta),
      );
    }
    if (data.containsKey('sets_count')) {
      context.handle(
        _setsCountMeta,
        setsCount.isAcceptableOrUnknown(data['sets_count']!, _setsCountMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineExerciseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      exerciseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_name'],
      )!,
      muscle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}muscle'],
      )!,
      bodyPart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_part'],
      )!,
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      )!,
      loadType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}load_type'],
      )!,
      setsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sets_count'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $RoutineExercisesTableTable createAlias(String alias) {
    return $RoutineExercisesTableTable(attachedDatabase, alias);
  }
}

class RoutineExerciseRow extends DataClass
    implements Insertable<RoutineExerciseRow> {
  final int id;
  final String routineId;
  final String exerciseId;
  final String exerciseName;
  final String muscle;
  final String bodyPart;
  final String equipment;
  final String loadType;
  final int setsCount;
  final int reps;
  final double weightKg;
  final int restSeconds;
  final int sortOrder;
  const RoutineExerciseRow({
    required this.id,
    required this.routineId,
    required this.exerciseId,
    required this.exerciseName,
    required this.muscle,
    required this.bodyPart,
    required this.equipment,
    required this.loadType,
    required this.setsCount,
    required this.reps,
    required this.weightKg,
    required this.restSeconds,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['routine_id'] = Variable<String>(routineId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['exercise_name'] = Variable<String>(exerciseName);
    map['muscle'] = Variable<String>(muscle);
    map['body_part'] = Variable<String>(bodyPart);
    map['equipment'] = Variable<String>(equipment);
    map['load_type'] = Variable<String>(loadType);
    map['sets_count'] = Variable<int>(setsCount);
    map['reps'] = Variable<int>(reps);
    map['weight_kg'] = Variable<double>(weightKg);
    map['rest_seconds'] = Variable<int>(restSeconds);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  RoutineExercisesTableCompanion toCompanion(bool nullToAbsent) {
    return RoutineExercisesTableCompanion(
      id: Value(id),
      routineId: Value(routineId),
      exerciseId: Value(exerciseId),
      exerciseName: Value(exerciseName),
      muscle: Value(muscle),
      bodyPart: Value(bodyPart),
      equipment: Value(equipment),
      loadType: Value(loadType),
      setsCount: Value(setsCount),
      reps: Value(reps),
      weightKg: Value(weightKg),
      restSeconds: Value(restSeconds),
      sortOrder: Value(sortOrder),
    );
  }

  factory RoutineExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineExerciseRow(
      id: serializer.fromJson<int>(json['id']),
      routineId: serializer.fromJson<String>(json['routineId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      exerciseName: serializer.fromJson<String>(json['exerciseName']),
      muscle: serializer.fromJson<String>(json['muscle']),
      bodyPart: serializer.fromJson<String>(json['bodyPart']),
      equipment: serializer.fromJson<String>(json['equipment']),
      loadType: serializer.fromJson<String>(json['loadType']),
      setsCount: serializer.fromJson<int>(json['setsCount']),
      reps: serializer.fromJson<int>(json['reps']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      restSeconds: serializer.fromJson<int>(json['restSeconds']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineId': serializer.toJson<String>(routineId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'exerciseName': serializer.toJson<String>(exerciseName),
      'muscle': serializer.toJson<String>(muscle),
      'bodyPart': serializer.toJson<String>(bodyPart),
      'equipment': serializer.toJson<String>(equipment),
      'loadType': serializer.toJson<String>(loadType),
      'setsCount': serializer.toJson<int>(setsCount),
      'reps': serializer.toJson<int>(reps),
      'weightKg': serializer.toJson<double>(weightKg),
      'restSeconds': serializer.toJson<int>(restSeconds),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  RoutineExerciseRow copyWith({
    int? id,
    String? routineId,
    String? exerciseId,
    String? exerciseName,
    String? muscle,
    String? bodyPart,
    String? equipment,
    String? loadType,
    int? setsCount,
    int? reps,
    double? weightKg,
    int? restSeconds,
    int? sortOrder,
  }) => RoutineExerciseRow(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    exerciseId: exerciseId ?? this.exerciseId,
    exerciseName: exerciseName ?? this.exerciseName,
    muscle: muscle ?? this.muscle,
    bodyPart: bodyPart ?? this.bodyPart,
    equipment: equipment ?? this.equipment,
    loadType: loadType ?? this.loadType,
    setsCount: setsCount ?? this.setsCount,
    reps: reps ?? this.reps,
    weightKg: weightKg ?? this.weightKg,
    restSeconds: restSeconds ?? this.restSeconds,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  RoutineExerciseRow copyWithCompanion(RoutineExercisesTableCompanion data) {
    return RoutineExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      exerciseName: data.exerciseName.present
          ? data.exerciseName.value
          : this.exerciseName,
      muscle: data.muscle.present ? data.muscle.value : this.muscle,
      bodyPart: data.bodyPart.present ? data.bodyPart.value : this.bodyPart,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      loadType: data.loadType.present ? data.loadType.value : this.loadType,
      setsCount: data.setsCount.present ? data.setsCount.value : this.setsCount,
      reps: data.reps.present ? data.reps.value : this.reps,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineExerciseRow(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('exerciseName: $exerciseName, ')
          ..write('muscle: $muscle, ')
          ..write('bodyPart: $bodyPart, ')
          ..write('equipment: $equipment, ')
          ..write('loadType: $loadType, ')
          ..write('setsCount: $setsCount, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routineId,
    exerciseId,
    exerciseName,
    muscle,
    bodyPart,
    equipment,
    loadType,
    setsCount,
    reps,
    weightKg,
    restSeconds,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineExerciseRow &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.exerciseId == this.exerciseId &&
          other.exerciseName == this.exerciseName &&
          other.muscle == this.muscle &&
          other.bodyPart == this.bodyPart &&
          other.equipment == this.equipment &&
          other.loadType == this.loadType &&
          other.setsCount == this.setsCount &&
          other.reps == this.reps &&
          other.weightKg == this.weightKg &&
          other.restSeconds == this.restSeconds &&
          other.sortOrder == this.sortOrder);
}

class RoutineExercisesTableCompanion
    extends UpdateCompanion<RoutineExerciseRow> {
  final Value<int> id;
  final Value<String> routineId;
  final Value<String> exerciseId;
  final Value<String> exerciseName;
  final Value<String> muscle;
  final Value<String> bodyPart;
  final Value<String> equipment;
  final Value<String> loadType;
  final Value<int> setsCount;
  final Value<int> reps;
  final Value<double> weightKg;
  final Value<int> restSeconds;
  final Value<int> sortOrder;
  const RoutineExercisesTableCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.exerciseName = const Value.absent(),
    this.muscle = const Value.absent(),
    this.bodyPart = const Value.absent(),
    this.equipment = const Value.absent(),
    this.loadType = const Value.absent(),
    this.setsCount = const Value.absent(),
    this.reps = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  RoutineExercisesTableCompanion.insert({
    this.id = const Value.absent(),
    required String routineId,
    required String exerciseId,
    required String exerciseName,
    required String muscle,
    required String bodyPart,
    required String equipment,
    this.loadType = const Value.absent(),
    this.setsCount = const Value.absent(),
    this.reps = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : routineId = Value(routineId),
       exerciseId = Value(exerciseId),
       exerciseName = Value(exerciseName),
       muscle = Value(muscle),
       bodyPart = Value(bodyPart),
       equipment = Value(equipment);
  static Insertable<RoutineExerciseRow> custom({
    Expression<int>? id,
    Expression<String>? routineId,
    Expression<String>? exerciseId,
    Expression<String>? exerciseName,
    Expression<String>? muscle,
    Expression<String>? bodyPart,
    Expression<String>? equipment,
    Expression<String>? loadType,
    Expression<int>? setsCount,
    Expression<int>? reps,
    Expression<double>? weightKg,
    Expression<int>? restSeconds,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (exerciseName != null) 'exercise_name': exerciseName,
      if (muscle != null) 'muscle': muscle,
      if (bodyPart != null) 'body_part': bodyPart,
      if (equipment != null) 'equipment': equipment,
      if (loadType != null) 'load_type': loadType,
      if (setsCount != null) 'sets_count': setsCount,
      if (reps != null) 'reps': reps,
      if (weightKg != null) 'weight_kg': weightKg,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  RoutineExercisesTableCompanion copyWith({
    Value<int>? id,
    Value<String>? routineId,
    Value<String>? exerciseId,
    Value<String>? exerciseName,
    Value<String>? muscle,
    Value<String>? bodyPart,
    Value<String>? equipment,
    Value<String>? loadType,
    Value<int>? setsCount,
    Value<int>? reps,
    Value<double>? weightKg,
    Value<int>? restSeconds,
    Value<int>? sortOrder,
  }) {
    return RoutineExercisesTableCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      muscle: muscle ?? this.muscle,
      bodyPart: bodyPart ?? this.bodyPart,
      equipment: equipment ?? this.equipment,
      loadType: loadType ?? this.loadType,
      setsCount: setsCount ?? this.setsCount,
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      restSeconds: restSeconds ?? this.restSeconds,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (exerciseName.present) {
      map['exercise_name'] = Variable<String>(exerciseName.value);
    }
    if (muscle.present) {
      map['muscle'] = Variable<String>(muscle.value);
    }
    if (bodyPart.present) {
      map['body_part'] = Variable<String>(bodyPart.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (loadType.present) {
      map['load_type'] = Variable<String>(loadType.value);
    }
    if (setsCount.present) {
      map['sets_count'] = Variable<int>(setsCount.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineExercisesTableCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('exerciseName: $exerciseName, ')
          ..write('muscle: $muscle, ')
          ..write('bodyPart: $bodyPart, ')
          ..write('equipment: $equipment, ')
          ..write('loadType: $loadType, ')
          ..write('setsCount: $setsCount, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionsTableTable extends WorkoutSessionsTable
    with TableInfo<$WorkoutSessionsTableTable, WorkoutSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routineNameMeta = const VerificationMeta(
    'routineName',
  );
  @override
  late final GeneratedColumn<String> routineName = GeneratedColumn<String>(
    'routine_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedSetsMeta = const VerificationMeta(
    'completedSets',
  );
  @override
  late final GeneratedColumn<int> completedSets = GeneratedColumn<int>(
    'completed_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalSetsMeta = const VerificationMeta(
    'totalSets',
  );
  @override
  late final GeneratedColumn<int> totalSets = GeneratedColumn<int>(
    'total_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _volumeKgMeta = const VerificationMeta(
    'volumeKg',
  );
  @override
  late final GeneratedColumn<double> volumeKg = GeneratedColumn<double>(
    'volume_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personalRecordKgMeta = const VerificationMeta(
    'personalRecordKg',
  );
  @override
  late final GeneratedColumn<double> personalRecordKg = GeneratedColumn<double>(
    'personal_record_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personalRecordExerciseNameMeta =
      const VerificationMeta('personalRecordExerciseName');
  @override
  late final GeneratedColumn<String> personalRecordExerciseName =
      GeneratedColumn<String>(
        'personal_record_exercise_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    routineName,
    completedAt,
    durationSeconds,
    completedSets,
    totalSets,
    volumeKg,
    personalRecordKg,
    personalRecordExerciseName,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    }
    if (data.containsKey('routine_name')) {
      context.handle(
        _routineNameMeta,
        routineName.isAcceptableOrUnknown(
          data['routine_name']!,
          _routineNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_routineNameMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('completed_sets')) {
      context.handle(
        _completedSetsMeta,
        completedSets.isAcceptableOrUnknown(
          data['completed_sets']!,
          _completedSetsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedSetsMeta);
    }
    if (data.containsKey('total_sets')) {
      context.handle(
        _totalSetsMeta,
        totalSets.isAcceptableOrUnknown(data['total_sets']!, _totalSetsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalSetsMeta);
    }
    if (data.containsKey('volume_kg')) {
      context.handle(
        _volumeKgMeta,
        volumeKg.isAcceptableOrUnknown(data['volume_kg']!, _volumeKgMeta),
      );
    } else if (isInserting) {
      context.missing(_volumeKgMeta);
    }
    if (data.containsKey('personal_record_kg')) {
      context.handle(
        _personalRecordKgMeta,
        personalRecordKg.isAcceptableOrUnknown(
          data['personal_record_kg']!,
          _personalRecordKgMeta,
        ),
      );
    }
    if (data.containsKey('personal_record_exercise_name')) {
      context.handle(
        _personalRecordExerciseNameMeta,
        personalRecordExerciseName.isAcceptableOrUnknown(
          data['personal_record_exercise_name']!,
          _personalRecordExerciseNameMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      ),
      routineName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_name'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      completedSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_sets'],
      )!,
      totalSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_sets'],
      )!,
      volumeKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volume_kg'],
      )!,
      personalRecordKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}personal_record_kg'],
      ),
      personalRecordExerciseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}personal_record_exercise_name'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WorkoutSessionsTableTable createAlias(String alias) {
    return $WorkoutSessionsTableTable(attachedDatabase, alias);
  }
}

class WorkoutSessionRow extends DataClass
    implements Insertable<WorkoutSessionRow> {
  final String id;

  /// Referencia lógica opcional a la rutina origen (sin cascada para preservar historial).
  final String? routineId;
  final String routineName;
  final DateTime completedAt;
  final int durationSeconds;
  final int completedSets;
  final int totalSets;
  final double volumeKg;
  final double? personalRecordKg;
  final String? personalRecordExerciseName;
  final String? notes;
  const WorkoutSessionRow({
    required this.id,
    this.routineId,
    required this.routineName,
    required this.completedAt,
    required this.durationSeconds,
    required this.completedSets,
    required this.totalSets,
    required this.volumeKg,
    this.personalRecordKg,
    this.personalRecordExerciseName,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || routineId != null) {
      map['routine_id'] = Variable<String>(routineId);
    }
    map['routine_name'] = Variable<String>(routineName);
    map['completed_at'] = Variable<DateTime>(completedAt);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['completed_sets'] = Variable<int>(completedSets);
    map['total_sets'] = Variable<int>(totalSets);
    map['volume_kg'] = Variable<double>(volumeKg);
    if (!nullToAbsent || personalRecordKg != null) {
      map['personal_record_kg'] = Variable<double>(personalRecordKg);
    }
    if (!nullToAbsent || personalRecordExerciseName != null) {
      map['personal_record_exercise_name'] = Variable<String>(
        personalRecordExerciseName,
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WorkoutSessionsTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionsTableCompanion(
      id: Value(id),
      routineId: routineId == null && nullToAbsent
          ? const Value.absent()
          : Value(routineId),
      routineName: Value(routineName),
      completedAt: Value(completedAt),
      durationSeconds: Value(durationSeconds),
      completedSets: Value(completedSets),
      totalSets: Value(totalSets),
      volumeKg: Value(volumeKg),
      personalRecordKg: personalRecordKg == null && nullToAbsent
          ? const Value.absent()
          : Value(personalRecordKg),
      personalRecordExerciseName:
          personalRecordExerciseName == null && nullToAbsent
          ? const Value.absent()
          : Value(personalRecordExerciseName),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory WorkoutSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSessionRow(
      id: serializer.fromJson<String>(json['id']),
      routineId: serializer.fromJson<String?>(json['routineId']),
      routineName: serializer.fromJson<String>(json['routineName']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      completedSets: serializer.fromJson<int>(json['completedSets']),
      totalSets: serializer.fromJson<int>(json['totalSets']),
      volumeKg: serializer.fromJson<double>(json['volumeKg']),
      personalRecordKg: serializer.fromJson<double?>(json['personalRecordKg']),
      personalRecordExerciseName: serializer.fromJson<String?>(
        json['personalRecordExerciseName'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routineId': serializer.toJson<String?>(routineId),
      'routineName': serializer.toJson<String>(routineName),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'completedSets': serializer.toJson<int>(completedSets),
      'totalSets': serializer.toJson<int>(totalSets),
      'volumeKg': serializer.toJson<double>(volumeKg),
      'personalRecordKg': serializer.toJson<double?>(personalRecordKg),
      'personalRecordExerciseName': serializer.toJson<String?>(
        personalRecordExerciseName,
      ),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WorkoutSessionRow copyWith({
    String? id,
    Value<String?> routineId = const Value.absent(),
    String? routineName,
    DateTime? completedAt,
    int? durationSeconds,
    int? completedSets,
    int? totalSets,
    double? volumeKg,
    Value<double?> personalRecordKg = const Value.absent(),
    Value<String?> personalRecordExerciseName = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => WorkoutSessionRow(
    id: id ?? this.id,
    routineId: routineId.present ? routineId.value : this.routineId,
    routineName: routineName ?? this.routineName,
    completedAt: completedAt ?? this.completedAt,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    completedSets: completedSets ?? this.completedSets,
    totalSets: totalSets ?? this.totalSets,
    volumeKg: volumeKg ?? this.volumeKg,
    personalRecordKg: personalRecordKg.present
        ? personalRecordKg.value
        : this.personalRecordKg,
    personalRecordExerciseName: personalRecordExerciseName.present
        ? personalRecordExerciseName.value
        : this.personalRecordExerciseName,
    notes: notes.present ? notes.value : this.notes,
  );
  WorkoutSessionRow copyWithCompanion(WorkoutSessionsTableCompanion data) {
    return WorkoutSessionRow(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      routineName: data.routineName.present
          ? data.routineName.value
          : this.routineName,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      completedSets: data.completedSets.present
          ? data.completedSets.value
          : this.completedSets,
      totalSets: data.totalSets.present ? data.totalSets.value : this.totalSets,
      volumeKg: data.volumeKg.present ? data.volumeKg.value : this.volumeKg,
      personalRecordKg: data.personalRecordKg.present
          ? data.personalRecordKg.value
          : this.personalRecordKg,
      personalRecordExerciseName: data.personalRecordExerciseName.present
          ? data.personalRecordExerciseName.value
          : this.personalRecordExerciseName,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionRow(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('routineName: $routineName, ')
          ..write('completedAt: $completedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('completedSets: $completedSets, ')
          ..write('totalSets: $totalSets, ')
          ..write('volumeKg: $volumeKg, ')
          ..write('personalRecordKg: $personalRecordKg, ')
          ..write('personalRecordExerciseName: $personalRecordExerciseName, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routineId,
    routineName,
    completedAt,
    durationSeconds,
    completedSets,
    totalSets,
    volumeKg,
    personalRecordKg,
    personalRecordExerciseName,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSessionRow &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.routineName == this.routineName &&
          other.completedAt == this.completedAt &&
          other.durationSeconds == this.durationSeconds &&
          other.completedSets == this.completedSets &&
          other.totalSets == this.totalSets &&
          other.volumeKg == this.volumeKg &&
          other.personalRecordKg == this.personalRecordKg &&
          other.personalRecordExerciseName == this.personalRecordExerciseName &&
          other.notes == this.notes);
}

class WorkoutSessionsTableCompanion extends UpdateCompanion<WorkoutSessionRow> {
  final Value<String> id;
  final Value<String?> routineId;
  final Value<String> routineName;
  final Value<DateTime> completedAt;
  final Value<int> durationSeconds;
  final Value<int> completedSets;
  final Value<int> totalSets;
  final Value<double> volumeKg;
  final Value<double?> personalRecordKg;
  final Value<String?> personalRecordExerciseName;
  final Value<String?> notes;
  final Value<int> rowid;
  const WorkoutSessionsTableCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.routineName = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.completedSets = const Value.absent(),
    this.totalSets = const Value.absent(),
    this.volumeKg = const Value.absent(),
    this.personalRecordKg = const Value.absent(),
    this.personalRecordExerciseName = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSessionsTableCompanion.insert({
    required String id,
    this.routineId = const Value.absent(),
    required String routineName,
    required DateTime completedAt,
    required int durationSeconds,
    required int completedSets,
    required int totalSets,
    required double volumeKg,
    this.personalRecordKg = const Value.absent(),
    this.personalRecordExerciseName = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routineName = Value(routineName),
       completedAt = Value(completedAt),
       durationSeconds = Value(durationSeconds),
       completedSets = Value(completedSets),
       totalSets = Value(totalSets),
       volumeKg = Value(volumeKg);
  static Insertable<WorkoutSessionRow> custom({
    Expression<String>? id,
    Expression<String>? routineId,
    Expression<String>? routineName,
    Expression<DateTime>? completedAt,
    Expression<int>? durationSeconds,
    Expression<int>? completedSets,
    Expression<int>? totalSets,
    Expression<double>? volumeKg,
    Expression<double>? personalRecordKg,
    Expression<String>? personalRecordExerciseName,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (routineName != null) 'routine_name': routineName,
      if (completedAt != null) 'completed_at': completedAt,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (completedSets != null) 'completed_sets': completedSets,
      if (totalSets != null) 'total_sets': totalSets,
      if (volumeKg != null) 'volume_kg': volumeKg,
      if (personalRecordKg != null) 'personal_record_kg': personalRecordKg,
      if (personalRecordExerciseName != null)
        'personal_record_exercise_name': personalRecordExerciseName,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSessionsTableCompanion copyWith({
    Value<String>? id,
    Value<String?>? routineId,
    Value<String>? routineName,
    Value<DateTime>? completedAt,
    Value<int>? durationSeconds,
    Value<int>? completedSets,
    Value<int>? totalSets,
    Value<double>? volumeKg,
    Value<double?>? personalRecordKg,
    Value<String?>? personalRecordExerciseName,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return WorkoutSessionsTableCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      routineName: routineName ?? this.routineName,
      completedAt: completedAt ?? this.completedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      completedSets: completedSets ?? this.completedSets,
      totalSets: totalSets ?? this.totalSets,
      volumeKg: volumeKg ?? this.volumeKg,
      personalRecordKg: personalRecordKg ?? this.personalRecordKg,
      personalRecordExerciseName:
          personalRecordExerciseName ?? this.personalRecordExerciseName,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (routineName.present) {
      map['routine_name'] = Variable<String>(routineName.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (completedSets.present) {
      map['completed_sets'] = Variable<int>(completedSets.value);
    }
    if (totalSets.present) {
      map['total_sets'] = Variable<int>(totalSets.value);
    }
    if (volumeKg.present) {
      map['volume_kg'] = Variable<double>(volumeKg.value);
    }
    if (personalRecordKg.present) {
      map['personal_record_kg'] = Variable<double>(personalRecordKg.value);
    }
    if (personalRecordExerciseName.present) {
      map['personal_record_exercise_name'] = Variable<String>(
        personalRecordExerciseName.value,
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionsTableCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('routineName: $routineName, ')
          ..write('completedAt: $completedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('completedSets: $completedSets, ')
          ..write('totalSets: $totalSets, ')
          ..write('volumeKg: $volumeKg, ')
          ..write('personalRecordKg: $personalRecordKg, ')
          ..write('personalRecordExerciseName: $personalRecordExerciseName, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionExercisesTableTable extends WorkoutSessionExercisesTable
    with
        TableInfo<
          $WorkoutSessionExercisesTableTable,
          WorkoutSessionExerciseRow
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionExercisesTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseNameMeta = const VerificationMeta(
    'exerciseName',
  );
  @override
  late final GeneratedColumn<String> exerciseName = GeneratedColumn<String>(
    'exercise_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedSetsMeta = const VerificationMeta(
    'completedSets',
  );
  @override
  late final GeneratedColumn<int> completedSets = GeneratedColumn<int>(
    'completed_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _volumeKgMeta = const VerificationMeta(
    'volumeKg',
  );
  @override
  late final GeneratedColumn<double> volumeKg = GeneratedColumn<double>(
    'volume_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    exerciseId,
    exerciseName,
    completedSets,
    volumeKg,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_session_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSessionExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('exercise_name')) {
      context.handle(
        _exerciseNameMeta,
        exerciseName.isAcceptableOrUnknown(
          data['exercise_name']!,
          _exerciseNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseNameMeta);
    }
    if (data.containsKey('completed_sets')) {
      context.handle(
        _completedSetsMeta,
        completedSets.isAcceptableOrUnknown(
          data['completed_sets']!,
          _completedSetsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedSetsMeta);
    }
    if (data.containsKey('volume_kg')) {
      context.handle(
        _volumeKgMeta,
        volumeKg.isAcceptableOrUnknown(data['volume_kg']!, _volumeKgMeta),
      );
    } else if (isInserting) {
      context.missing(_volumeKgMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSessionExerciseRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSessionExerciseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      exerciseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_name'],
      )!,
      completedSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_sets'],
      )!,
      volumeKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volume_kg'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $WorkoutSessionExercisesTableTable createAlias(String alias) {
    return $WorkoutSessionExercisesTableTable(attachedDatabase, alias);
  }
}

class WorkoutSessionExerciseRow extends DataClass
    implements Insertable<WorkoutSessionExerciseRow> {
  final int id;
  final String sessionId;
  final String exerciseId;
  final String exerciseName;
  final int completedSets;
  final double volumeKg;
  final int sortOrder;
  const WorkoutSessionExerciseRow({
    required this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.exerciseName,
    required this.completedSets,
    required this.volumeKg,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['exercise_name'] = Variable<String>(exerciseName);
    map['completed_sets'] = Variable<int>(completedSets);
    map['volume_kg'] = Variable<double>(volumeKg);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  WorkoutSessionExercisesTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionExercisesTableCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      exerciseId: Value(exerciseId),
      exerciseName: Value(exerciseName),
      completedSets: Value(completedSets),
      volumeKg: Value(volumeKg),
      sortOrder: Value(sortOrder),
    );
  }

  factory WorkoutSessionExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSessionExerciseRow(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      exerciseName: serializer.fromJson<String>(json['exerciseName']),
      completedSets: serializer.fromJson<int>(json['completedSets']),
      volumeKg: serializer.fromJson<double>(json['volumeKg']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'exerciseName': serializer.toJson<String>(exerciseName),
      'completedSets': serializer.toJson<int>(completedSets),
      'volumeKg': serializer.toJson<double>(volumeKg),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  WorkoutSessionExerciseRow copyWith({
    int? id,
    String? sessionId,
    String? exerciseId,
    String? exerciseName,
    int? completedSets,
    double? volumeKg,
    int? sortOrder,
  }) => WorkoutSessionExerciseRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    exerciseId: exerciseId ?? this.exerciseId,
    exerciseName: exerciseName ?? this.exerciseName,
    completedSets: completedSets ?? this.completedSets,
    volumeKg: volumeKg ?? this.volumeKg,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  WorkoutSessionExerciseRow copyWithCompanion(
    WorkoutSessionExercisesTableCompanion data,
  ) {
    return WorkoutSessionExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      exerciseName: data.exerciseName.present
          ? data.exerciseName.value
          : this.exerciseName,
      completedSets: data.completedSets.present
          ? data.completedSets.value
          : this.completedSets,
      volumeKg: data.volumeKg.present ? data.volumeKg.value : this.volumeKg,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionExerciseRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('exerciseName: $exerciseName, ')
          ..write('completedSets: $completedSets, ')
          ..write('volumeKg: $volumeKg, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    exerciseId,
    exerciseName,
    completedSets,
    volumeKg,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSessionExerciseRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.exerciseId == this.exerciseId &&
          other.exerciseName == this.exerciseName &&
          other.completedSets == this.completedSets &&
          other.volumeKg == this.volumeKg &&
          other.sortOrder == this.sortOrder);
}

class WorkoutSessionExercisesTableCompanion
    extends UpdateCompanion<WorkoutSessionExerciseRow> {
  final Value<int> id;
  final Value<String> sessionId;
  final Value<String> exerciseId;
  final Value<String> exerciseName;
  final Value<int> completedSets;
  final Value<double> volumeKg;
  final Value<int> sortOrder;
  const WorkoutSessionExercisesTableCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.exerciseName = const Value.absent(),
    this.completedSets = const Value.absent(),
    this.volumeKg = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  WorkoutSessionExercisesTableCompanion.insert({
    this.id = const Value.absent(),
    required String sessionId,
    required String exerciseId,
    required String exerciseName,
    required int completedSets,
    required double volumeKg,
    this.sortOrder = const Value.absent(),
  }) : sessionId = Value(sessionId),
       exerciseId = Value(exerciseId),
       exerciseName = Value(exerciseName),
       completedSets = Value(completedSets),
       volumeKg = Value(volumeKg);
  static Insertable<WorkoutSessionExerciseRow> custom({
    Expression<int>? id,
    Expression<String>? sessionId,
    Expression<String>? exerciseId,
    Expression<String>? exerciseName,
    Expression<int>? completedSets,
    Expression<double>? volumeKg,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (exerciseName != null) 'exercise_name': exerciseName,
      if (completedSets != null) 'completed_sets': completedSets,
      if (volumeKg != null) 'volume_kg': volumeKg,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  WorkoutSessionExercisesTableCompanion copyWith({
    Value<int>? id,
    Value<String>? sessionId,
    Value<String>? exerciseId,
    Value<String>? exerciseName,
    Value<int>? completedSets,
    Value<double>? volumeKg,
    Value<int>? sortOrder,
  }) {
    return WorkoutSessionExercisesTableCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      completedSets: completedSets ?? this.completedSets,
      volumeKg: volumeKg ?? this.volumeKg,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (exerciseName.present) {
      map['exercise_name'] = Variable<String>(exerciseName.value);
    }
    if (completedSets.present) {
      map['completed_sets'] = Variable<int>(completedSets.value);
    }
    if (volumeKg.present) {
      map['volume_kg'] = Variable<double>(volumeKg.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionExercisesTableCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('exerciseName: $exerciseName, ')
          ..write('completedSets: $completedSets, ')
          ..write('volumeKg: $volumeKg, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $BodyWeightEntriesTableTable extends BodyWeightEntriesTable
    with TableInfo<$BodyWeightEntriesTableTable, BodyWeightEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyWeightEntriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, recordedAt, weightKg, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_weight_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyWeightEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BodyWeightEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyWeightEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $BodyWeightEntriesTableTable createAlias(String alias) {
    return $BodyWeightEntriesTableTable(attachedDatabase, alias);
  }
}

class BodyWeightEntryRow extends DataClass
    implements Insertable<BodyWeightEntryRow> {
  final String id;
  final DateTime recordedAt;
  final double weightKg;
  final String? note;
  const BodyWeightEntryRow({
    required this.id,
    required this.recordedAt,
    required this.weightKg,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  BodyWeightEntriesTableCompanion toCompanion(bool nullToAbsent) {
    return BodyWeightEntriesTableCompanion(
      id: Value(id),
      recordedAt: Value(recordedAt),
      weightKg: Value(weightKg),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory BodyWeightEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyWeightEntryRow(
      id: serializer.fromJson<String>(json['id']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'weightKg': serializer.toJson<double>(weightKg),
      'note': serializer.toJson<String?>(note),
    };
  }

  BodyWeightEntryRow copyWith({
    String? id,
    DateTime? recordedAt,
    double? weightKg,
    Value<String?> note = const Value.absent(),
  }) => BodyWeightEntryRow(
    id: id ?? this.id,
    recordedAt: recordedAt ?? this.recordedAt,
    weightKg: weightKg ?? this.weightKg,
    note: note.present ? note.value : this.note,
  );
  BodyWeightEntryRow copyWithCompanion(BodyWeightEntriesTableCompanion data) {
    return BodyWeightEntryRow(
      id: data.id.present ? data.id.value : this.id,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyWeightEntryRow(')
          ..write('id: $id, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('weightKg: $weightKg, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, recordedAt, weightKg, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyWeightEntryRow &&
          other.id == this.id &&
          other.recordedAt == this.recordedAt &&
          other.weightKg == this.weightKg &&
          other.note == this.note);
}

class BodyWeightEntriesTableCompanion
    extends UpdateCompanion<BodyWeightEntryRow> {
  final Value<String> id;
  final Value<DateTime> recordedAt;
  final Value<double> weightKg;
  final Value<String?> note;
  final Value<int> rowid;
  const BodyWeightEntriesTableCompanion({
    this.id = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BodyWeightEntriesTableCompanion.insert({
    required String id,
    required DateTime recordedAt,
    required double weightKg,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       recordedAt = Value(recordedAt),
       weightKg = Value(weightKg);
  static Insertable<BodyWeightEntryRow> custom({
    Expression<String>? id,
    Expression<DateTime>? recordedAt,
    Expression<double>? weightKg,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (weightKg != null) 'weight_kg': weightKg,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BodyWeightEntriesTableCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? recordedAt,
    Value<double>? weightKg,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return BodyWeightEntriesTableCompanion(
      id: id ?? this.id,
      recordedAt: recordedAt ?? this.recordedAt,
      weightKg: weightKg ?? this.weightKg,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyWeightEntriesTableCompanion(')
          ..write('id: $id, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('weightKg: $weightKg, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActiveWorkoutDraftsTableTable extends ActiveWorkoutDraftsTable
    with TableInfo<$ActiveWorkoutDraftsTableTable, ActiveWorkoutDraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActiveWorkoutDraftsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routineNameMeta = const VerificationMeta(
    'routineName',
  );
  @override
  late final GeneratedColumn<String> routineName = GeneratedColumn<String>(
    'routine_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIndexMeta = const VerificationMeta(
    'exerciseIndex',
  );
  @override
  late final GeneratedColumn<int> exerciseIndex = GeneratedColumn<int>(
    'exercise_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _restUntilMeta = const VerificationMeta(
    'restUntil',
  );
  @override
  late final GeneratedColumn<DateTime> restUntil = GeneratedColumn<DateTime>(
    'rest_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restBaseSecondsMeta = const VerificationMeta(
    'restBaseSeconds',
  );
  @override
  late final GeneratedColumn<int> restBaseSeconds = GeneratedColumn<int>(
    'rest_base_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _showLoadMeta = const VerificationMeta(
    'showLoad',
  );
  @override
  late final GeneratedColumn<bool> showLoad = GeneratedColumn<bool>(
    'show_load',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_load" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    routineName,
    startedAt,
    exerciseIndex,
    restUntil,
    restBaseSeconds,
    showLoad,
    payloadJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'active_workout_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActiveWorkoutDraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    }
    if (data.containsKey('routine_name')) {
      context.handle(
        _routineNameMeta,
        routineName.isAcceptableOrUnknown(
          data['routine_name']!,
          _routineNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_routineNameMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('exercise_index')) {
      context.handle(
        _exerciseIndexMeta,
        exerciseIndex.isAcceptableOrUnknown(
          data['exercise_index']!,
          _exerciseIndexMeta,
        ),
      );
    }
    if (data.containsKey('rest_until')) {
      context.handle(
        _restUntilMeta,
        restUntil.isAcceptableOrUnknown(data['rest_until']!, _restUntilMeta),
      );
    }
    if (data.containsKey('rest_base_seconds')) {
      context.handle(
        _restBaseSecondsMeta,
        restBaseSeconds.isAcceptableOrUnknown(
          data['rest_base_seconds']!,
          _restBaseSecondsMeta,
        ),
      );
    }
    if (data.containsKey('show_load')) {
      context.handle(
        _showLoadMeta,
        showLoad.isAcceptableOrUnknown(data['show_load']!, _showLoadMeta),
      );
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActiveWorkoutDraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActiveWorkoutDraftRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      ),
      routineName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_name'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      exerciseIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_index'],
      )!,
      restUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}rest_until'],
      ),
      restBaseSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_base_seconds'],
      ),
      showLoad: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_load'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ActiveWorkoutDraftsTableTable createAlias(String alias) {
    return $ActiveWorkoutDraftsTableTable(attachedDatabase, alias);
  }
}

class ActiveWorkoutDraftRow extends DataClass
    implements Insertable<ActiveWorkoutDraftRow> {
  final int id;
  final String? routineId;
  final String routineName;
  final DateTime startedAt;
  final int exerciseIndex;
  final DateTime? restUntil;
  final int? restBaseSeconds;
  final bool showLoad;

  /// Estado serializado en JSON con los ejercicios y series del entrenamiento en curso.
  final String payloadJson;
  final DateTime updatedAt;
  const ActiveWorkoutDraftRow({
    required this.id,
    this.routineId,
    required this.routineName,
    required this.startedAt,
    required this.exerciseIndex,
    this.restUntil,
    this.restBaseSeconds,
    required this.showLoad,
    required this.payloadJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || routineId != null) {
      map['routine_id'] = Variable<String>(routineId);
    }
    map['routine_name'] = Variable<String>(routineName);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['exercise_index'] = Variable<int>(exerciseIndex);
    if (!nullToAbsent || restUntil != null) {
      map['rest_until'] = Variable<DateTime>(restUntil);
    }
    if (!nullToAbsent || restBaseSeconds != null) {
      map['rest_base_seconds'] = Variable<int>(restBaseSeconds);
    }
    map['show_load'] = Variable<bool>(showLoad);
    map['payload_json'] = Variable<String>(payloadJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ActiveWorkoutDraftsTableCompanion toCompanion(bool nullToAbsent) {
    return ActiveWorkoutDraftsTableCompanion(
      id: Value(id),
      routineId: routineId == null && nullToAbsent
          ? const Value.absent()
          : Value(routineId),
      routineName: Value(routineName),
      startedAt: Value(startedAt),
      exerciseIndex: Value(exerciseIndex),
      restUntil: restUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(restUntil),
      restBaseSeconds: restBaseSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(restBaseSeconds),
      showLoad: Value(showLoad),
      payloadJson: Value(payloadJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory ActiveWorkoutDraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActiveWorkoutDraftRow(
      id: serializer.fromJson<int>(json['id']),
      routineId: serializer.fromJson<String?>(json['routineId']),
      routineName: serializer.fromJson<String>(json['routineName']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      exerciseIndex: serializer.fromJson<int>(json['exerciseIndex']),
      restUntil: serializer.fromJson<DateTime?>(json['restUntil']),
      restBaseSeconds: serializer.fromJson<int?>(json['restBaseSeconds']),
      showLoad: serializer.fromJson<bool>(json['showLoad']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineId': serializer.toJson<String?>(routineId),
      'routineName': serializer.toJson<String>(routineName),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'exerciseIndex': serializer.toJson<int>(exerciseIndex),
      'restUntil': serializer.toJson<DateTime?>(restUntil),
      'restBaseSeconds': serializer.toJson<int?>(restBaseSeconds),
      'showLoad': serializer.toJson<bool>(showLoad),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ActiveWorkoutDraftRow copyWith({
    int? id,
    Value<String?> routineId = const Value.absent(),
    String? routineName,
    DateTime? startedAt,
    int? exerciseIndex,
    Value<DateTime?> restUntil = const Value.absent(),
    Value<int?> restBaseSeconds = const Value.absent(),
    bool? showLoad,
    String? payloadJson,
    DateTime? updatedAt,
  }) => ActiveWorkoutDraftRow(
    id: id ?? this.id,
    routineId: routineId.present ? routineId.value : this.routineId,
    routineName: routineName ?? this.routineName,
    startedAt: startedAt ?? this.startedAt,
    exerciseIndex: exerciseIndex ?? this.exerciseIndex,
    restUntil: restUntil.present ? restUntil.value : this.restUntil,
    restBaseSeconds: restBaseSeconds.present
        ? restBaseSeconds.value
        : this.restBaseSeconds,
    showLoad: showLoad ?? this.showLoad,
    payloadJson: payloadJson ?? this.payloadJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ActiveWorkoutDraftRow copyWithCompanion(
    ActiveWorkoutDraftsTableCompanion data,
  ) {
    return ActiveWorkoutDraftRow(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      routineName: data.routineName.present
          ? data.routineName.value
          : this.routineName,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      exerciseIndex: data.exerciseIndex.present
          ? data.exerciseIndex.value
          : this.exerciseIndex,
      restUntil: data.restUntil.present ? data.restUntil.value : this.restUntil,
      restBaseSeconds: data.restBaseSeconds.present
          ? data.restBaseSeconds.value
          : this.restBaseSeconds,
      showLoad: data.showLoad.present ? data.showLoad.value : this.showLoad,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActiveWorkoutDraftRow(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('routineName: $routineName, ')
          ..write('startedAt: $startedAt, ')
          ..write('exerciseIndex: $exerciseIndex, ')
          ..write('restUntil: $restUntil, ')
          ..write('restBaseSeconds: $restBaseSeconds, ')
          ..write('showLoad: $showLoad, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routineId,
    routineName,
    startedAt,
    exerciseIndex,
    restUntil,
    restBaseSeconds,
    showLoad,
    payloadJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActiveWorkoutDraftRow &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.routineName == this.routineName &&
          other.startedAt == this.startedAt &&
          other.exerciseIndex == this.exerciseIndex &&
          other.restUntil == this.restUntil &&
          other.restBaseSeconds == this.restBaseSeconds &&
          other.showLoad == this.showLoad &&
          other.payloadJson == this.payloadJson &&
          other.updatedAt == this.updatedAt);
}

class ActiveWorkoutDraftsTableCompanion
    extends UpdateCompanion<ActiveWorkoutDraftRow> {
  final Value<int> id;
  final Value<String?> routineId;
  final Value<String> routineName;
  final Value<DateTime> startedAt;
  final Value<int> exerciseIndex;
  final Value<DateTime?> restUntil;
  final Value<int?> restBaseSeconds;
  final Value<bool> showLoad;
  final Value<String> payloadJson;
  final Value<DateTime> updatedAt;
  const ActiveWorkoutDraftsTableCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.routineName = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.exerciseIndex = const Value.absent(),
    this.restUntil = const Value.absent(),
    this.restBaseSeconds = const Value.absent(),
    this.showLoad = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ActiveWorkoutDraftsTableCompanion.insert({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    required String routineName,
    required DateTime startedAt,
    this.exerciseIndex = const Value.absent(),
    this.restUntil = const Value.absent(),
    this.restBaseSeconds = const Value.absent(),
    this.showLoad = const Value.absent(),
    required String payloadJson,
    this.updatedAt = const Value.absent(),
  }) : routineName = Value(routineName),
       startedAt = Value(startedAt),
       payloadJson = Value(payloadJson);
  static Insertable<ActiveWorkoutDraftRow> custom({
    Expression<int>? id,
    Expression<String>? routineId,
    Expression<String>? routineName,
    Expression<DateTime>? startedAt,
    Expression<int>? exerciseIndex,
    Expression<DateTime>? restUntil,
    Expression<int>? restBaseSeconds,
    Expression<bool>? showLoad,
    Expression<String>? payloadJson,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (routineName != null) 'routine_name': routineName,
      if (startedAt != null) 'started_at': startedAt,
      if (exerciseIndex != null) 'exercise_index': exerciseIndex,
      if (restUntil != null) 'rest_until': restUntil,
      if (restBaseSeconds != null) 'rest_base_seconds': restBaseSeconds,
      if (showLoad != null) 'show_load': showLoad,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ActiveWorkoutDraftsTableCompanion copyWith({
    Value<int>? id,
    Value<String?>? routineId,
    Value<String>? routineName,
    Value<DateTime>? startedAt,
    Value<int>? exerciseIndex,
    Value<DateTime?>? restUntil,
    Value<int?>? restBaseSeconds,
    Value<bool>? showLoad,
    Value<String>? payloadJson,
    Value<DateTime>? updatedAt,
  }) {
    return ActiveWorkoutDraftsTableCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      routineName: routineName ?? this.routineName,
      startedAt: startedAt ?? this.startedAt,
      exerciseIndex: exerciseIndex ?? this.exerciseIndex,
      restUntil: restUntil ?? this.restUntil,
      restBaseSeconds: restBaseSeconds ?? this.restBaseSeconds,
      showLoad: showLoad ?? this.showLoad,
      payloadJson: payloadJson ?? this.payloadJson,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (routineName.present) {
      map['routine_name'] = Variable<String>(routineName.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (exerciseIndex.present) {
      map['exercise_index'] = Variable<int>(exerciseIndex.value);
    }
    if (restUntil.present) {
      map['rest_until'] = Variable<DateTime>(restUntil.value);
    }
    if (restBaseSeconds.present) {
      map['rest_base_seconds'] = Variable<int>(restBaseSeconds.value);
    }
    if (showLoad.present) {
      map['show_load'] = Variable<bool>(showLoad.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActiveWorkoutDraftsTableCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('routineName: $routineName, ')
          ..write('startedAt: $startedAt, ')
          ..write('exerciseIndex: $exerciseIndex, ')
          ..write('restUntil: $restUntil, ')
          ..write('restBaseSeconds: $restBaseSeconds, ')
          ..write('showLoad: $showLoad, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$GainsDatabase extends GeneratedDatabase {
  _$GainsDatabase(QueryExecutor e) : super(e);
  $GainsDatabaseManager get managers => $GainsDatabaseManager(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $UserSettingsTableTable userSettingsTable =
      $UserSettingsTableTable(this);
  late final $RoutinesTableTable routinesTable = $RoutinesTableTable(this);
  late final $RoutineExercisesTableTable routineExercisesTable =
      $RoutineExercisesTableTable(this);
  late final $WorkoutSessionsTableTable workoutSessionsTable =
      $WorkoutSessionsTableTable(this);
  late final $WorkoutSessionExercisesTableTable workoutSessionExercisesTable =
      $WorkoutSessionExercisesTableTable(this);
  late final $BodyWeightEntriesTableTable bodyWeightEntriesTable =
      $BodyWeightEntriesTableTable(this);
  late final $ActiveWorkoutDraftsTableTable activeWorkoutDraftsTable =
      $ActiveWorkoutDraftsTableTable(this);
  late final Index idxRoutineExercisesRoutineOrder = Index(
    'idx_routine_exercises_routine_order',
    'CREATE INDEX idx_routine_exercises_routine_order ON routine_exercises (routine_id, sort_order)',
  );
  late final Index idxWorkoutSessionsCompletedAt = Index(
    'idx_workout_sessions_completed_at',
    'CREATE INDEX idx_workout_sessions_completed_at ON workout_sessions (completed_at)',
  );
  late final Index idxWorkoutSessionExercisesSessionOrder = Index(
    'idx_workout_session_exercises_session_order',
    'CREATE INDEX idx_workout_session_exercises_session_order ON workout_session_exercises (session_id, sort_order)',
  );
  late final Index idxBodyWeightEntriesRecordedAt = Index(
    'idx_body_weight_entries_recorded_at',
    'CREATE INDEX idx_body_weight_entries_recorded_at ON body_weight_entries (recorded_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProfiles,
    userSettingsTable,
    routinesTable,
    routineExercisesTable,
    workoutSessionsTable,
    workoutSessionExercisesTable,
    bodyWeightEntriesTable,
    activeWorkoutDraftsTable,
    idxRoutineExercisesRoutineOrder,
    idxWorkoutSessionsCompletedAt,
    idxWorkoutSessionExercisesSessionOrder,
    idxBodyWeightEntriesRecordedAt,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('routine_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('workout_session_exercises', kind: UpdateKind.delete),
      ],
    ),
  ]);
}

typedef $$UserProfilesTableCreateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<int> id,
      required String name,
      required String avatar,
      required int age,
      required int heightCm,
      required double weightKg,
      required double targetWeightKg,
      required int trainingDays,
      Value<String> membershipExpiry,
      Value<DateTime> updatedAt,
    });
typedef $$UserProfilesTableUpdateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> avatar,
      Value<int> age,
      Value<int> heightCm,
      Value<double> weightKg,
      Value<double> targetWeightKg,
      Value<int> trainingDays,
      Value<String> membershipExpiry,
      Value<DateTime> updatedAt,
    });

class $$UserProfilesTableFilterComposer
    extends Composer<_$GainsDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trainingDays => $composableBuilder(
    column: $table.trainingDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipExpiry => $composableBuilder(
    column: $table.membershipExpiry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$GainsDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trainingDays => $composableBuilder(
    column: $table.trainingDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipExpiry => $composableBuilder(
    column: $table.membershipExpiry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$GainsDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<int> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trainingDays => $composableBuilder(
    column: $table.trainingDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get membershipExpiry => $composableBuilder(
    column: $table.membershipExpiry,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserProfilesTableTableManager
    extends
        RootTableManager<
          _$GainsDatabase,
          $UserProfilesTable,
          UserProfileRow,
          $$UserProfilesTableFilterComposer,
          $$UserProfilesTableOrderingComposer,
          $$UserProfilesTableAnnotationComposer,
          $$UserProfilesTableCreateCompanionBuilder,
          $$UserProfilesTableUpdateCompanionBuilder,
          (
            UserProfileRow,
            BaseReferences<_$GainsDatabase, $UserProfilesTable, UserProfileRow>,
          ),
          UserProfileRow,
          PrefetchHooks Function()
        > {
  $$UserProfilesTableTableManager(_$GainsDatabase db, $UserProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> avatar = const Value.absent(),
                Value<int> age = const Value.absent(),
                Value<int> heightCm = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<double> targetWeightKg = const Value.absent(),
                Value<int> trainingDays = const Value.absent(),
                Value<String> membershipExpiry = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserProfilesCompanion(
                id: id,
                name: name,
                avatar: avatar,
                age: age,
                heightCm: heightCm,
                weightKg: weightKg,
                targetWeightKg: targetWeightKg,
                trainingDays: trainingDays,
                membershipExpiry: membershipExpiry,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String avatar,
                required int age,
                required int heightCm,
                required double weightKg,
                required double targetWeightKg,
                required int trainingDays,
                Value<String> membershipExpiry = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserProfilesCompanion.insert(
                id: id,
                name: name,
                avatar: avatar,
                age: age,
                heightCm: heightCm,
                weightKg: weightKg,
                targetWeightKg: targetWeightKg,
                trainingDays: trainingDays,
                membershipExpiry: membershipExpiry,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProfilesTable, UserProfileRow>(table),
                  BaseReferences<
                    _$GainsDatabase,
                    $UserProfilesTable,
                    UserProfileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$GainsDatabase,
      $UserProfilesTable,
      UserProfileRow,
      $$UserProfilesTableFilterComposer,
      $$UserProfilesTableOrderingComposer,
      $$UserProfilesTableAnnotationComposer,
      $$UserProfilesTableCreateCompanionBuilder,
      $$UserProfilesTableUpdateCompanionBuilder,
      (
        UserProfileRow,
        BaseReferences<_$GainsDatabase, $UserProfilesTable, UserProfileRow>,
      ),
      UserProfileRow,
      PrefetchHooks Function()
    >;
typedef $$UserSettingsTableTableCreateCompanionBuilder =
    UserSettingsTableCompanion Function({
      Value<int> id,
      Value<String> weightUnit,
      Value<int> restTimerSeconds,
      Value<bool> autoStartRest,
      Value<bool> hapticFeedback,
      Value<String> themeMode,
      Value<bool> coachmarkSeen,
      Value<bool> homeCoachmarkSeen,
      Value<bool> progressCoachmarkSeen,
      Value<DateTime> updatedAt,
    });
typedef $$UserSettingsTableTableUpdateCompanionBuilder =
    UserSettingsTableCompanion Function({
      Value<int> id,
      Value<String> weightUnit,
      Value<int> restTimerSeconds,
      Value<bool> autoStartRest,
      Value<bool> hapticFeedback,
      Value<String> themeMode,
      Value<bool> coachmarkSeen,
      Value<bool> homeCoachmarkSeen,
      Value<bool> progressCoachmarkSeen,
      Value<DateTime> updatedAt,
    });

class $$UserSettingsTableTableFilterComposer
    extends Composer<_$GainsDatabase, $UserSettingsTableTable> {
  $$UserSettingsTableTableFilterComposer({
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

  ColumnFilters<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restTimerSeconds => $composableBuilder(
    column: $table.restTimerSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoStartRest => $composableBuilder(
    column: $table.autoStartRest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hapticFeedback => $composableBuilder(
    column: $table.hapticFeedback,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get coachmarkSeen => $composableBuilder(
    column: $table.coachmarkSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get homeCoachmarkSeen => $composableBuilder(
    column: $table.homeCoachmarkSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get progressCoachmarkSeen => $composableBuilder(
    column: $table.progressCoachmarkSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserSettingsTableTableOrderingComposer
    extends Composer<_$GainsDatabase, $UserSettingsTableTable> {
  $$UserSettingsTableTableOrderingComposer({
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

  ColumnOrderings<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restTimerSeconds => $composableBuilder(
    column: $table.restTimerSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoStartRest => $composableBuilder(
    column: $table.autoStartRest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hapticFeedback => $composableBuilder(
    column: $table.hapticFeedback,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get coachmarkSeen => $composableBuilder(
    column: $table.coachmarkSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get homeCoachmarkSeen => $composableBuilder(
    column: $table.homeCoachmarkSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get progressCoachmarkSeen => $composableBuilder(
    column: $table.progressCoachmarkSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserSettingsTableTableAnnotationComposer
    extends Composer<_$GainsDatabase, $UserSettingsTableTable> {
  $$UserSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restTimerSeconds => $composableBuilder(
    column: $table.restTimerSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoStartRest => $composableBuilder(
    column: $table.autoStartRest,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hapticFeedback => $composableBuilder(
    column: $table.hapticFeedback,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<bool> get coachmarkSeen => $composableBuilder(
    column: $table.coachmarkSeen,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get homeCoachmarkSeen => $composableBuilder(
    column: $table.homeCoachmarkSeen,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get progressCoachmarkSeen => $composableBuilder(
    column: $table.progressCoachmarkSeen,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserSettingsTableTableTableManager
    extends
        RootTableManager<
          _$GainsDatabase,
          $UserSettingsTableTable,
          UserSettingsRow,
          $$UserSettingsTableTableFilterComposer,
          $$UserSettingsTableTableOrderingComposer,
          $$UserSettingsTableTableAnnotationComposer,
          $$UserSettingsTableTableCreateCompanionBuilder,
          $$UserSettingsTableTableUpdateCompanionBuilder,
          (
            UserSettingsRow,
            BaseReferences<
              _$GainsDatabase,
              $UserSettingsTableTable,
              UserSettingsRow
            >,
          ),
          UserSettingsRow,
          PrefetchHooks Function()
        > {
  $$UserSettingsTableTableTableManager(
    _$GainsDatabase db,
    $UserSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> weightUnit = const Value.absent(),
                Value<int> restTimerSeconds = const Value.absent(),
                Value<bool> autoStartRest = const Value.absent(),
                Value<bool> hapticFeedback = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> coachmarkSeen = const Value.absent(),
                Value<bool> homeCoachmarkSeen = const Value.absent(),
                Value<bool> progressCoachmarkSeen = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserSettingsTableCompanion(
                id: id,
                weightUnit: weightUnit,
                restTimerSeconds: restTimerSeconds,
                autoStartRest: autoStartRest,
                hapticFeedback: hapticFeedback,
                themeMode: themeMode,
                coachmarkSeen: coachmarkSeen,
                homeCoachmarkSeen: homeCoachmarkSeen,
                progressCoachmarkSeen: progressCoachmarkSeen,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> weightUnit = const Value.absent(),
                Value<int> restTimerSeconds = const Value.absent(),
                Value<bool> autoStartRest = const Value.absent(),
                Value<bool> hapticFeedback = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> coachmarkSeen = const Value.absent(),
                Value<bool> homeCoachmarkSeen = const Value.absent(),
                Value<bool> progressCoachmarkSeen = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserSettingsTableCompanion.insert(
                id: id,
                weightUnit: weightUnit,
                restTimerSeconds: restTimerSeconds,
                autoStartRest: autoStartRest,
                hapticFeedback: hapticFeedback,
                themeMode: themeMode,
                coachmarkSeen: coachmarkSeen,
                homeCoachmarkSeen: homeCoachmarkSeen,
                progressCoachmarkSeen: progressCoachmarkSeen,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserSettingsTableTable, UserSettingsRow>(table),
                  BaseReferences<
                    _$GainsDatabase,
                    $UserSettingsTableTable,
                    UserSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GainsDatabase,
      $UserSettingsTableTable,
      UserSettingsRow,
      $$UserSettingsTableTableFilterComposer,
      $$UserSettingsTableTableOrderingComposer,
      $$UserSettingsTableTableAnnotationComposer,
      $$UserSettingsTableTableCreateCompanionBuilder,
      $$UserSettingsTableTableUpdateCompanionBuilder,
      (
        UserSettingsRow,
        BaseReferences<
          _$GainsDatabase,
          $UserSettingsTableTable,
          UserSettingsRow
        >,
      ),
      UserSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$RoutinesTableTableCreateCompanionBuilder =
    RoutinesTableCompanion Function({
      required String id,
      required String name,
      Value<String> focusJson,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$RoutinesTableTableUpdateCompanionBuilder =
    RoutinesTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> focusJson,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$RoutinesTableTableReferences
    extends BaseReferences<_$GainsDatabase, $RoutinesTableTable, RoutineRow> {
  $$RoutinesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $RoutineExercisesTableTable,
    List<RoutineExerciseRow>
  >
  _routineExercisesTableRefsTable(_$GainsDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.routineExercisesTable,
        aliasName: 'routines__id__routine_exercises__routine_id',
      );

  $$RoutineExercisesTableTableProcessedTableManager
  get routineExercisesTableRefs {
    final manager = $$RoutineExercisesTableTableTableManager(
      $_db,
      $_db.routineExercisesTable,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routineExercisesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RoutinesTableTableFilterComposer
    extends Composer<_$GainsDatabase, $RoutinesTableTable> {
  $$RoutinesTableTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get focusJson => $composableBuilder(
    column: $table.focusJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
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

  Expression<bool> routineExercisesTableRefs(
    Expression<bool> Function($$RoutineExercisesTableTableFilterComposer f) f,
  ) {
    final $$RoutineExercisesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.routineExercisesTable,
          getReferencedColumn: (t) => t.routineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineExercisesTableTableFilterComposer(
                $db: $db,
                $table: $db.routineExercisesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RoutinesTableTableOrderingComposer
    extends Composer<_$GainsDatabase, $RoutinesTableTable> {
  $$RoutinesTableTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focusJson => $composableBuilder(
    column: $table.focusJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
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

class $$RoutinesTableTableAnnotationComposer
    extends Composer<_$GainsDatabase, $RoutinesTableTable> {
  $$RoutinesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get focusJson =>
      $composableBuilder(column: $table.focusJson, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> routineExercisesTableRefs<T extends Object>(
    Expression<T> Function($$RoutineExercisesTableTableAnnotationComposer a) f,
  ) {
    final $$RoutineExercisesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.routineExercisesTable,
          getReferencedColumn: (t) => t.routineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineExercisesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.routineExercisesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RoutinesTableTableTableManager
    extends
        RootTableManager<
          _$GainsDatabase,
          $RoutinesTableTable,
          RoutineRow,
          $$RoutinesTableTableFilterComposer,
          $$RoutinesTableTableOrderingComposer,
          $$RoutinesTableTableAnnotationComposer,
          $$RoutinesTableTableCreateCompanionBuilder,
          $$RoutinesTableTableUpdateCompanionBuilder,
          (RoutineRow, $$RoutinesTableTableReferences),
          RoutineRow,
          PrefetchHooks Function({bool routineExercisesTableRefs})
        > {
  $$RoutinesTableTableTableManager(
    _$GainsDatabase db,
    $RoutinesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutinesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutinesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutinesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> focusJson = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutinesTableCompanion(
                id: id,
                name: name,
                focusJson: focusJson,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> focusJson = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutinesTableCompanion.insert(
                id: id,
                name: name,
                focusJson: focusJson,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutinesTableTable, RoutineRow>(table),
                  $$RoutinesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineExercisesTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (routineExercisesTableRefs) db.routineExercisesTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (routineExercisesTableRefs)
                    await $_getPrefetchedDataByColumns<
                      RoutineRow,
                      $RoutinesTableTable,
                      RoutineExerciseRow,
                      $RoutineExercisesTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$RoutinesTableTableReferences
                          ._routineExercisesTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RoutinesTableTableReferences(
                            db,
                            table,
                            p0,
                          ).routineExercisesTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'routine_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RoutinesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GainsDatabase,
      $RoutinesTableTable,
      RoutineRow,
      $$RoutinesTableTableFilterComposer,
      $$RoutinesTableTableOrderingComposer,
      $$RoutinesTableTableAnnotationComposer,
      $$RoutinesTableTableCreateCompanionBuilder,
      $$RoutinesTableTableUpdateCompanionBuilder,
      (RoutineRow, $$RoutinesTableTableReferences),
      RoutineRow,
      PrefetchHooks Function({bool routineExercisesTableRefs})
    >;
typedef $$RoutineExercisesTableTableCreateCompanionBuilder =
    RoutineExercisesTableCompanion Function({
      Value<int> id,
      required String routineId,
      required String exerciseId,
      required String exerciseName,
      required String muscle,
      required String bodyPart,
      required String equipment,
      Value<String> loadType,
      Value<int> setsCount,
      Value<int> reps,
      Value<double> weightKg,
      Value<int> restSeconds,
      Value<int> sortOrder,
    });
typedef $$RoutineExercisesTableTableUpdateCompanionBuilder =
    RoutineExercisesTableCompanion Function({
      Value<int> id,
      Value<String> routineId,
      Value<String> exerciseId,
      Value<String> exerciseName,
      Value<String> muscle,
      Value<String> bodyPart,
      Value<String> equipment,
      Value<String> loadType,
      Value<int> setsCount,
      Value<int> reps,
      Value<double> weightKg,
      Value<int> restSeconds,
      Value<int> sortOrder,
    });

final class $$RoutineExercisesTableTableReferences
    extends
        BaseReferences<
          _$GainsDatabase,
          $RoutineExercisesTableTable,
          RoutineExerciseRow
        > {
  $$RoutineExercisesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutinesTableTable _routineIdTable(_$GainsDatabase db) => db
      .routinesTable
      .createAlias('routine_exercises__routine_id__routines__id');

  $$RoutinesTableTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $$RoutinesTableTableTableManager(
      $_db,
      $_db.routinesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoutineExercisesTableTableFilterComposer
    extends Composer<_$GainsDatabase, $RoutineExercisesTableTable> {
  $$RoutineExercisesTableTableFilterComposer({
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

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseName => $composableBuilder(
    column: $table.exerciseName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get muscle => $composableBuilder(
    column: $table.muscle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyPart => $composableBuilder(
    column: $table.bodyPart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loadType => $composableBuilder(
    column: $table.loadType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setsCount => $composableBuilder(
    column: $table.setsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableTableFilterComposer get routineId {
    final $$RoutinesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routinesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableTableFilterComposer(
            $db: $db,
            $table: $db.routinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableTableOrderingComposer
    extends Composer<_$GainsDatabase, $RoutineExercisesTableTable> {
  $$RoutineExercisesTableTableOrderingComposer({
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

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseName => $composableBuilder(
    column: $table.exerciseName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get muscle => $composableBuilder(
    column: $table.muscle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyPart => $composableBuilder(
    column: $table.bodyPart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loadType => $composableBuilder(
    column: $table.loadType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setsCount => $composableBuilder(
    column: $table.setsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableTableOrderingComposer get routineId {
    final $$RoutinesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routinesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableTableOrderingComposer(
            $db: $db,
            $table: $db.routinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableTableAnnotationComposer
    extends Composer<_$GainsDatabase, $RoutineExercisesTableTable> {
  $$RoutineExercisesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exerciseName => $composableBuilder(
    column: $table.exerciseName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get muscle =>
      $composableBuilder(column: $table.muscle, builder: (column) => column);

  GeneratedColumn<String> get bodyPart =>
      $composableBuilder(column: $table.bodyPart, builder: (column) => column);

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get loadType =>
      $composableBuilder(column: $table.loadType, builder: (column) => column);

  GeneratedColumn<int> get setsCount =>
      $composableBuilder(column: $table.setsCount, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$RoutinesTableTableAnnotationComposer get routineId {
    final $$RoutinesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routinesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.routinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableTableTableManager
    extends
        RootTableManager<
          _$GainsDatabase,
          $RoutineExercisesTableTable,
          RoutineExerciseRow,
          $$RoutineExercisesTableTableFilterComposer,
          $$RoutineExercisesTableTableOrderingComposer,
          $$RoutineExercisesTableTableAnnotationComposer,
          $$RoutineExercisesTableTableCreateCompanionBuilder,
          $$RoutineExercisesTableTableUpdateCompanionBuilder,
          (RoutineExerciseRow, $$RoutineExercisesTableTableReferences),
          RoutineExerciseRow,
          PrefetchHooks Function({bool routineId})
        > {
  $$RoutineExercisesTableTableTableManager(
    _$GainsDatabase db,
    $RoutineExercisesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineExercisesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RoutineExercisesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RoutineExercisesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<String> exerciseName = const Value.absent(),
                Value<String> muscle = const Value.absent(),
                Value<String> bodyPart = const Value.absent(),
                Value<String> equipment = const Value.absent(),
                Value<String> loadType = const Value.absent(),
                Value<int> setsCount = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<int> restSeconds = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => RoutineExercisesTableCompanion(
                id: id,
                routineId: routineId,
                exerciseId: exerciseId,
                exerciseName: exerciseName,
                muscle: muscle,
                bodyPart: bodyPart,
                equipment: equipment,
                loadType: loadType,
                setsCount: setsCount,
                reps: reps,
                weightKg: weightKg,
                restSeconds: restSeconds,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String routineId,
                required String exerciseId,
                required String exerciseName,
                required String muscle,
                required String bodyPart,
                required String equipment,
                Value<String> loadType = const Value.absent(),
                Value<int> setsCount = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<int> restSeconds = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => RoutineExercisesTableCompanion.insert(
                id: id,
                routineId: routineId,
                exerciseId: exerciseId,
                exerciseName: exerciseName,
                muscle: muscle,
                bodyPart: bodyPart,
                equipment: equipment,
                loadType: loadType,
                setsCount: setsCount,
                reps: reps,
                weightKg: weightKg,
                restSeconds: restSeconds,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineExercisesTableTable, RoutineExerciseRow>(
                    table,
                  ),
                  $$RoutineExercisesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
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
                    if (routineId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.routineId,
                                referencedTable:
                                    $$RoutineExercisesTableTableReferences
                                        ._routineIdTable(db),
                                referencedColumn:
                                    $$RoutineExercisesTableTableReferences
                                        ._routineIdTable(db)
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

typedef $$RoutineExercisesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GainsDatabase,
      $RoutineExercisesTableTable,
      RoutineExerciseRow,
      $$RoutineExercisesTableTableFilterComposer,
      $$RoutineExercisesTableTableOrderingComposer,
      $$RoutineExercisesTableTableAnnotationComposer,
      $$RoutineExercisesTableTableCreateCompanionBuilder,
      $$RoutineExercisesTableTableUpdateCompanionBuilder,
      (RoutineExerciseRow, $$RoutineExercisesTableTableReferences),
      RoutineExerciseRow,
      PrefetchHooks Function({bool routineId})
    >;
typedef $$WorkoutSessionsTableTableCreateCompanionBuilder =
    WorkoutSessionsTableCompanion Function({
      required String id,
      Value<String?> routineId,
      required String routineName,
      required DateTime completedAt,
      required int durationSeconds,
      required int completedSets,
      required int totalSets,
      required double volumeKg,
      Value<double?> personalRecordKg,
      Value<String?> personalRecordExerciseName,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$WorkoutSessionsTableTableUpdateCompanionBuilder =
    WorkoutSessionsTableCompanion Function({
      Value<String> id,
      Value<String?> routineId,
      Value<String> routineName,
      Value<DateTime> completedAt,
      Value<int> durationSeconds,
      Value<int> completedSets,
      Value<int> totalSets,
      Value<double> volumeKg,
      Value<double?> personalRecordKg,
      Value<String?> personalRecordExerciseName,
      Value<String?> notes,
      Value<int> rowid,
    });

final class $$WorkoutSessionsTableTableReferences
    extends
        BaseReferences<
          _$GainsDatabase,
          $WorkoutSessionsTableTable,
          WorkoutSessionRow
        > {
  $$WorkoutSessionsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $WorkoutSessionExercisesTableTable,
    List<WorkoutSessionExerciseRow>
  >
  _workoutSessionExercisesTableRefsTable(_$GainsDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.workoutSessionExercisesTable,
        aliasName:
            'workout_sessions__id__workout_session_exercises__session_id',
      );

  $$WorkoutSessionExercisesTableTableProcessedTableManager
  get workoutSessionExercisesTableRefs {
    final manager = $$WorkoutSessionExercisesTableTableTableManager(
      $_db,
      $_db.workoutSessionExercisesTable,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutSessionExercisesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutSessionsTableTableFilterComposer
    extends Composer<_$GainsDatabase, $WorkoutSessionsTableTable> {
  $$WorkoutSessionsTableTableFilterComposer({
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

  ColumnFilters<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routineName => $composableBuilder(
    column: $table.routineName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedSets => $composableBuilder(
    column: $table.completedSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSets => $composableBuilder(
    column: $table.totalSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volumeKg => $composableBuilder(
    column: $table.volumeKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get personalRecordKg => $composableBuilder(
    column: $table.personalRecordKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personalRecordExerciseName => $composableBuilder(
    column: $table.personalRecordExerciseName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> workoutSessionExercisesTableRefs(
    Expression<bool> Function(
      $$WorkoutSessionExercisesTableTableFilterComposer f,
    )
    f,
  ) {
    final $$WorkoutSessionExercisesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.workoutSessionExercisesTable,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSessionExercisesTableTableFilterComposer(
                $db: $db,
                $table: $db.workoutSessionExercisesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WorkoutSessionsTableTableOrderingComposer
    extends Composer<_$GainsDatabase, $WorkoutSessionsTableTable> {
  $$WorkoutSessionsTableTableOrderingComposer({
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

  ColumnOrderings<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routineName => $composableBuilder(
    column: $table.routineName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedSets => $composableBuilder(
    column: $table.completedSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSets => $composableBuilder(
    column: $table.totalSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volumeKg => $composableBuilder(
    column: $table.volumeKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get personalRecordKg => $composableBuilder(
    column: $table.personalRecordKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personalRecordExerciseName => $composableBuilder(
    column: $table.personalRecordExerciseName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutSessionsTableTableAnnotationComposer
    extends Composer<_$GainsDatabase, $WorkoutSessionsTableTable> {
  $$WorkoutSessionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get routineId =>
      $composableBuilder(column: $table.routineId, builder: (column) => column);

  GeneratedColumn<String> get routineName => $composableBuilder(
    column: $table.routineName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedSets => $composableBuilder(
    column: $table.completedSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSets =>
      $composableBuilder(column: $table.totalSets, builder: (column) => column);

  GeneratedColumn<double> get volumeKg =>
      $composableBuilder(column: $table.volumeKg, builder: (column) => column);

  GeneratedColumn<double> get personalRecordKg => $composableBuilder(
    column: $table.personalRecordKg,
    builder: (column) => column,
  );

  GeneratedColumn<String> get personalRecordExerciseName => $composableBuilder(
    column: $table.personalRecordExerciseName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  Expression<T> workoutSessionExercisesTableRefs<T extends Object>(
    Expression<T> Function(
      $$WorkoutSessionExercisesTableTableAnnotationComposer a,
    )
    f,
  ) {
    final $$WorkoutSessionExercisesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.workoutSessionExercisesTable,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSessionExercisesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutSessionExercisesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WorkoutSessionsTableTableTableManager
    extends
        RootTableManager<
          _$GainsDatabase,
          $WorkoutSessionsTableTable,
          WorkoutSessionRow,
          $$WorkoutSessionsTableTableFilterComposer,
          $$WorkoutSessionsTableTableOrderingComposer,
          $$WorkoutSessionsTableTableAnnotationComposer,
          $$WorkoutSessionsTableTableCreateCompanionBuilder,
          $$WorkoutSessionsTableTableUpdateCompanionBuilder,
          (WorkoutSessionRow, $$WorkoutSessionsTableTableReferences),
          WorkoutSessionRow,
          PrefetchHooks Function({bool workoutSessionExercisesTableRefs})
        > {
  $$WorkoutSessionsTableTableTableManager(
    _$GainsDatabase db,
    $WorkoutSessionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSessionsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSessionsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WorkoutSessionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                Value<String> routineName = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<int> completedSets = const Value.absent(),
                Value<int> totalSets = const Value.absent(),
                Value<double> volumeKg = const Value.absent(),
                Value<double?> personalRecordKg = const Value.absent(),
                Value<String?> personalRecordExerciseName =
                    const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsTableCompanion(
                id: id,
                routineId: routineId,
                routineName: routineName,
                completedAt: completedAt,
                durationSeconds: durationSeconds,
                completedSets: completedSets,
                totalSets: totalSets,
                volumeKg: volumeKg,
                personalRecordKg: personalRecordKg,
                personalRecordExerciseName: personalRecordExerciseName,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> routineId = const Value.absent(),
                required String routineName,
                required DateTime completedAt,
                required int durationSeconds,
                required int completedSets,
                required int totalSets,
                required double volumeKg,
                Value<double?> personalRecordKg = const Value.absent(),
                Value<String?> personalRecordExerciseName =
                    const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsTableCompanion.insert(
                id: id,
                routineId: routineId,
                routineName: routineName,
                completedAt: completedAt,
                durationSeconds: durationSeconds,
                completedSets: completedSets,
                totalSets: totalSets,
                volumeKg: volumeKg,
                personalRecordKg: personalRecordKg,
                personalRecordExerciseName: personalRecordExerciseName,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSessionsTableTable, WorkoutSessionRow>(
                    table,
                  ),
                  $$WorkoutSessionsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutSessionExercisesTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (workoutSessionExercisesTableRefs)
                  db.workoutSessionExercisesTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (workoutSessionExercisesTableRefs)
                    await $_getPrefetchedDataByColumns<
                      WorkoutSessionRow,
                      $WorkoutSessionsTableTable,
                      WorkoutSessionExerciseRow,
                      $WorkoutSessionExercisesTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$WorkoutSessionsTableTableReferences
                          ._workoutSessionExercisesTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WorkoutSessionsTableTableReferences(
                            db,
                            table,
                            p0,
                          ).workoutSessionExercisesTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'session_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutSessionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GainsDatabase,
      $WorkoutSessionsTableTable,
      WorkoutSessionRow,
      $$WorkoutSessionsTableTableFilterComposer,
      $$WorkoutSessionsTableTableOrderingComposer,
      $$WorkoutSessionsTableTableAnnotationComposer,
      $$WorkoutSessionsTableTableCreateCompanionBuilder,
      $$WorkoutSessionsTableTableUpdateCompanionBuilder,
      (WorkoutSessionRow, $$WorkoutSessionsTableTableReferences),
      WorkoutSessionRow,
      PrefetchHooks Function({bool workoutSessionExercisesTableRefs})
    >;
typedef $$WorkoutSessionExercisesTableTableCreateCompanionBuilder =
    WorkoutSessionExercisesTableCompanion Function({
      Value<int> id,
      required String sessionId,
      required String exerciseId,
      required String exerciseName,
      required int completedSets,
      required double volumeKg,
      Value<int> sortOrder,
    });
typedef $$WorkoutSessionExercisesTableTableUpdateCompanionBuilder =
    WorkoutSessionExercisesTableCompanion Function({
      Value<int> id,
      Value<String> sessionId,
      Value<String> exerciseId,
      Value<String> exerciseName,
      Value<int> completedSets,
      Value<double> volumeKg,
      Value<int> sortOrder,
    });

final class $$WorkoutSessionExercisesTableTableReferences
    extends
        BaseReferences<
          _$GainsDatabase,
          $WorkoutSessionExercisesTableTable,
          WorkoutSessionExerciseRow
        > {
  $$WorkoutSessionExercisesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutSessionsTableTable _sessionIdTable(_$GainsDatabase db) =>
      db.workoutSessionsTable.createAlias(
        'workout_session_exercises__session_id__workout_sessions__id',
      );

  $$WorkoutSessionsTableTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$WorkoutSessionsTableTableTableManager(
      $_db,
      $_db.workoutSessionsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WorkoutSessionExercisesTableTableFilterComposer
    extends Composer<_$GainsDatabase, $WorkoutSessionExercisesTableTable> {
  $$WorkoutSessionExercisesTableTableFilterComposer({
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

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseName => $composableBuilder(
    column: $table.exerciseName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedSets => $composableBuilder(
    column: $table.completedSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volumeKg => $composableBuilder(
    column: $table.volumeKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionsTableTableFilterComposer get sessionId {
    final $$WorkoutSessionsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessionsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessionsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSessionExercisesTableTableOrderingComposer
    extends Composer<_$GainsDatabase, $WorkoutSessionExercisesTableTable> {
  $$WorkoutSessionExercisesTableTableOrderingComposer({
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

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseName => $composableBuilder(
    column: $table.exerciseName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedSets => $composableBuilder(
    column: $table.completedSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volumeKg => $composableBuilder(
    column: $table.volumeKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionsTableTableOrderingComposer get sessionId {
    final $$WorkoutSessionsTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.workoutSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSessionsTableTableOrderingComposer(
                $db: $db,
                $table: $db.workoutSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$WorkoutSessionExercisesTableTableAnnotationComposer
    extends Composer<_$GainsDatabase, $WorkoutSessionExercisesTableTable> {
  $$WorkoutSessionExercisesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exerciseName => $composableBuilder(
    column: $table.exerciseName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedSets => $composableBuilder(
    column: $table.completedSets,
    builder: (column) => column,
  );

  GeneratedColumn<double> get volumeKg =>
      $composableBuilder(column: $table.volumeKg, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$WorkoutSessionsTableTableAnnotationComposer get sessionId {
    final $$WorkoutSessionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.workoutSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSessionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$WorkoutSessionExercisesTableTableTableManager
    extends
        RootTableManager<
          _$GainsDatabase,
          $WorkoutSessionExercisesTableTable,
          WorkoutSessionExerciseRow,
          $$WorkoutSessionExercisesTableTableFilterComposer,
          $$WorkoutSessionExercisesTableTableOrderingComposer,
          $$WorkoutSessionExercisesTableTableAnnotationComposer,
          $$WorkoutSessionExercisesTableTableCreateCompanionBuilder,
          $$WorkoutSessionExercisesTableTableUpdateCompanionBuilder,
          (
            WorkoutSessionExerciseRow,
            $$WorkoutSessionExercisesTableTableReferences,
          ),
          WorkoutSessionExerciseRow,
          PrefetchHooks Function({bool sessionId})
        > {
  $$WorkoutSessionExercisesTableTableTableManager(
    _$GainsDatabase db,
    $WorkoutSessionExercisesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSessionExercisesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$WorkoutSessionExercisesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WorkoutSessionExercisesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<String> exerciseName = const Value.absent(),
                Value<int> completedSets = const Value.absent(),
                Value<double> volumeKg = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => WorkoutSessionExercisesTableCompanion(
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                exerciseName: exerciseName,
                completedSets: completedSets,
                volumeKg: volumeKg,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sessionId,
                required String exerciseId,
                required String exerciseName,
                required int completedSets,
                required double volumeKg,
                Value<int> sortOrder = const Value.absent(),
              }) => WorkoutSessionExercisesTableCompanion.insert(
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                exerciseName: exerciseName,
                completedSets: completedSets,
                volumeKg: volumeKg,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $WorkoutSessionExercisesTableTable,
                    WorkoutSessionExerciseRow
                  >(table),
                  $$WorkoutSessionExercisesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable:
                                    $$WorkoutSessionExercisesTableTableReferences
                                        ._sessionIdTable(db),
                                referencedColumn:
                                    $$WorkoutSessionExercisesTableTableReferences
                                        ._sessionIdTable(db)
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

typedef $$WorkoutSessionExercisesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GainsDatabase,
      $WorkoutSessionExercisesTableTable,
      WorkoutSessionExerciseRow,
      $$WorkoutSessionExercisesTableTableFilterComposer,
      $$WorkoutSessionExercisesTableTableOrderingComposer,
      $$WorkoutSessionExercisesTableTableAnnotationComposer,
      $$WorkoutSessionExercisesTableTableCreateCompanionBuilder,
      $$WorkoutSessionExercisesTableTableUpdateCompanionBuilder,
      (
        WorkoutSessionExerciseRow,
        $$WorkoutSessionExercisesTableTableReferences,
      ),
      WorkoutSessionExerciseRow,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$BodyWeightEntriesTableTableCreateCompanionBuilder =
    BodyWeightEntriesTableCompanion Function({
      required String id,
      required DateTime recordedAt,
      required double weightKg,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$BodyWeightEntriesTableTableUpdateCompanionBuilder =
    BodyWeightEntriesTableCompanion Function({
      Value<String> id,
      Value<DateTime> recordedAt,
      Value<double> weightKg,
      Value<String?> note,
      Value<int> rowid,
    });

class $$BodyWeightEntriesTableTableFilterComposer
    extends Composer<_$GainsDatabase, $BodyWeightEntriesTableTable> {
  $$BodyWeightEntriesTableTableFilterComposer({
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

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyWeightEntriesTableTableOrderingComposer
    extends Composer<_$GainsDatabase, $BodyWeightEntriesTableTable> {
  $$BodyWeightEntriesTableTableOrderingComposer({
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

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyWeightEntriesTableTableAnnotationComposer
    extends Composer<_$GainsDatabase, $BodyWeightEntriesTableTable> {
  $$BodyWeightEntriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$BodyWeightEntriesTableTableTableManager
    extends
        RootTableManager<
          _$GainsDatabase,
          $BodyWeightEntriesTableTable,
          BodyWeightEntryRow,
          $$BodyWeightEntriesTableTableFilterComposer,
          $$BodyWeightEntriesTableTableOrderingComposer,
          $$BodyWeightEntriesTableTableAnnotationComposer,
          $$BodyWeightEntriesTableTableCreateCompanionBuilder,
          $$BodyWeightEntriesTableTableUpdateCompanionBuilder,
          (
            BodyWeightEntryRow,
            BaseReferences<
              _$GainsDatabase,
              $BodyWeightEntriesTableTable,
              BodyWeightEntryRow
            >,
          ),
          BodyWeightEntryRow,
          PrefetchHooks Function()
        > {
  $$BodyWeightEntriesTableTableTableManager(
    _$GainsDatabase db,
    $BodyWeightEntriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyWeightEntriesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$BodyWeightEntriesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BodyWeightEntriesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyWeightEntriesTableCompanion(
                id: id,
                recordedAt: recordedAt,
                weightKg: weightKg,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime recordedAt,
                required double weightKg,
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyWeightEntriesTableCompanion.insert(
                id: id,
                recordedAt: recordedAt,
                weightKg: weightKg,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodyWeightEntriesTableTable, BodyWeightEntryRow>(
                    table,
                  ),
                  BaseReferences<
                    _$GainsDatabase,
                    $BodyWeightEntriesTableTable,
                    BodyWeightEntryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BodyWeightEntriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GainsDatabase,
      $BodyWeightEntriesTableTable,
      BodyWeightEntryRow,
      $$BodyWeightEntriesTableTableFilterComposer,
      $$BodyWeightEntriesTableTableOrderingComposer,
      $$BodyWeightEntriesTableTableAnnotationComposer,
      $$BodyWeightEntriesTableTableCreateCompanionBuilder,
      $$BodyWeightEntriesTableTableUpdateCompanionBuilder,
      (
        BodyWeightEntryRow,
        BaseReferences<
          _$GainsDatabase,
          $BodyWeightEntriesTableTable,
          BodyWeightEntryRow
        >,
      ),
      BodyWeightEntryRow,
      PrefetchHooks Function()
    >;
typedef $$ActiveWorkoutDraftsTableTableCreateCompanionBuilder =
    ActiveWorkoutDraftsTableCompanion Function({
      Value<int> id,
      Value<String?> routineId,
      required String routineName,
      required DateTime startedAt,
      Value<int> exerciseIndex,
      Value<DateTime?> restUntil,
      Value<int?> restBaseSeconds,
      Value<bool> showLoad,
      required String payloadJson,
      Value<DateTime> updatedAt,
    });
typedef $$ActiveWorkoutDraftsTableTableUpdateCompanionBuilder =
    ActiveWorkoutDraftsTableCompanion Function({
      Value<int> id,
      Value<String?> routineId,
      Value<String> routineName,
      Value<DateTime> startedAt,
      Value<int> exerciseIndex,
      Value<DateTime?> restUntil,
      Value<int?> restBaseSeconds,
      Value<bool> showLoad,
      Value<String> payloadJson,
      Value<DateTime> updatedAt,
    });

class $$ActiveWorkoutDraftsTableTableFilterComposer
    extends Composer<_$GainsDatabase, $ActiveWorkoutDraftsTableTable> {
  $$ActiveWorkoutDraftsTableTableFilterComposer({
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

  ColumnFilters<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routineName => $composableBuilder(
    column: $table.routineName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exerciseIndex => $composableBuilder(
    column: $table.exerciseIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get restUntil => $composableBuilder(
    column: $table.restUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restBaseSeconds => $composableBuilder(
    column: $table.restBaseSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showLoad => $composableBuilder(
    column: $table.showLoad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActiveWorkoutDraftsTableTableOrderingComposer
    extends Composer<_$GainsDatabase, $ActiveWorkoutDraftsTableTable> {
  $$ActiveWorkoutDraftsTableTableOrderingComposer({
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

  ColumnOrderings<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routineName => $composableBuilder(
    column: $table.routineName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exerciseIndex => $composableBuilder(
    column: $table.exerciseIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get restUntil => $composableBuilder(
    column: $table.restUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restBaseSeconds => $composableBuilder(
    column: $table.restBaseSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showLoad => $composableBuilder(
    column: $table.showLoad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActiveWorkoutDraftsTableTableAnnotationComposer
    extends Composer<_$GainsDatabase, $ActiveWorkoutDraftsTableTable> {
  $$ActiveWorkoutDraftsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get routineId =>
      $composableBuilder(column: $table.routineId, builder: (column) => column);

  GeneratedColumn<String> get routineName => $composableBuilder(
    column: $table.routineName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get exerciseIndex => $composableBuilder(
    column: $table.exerciseIndex,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get restUntil =>
      $composableBuilder(column: $table.restUntil, builder: (column) => column);

  GeneratedColumn<int> get restBaseSeconds => $composableBuilder(
    column: $table.restBaseSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showLoad =>
      $composableBuilder(column: $table.showLoad, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ActiveWorkoutDraftsTableTableTableManager
    extends
        RootTableManager<
          _$GainsDatabase,
          $ActiveWorkoutDraftsTableTable,
          ActiveWorkoutDraftRow,
          $$ActiveWorkoutDraftsTableTableFilterComposer,
          $$ActiveWorkoutDraftsTableTableOrderingComposer,
          $$ActiveWorkoutDraftsTableTableAnnotationComposer,
          $$ActiveWorkoutDraftsTableTableCreateCompanionBuilder,
          $$ActiveWorkoutDraftsTableTableUpdateCompanionBuilder,
          (
            ActiveWorkoutDraftRow,
            BaseReferences<
              _$GainsDatabase,
              $ActiveWorkoutDraftsTableTable,
              ActiveWorkoutDraftRow
            >,
          ),
          ActiveWorkoutDraftRow,
          PrefetchHooks Function()
        > {
  $$ActiveWorkoutDraftsTableTableTableManager(
    _$GainsDatabase db,
    $ActiveWorkoutDraftsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActiveWorkoutDraftsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ActiveWorkoutDraftsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ActiveWorkoutDraftsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                Value<String> routineName = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> exerciseIndex = const Value.absent(),
                Value<DateTime?> restUntil = const Value.absent(),
                Value<int?> restBaseSeconds = const Value.absent(),
                Value<bool> showLoad = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ActiveWorkoutDraftsTableCompanion(
                id: id,
                routineId: routineId,
                routineName: routineName,
                startedAt: startedAt,
                exerciseIndex: exerciseIndex,
                restUntil: restUntil,
                restBaseSeconds: restBaseSeconds,
                showLoad: showLoad,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                required String routineName,
                required DateTime startedAt,
                Value<int> exerciseIndex = const Value.absent(),
                Value<DateTime?> restUntil = const Value.absent(),
                Value<int?> restBaseSeconds = const Value.absent(),
                Value<bool> showLoad = const Value.absent(),
                required String payloadJson,
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ActiveWorkoutDraftsTableCompanion.insert(
                id: id,
                routineId: routineId,
                routineName: routineName,
                startedAt: startedAt,
                exerciseIndex: exerciseIndex,
                restUntil: restUntil,
                restBaseSeconds: restBaseSeconds,
                showLoad: showLoad,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ActiveWorkoutDraftsTableTable,
                    ActiveWorkoutDraftRow
                  >(table),
                  BaseReferences<
                    _$GainsDatabase,
                    $ActiveWorkoutDraftsTableTable,
                    ActiveWorkoutDraftRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActiveWorkoutDraftsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GainsDatabase,
      $ActiveWorkoutDraftsTableTable,
      ActiveWorkoutDraftRow,
      $$ActiveWorkoutDraftsTableTableFilterComposer,
      $$ActiveWorkoutDraftsTableTableOrderingComposer,
      $$ActiveWorkoutDraftsTableTableAnnotationComposer,
      $$ActiveWorkoutDraftsTableTableCreateCompanionBuilder,
      $$ActiveWorkoutDraftsTableTableUpdateCompanionBuilder,
      (
        ActiveWorkoutDraftRow,
        BaseReferences<
          _$GainsDatabase,
          $ActiveWorkoutDraftsTableTable,
          ActiveWorkoutDraftRow
        >,
      ),
      ActiveWorkoutDraftRow,
      PrefetchHooks Function()
    >;

class $GainsDatabaseManager {
  final _$GainsDatabase _db;
  $GainsDatabaseManager(this._db);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$UserSettingsTableTableTableManager get userSettingsTable =>
      $$UserSettingsTableTableTableManager(_db, _db.userSettingsTable);
  $$RoutinesTableTableTableManager get routinesTable =>
      $$RoutinesTableTableTableManager(_db, _db.routinesTable);
  $$RoutineExercisesTableTableTableManager get routineExercisesTable =>
      $$RoutineExercisesTableTableTableManager(_db, _db.routineExercisesTable);
  $$WorkoutSessionsTableTableTableManager get workoutSessionsTable =>
      $$WorkoutSessionsTableTableTableManager(_db, _db.workoutSessionsTable);
  $$WorkoutSessionExercisesTableTableTableManager
  get workoutSessionExercisesTable =>
      $$WorkoutSessionExercisesTableTableTableManager(
        _db,
        _db.workoutSessionExercisesTable,
      );
  $$BodyWeightEntriesTableTableTableManager get bodyWeightEntriesTable =>
      $$BodyWeightEntriesTableTableTableManager(
        _db,
        _db.bodyWeightEntriesTable,
      );
  $$ActiveWorkoutDraftsTableTableTableManager get activeWorkoutDraftsTable =>
      $$ActiveWorkoutDraftsTableTableTableManager(
        _db,
        _db.activeWorkoutDraftsTable,
      );
}
