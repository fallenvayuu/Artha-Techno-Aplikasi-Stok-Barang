// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 2, maxTextLength: 80),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pinHashMeta =
      const VerificationMeta('pinHash');
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
      'pin_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, role, pinHash, isActive, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(Insertable<User> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('pin_hash')) {
      context.handle(_pinHashMeta,
          pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta));
    } else if (isInserting) {
      context.missing(_pinHashMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      pinHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pin_hash'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final int id;
  final String name;
  final String role;
  final String pinHash;
  final bool isActive;
  final DateTime createdAt;
  const User(
      {required this.id,
      required this.name,
      required this.role,
      required this.pinHash,
      required this.isActive,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['role'] = Variable<String>(role);
    map['pin_hash'] = Variable<String>(pinHash);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      name: Value(name),
      role: Value(role),
      pinHash: Value(pinHash),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
    );
  }

  factory User.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      role: serializer.fromJson<String>(json['role']),
      pinHash: serializer.fromJson<String>(json['pinHash']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'role': serializer.toJson<String>(role),
      'pinHash': serializer.toJson<String>(pinHash),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  User copyWith(
          {int? id,
          String? name,
          String? role,
          String? pinHash,
          bool? isActive,
          DateTime? createdAt}) =>
      User(
        id: id ?? this.id,
        name: name ?? this.name,
        role: role ?? this.role,
        pinHash: pinHash ?? this.pinHash,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
      );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      role: data.role.present ? data.role.value : this.role,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('pinHash: $pinHash, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, role, pinHash, isActive, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.name == this.name &&
          other.role == this.role &&
          other.pinHash == this.pinHash &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> role;
  final Value<String> pinHash;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.role = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  UsersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String role,
    required String pinHash,
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : name = Value(name),
        role = Value(role),
        pinHash = Value(pinHash);
  static Insertable<User> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? role,
    Expression<String>? pinHash,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (role != null) 'role': role,
      if (pinHash != null) 'pin_hash': pinHash,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  UsersCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? role,
      Value<String>? pinHash,
      Value<bool>? isActive,
      Value<DateTime>? createdAt}) {
    return UsersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      pinHash: pinHash ?? this.pinHash,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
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
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('pinHash: $pinHash, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ServiceOrdersTable extends ServiceOrders
    with TableInfo<$ServiceOrdersTable, ServiceOrder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceOrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _syncUuidMeta =
      const VerificationMeta('syncUuid');
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
      'sync_uuid', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 4, maxTextLength: 80),
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _serviceCodeMeta =
      const VerificationMeta('serviceCode');
  @override
  late final GeneratedColumn<String> serviceCode = GeneratedColumn<String>(
      'service_code', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 40),
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _customerNameMeta =
      const VerificationMeta('customerName');
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
      'customer_name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 120),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _customerPhoneMeta =
      const VerificationMeta('customerPhone');
  @override
  late final GeneratedColumn<String> customerPhone = GeneratedColumn<String>(
      'customer_phone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _deviceTypeMeta =
      const VerificationMeta('deviceType');
  @override
  late final GeneratedColumn<String> deviceType = GeneratedColumn<String>(
      'device_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _brandModelMeta =
      const VerificationMeta('brandModel');
  @override
  late final GeneratedColumn<String> brandModel = GeneratedColumn<String>(
      'brand_model', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 160),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _serialNumberMeta =
      const VerificationMeta('serialNumber');
  @override
  late final GeneratedColumn<String> serialNumber = GeneratedColumn<String>(
      'serial_number', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _accessoriesMeta =
      const VerificationMeta('accessories');
  @override
  late final GeneratedColumn<String> accessories = GeneratedColumn<String>(
      'accessories', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _physicalConditionMeta =
      const VerificationMeta('physicalCondition');
  @override
  late final GeneratedColumn<String> physicalCondition =
      GeneratedColumn<String>('physical_condition', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant(''));
  static const VerificationMeta _complaintMeta =
      const VerificationMeta('complaint');
  @override
  late final GeneratedColumn<String> complaint = GeneratedColumn<String>(
      'complaint', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _diagnosisMeta =
      const VerificationMeta('diagnosis');
  @override
  late final GeneratedColumn<String> diagnosis = GeneratedColumn<String>(
      'diagnosis', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _repairActionMeta =
      const VerificationMeta('repairAction');
  @override
  late final GeneratedColumn<String> repairAction = GeneratedColumn<String>(
      'repair_action', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('diterima'));
  static const VerificationMeta _cancelReasonMeta =
      const VerificationMeta('cancelReason');
  @override
  late final GeneratedColumn<String> cancelReason = GeneratedColumn<String>(
      'cancel_reason', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _cancelNoteMeta =
      const VerificationMeta('cancelNote');
  @override
  late final GeneratedColumn<String> cancelNote = GeneratedColumn<String>(
      'cancel_note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _estimatedCostMeta =
      const VerificationMeta('estimatedCost');
  @override
  late final GeneratedColumn<int> estimatedCost = GeneratedColumn<int>(
      'estimated_cost', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _finalCostMeta =
      const VerificationMeta('finalCost');
  @override
  late final GeneratedColumn<int> finalCost = GeneratedColumn<int>(
      'final_cost', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _internalCostMeta =
      const VerificationMeta('internalCost');
  @override
  late final GeneratedColumn<int> internalCost = GeneratedColumn<int>(
      'internal_cost', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _paymentMethodMeta =
      const VerificationMeta('paymentMethod');
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
      'payment_method', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _technicianNameMeta =
      const VerificationMeta('technicianName');
  @override
  late final GeneratedColumn<String> technicianName = GeneratedColumn<String>(
      'technician_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _receivedByNameMeta =
      const VerificationMeta('receivedByName');
  @override
  late final GeneratedColumn<String> receivedByName = GeneratedColumn<String>(
      'received_by_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _pickedUpByMeta =
      const VerificationMeta('pickedUpBy');
  @override
  late final GeneratedColumn<String> pickedUpBy = GeneratedColumn<String>(
      'picked_up_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _receivedAtMeta =
      const VerificationMeta('receivedAt');
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
      'received_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _checkStartedAtMeta =
      const VerificationMeta('checkStartedAt');
  @override
  late final GeneratedColumn<DateTime> checkStartedAt =
      GeneratedColumn<DateTime>('check_started_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _checkAlarmAtMeta =
      const VerificationMeta('checkAlarmAt');
  @override
  late final GeneratedColumn<DateTime> checkAlarmAt = GeneratedColumn<DateTime>(
      'check_alarm_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _checkFollowupAtMeta =
      const VerificationMeta('checkFollowupAt');
  @override
  late final GeneratedColumn<DateTime> checkFollowupAt =
      GeneratedColumn<DateTime>('check_followup_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _workStartedAtMeta =
      const VerificationMeta('workStartedAt');
  @override
  late final GeneratedColumn<DateTime> workStartedAt =
      GeneratedColumn<DateTime>('work_started_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _workDeadlineAtMeta =
      const VerificationMeta('workDeadlineAt');
  @override
  late final GeneratedColumn<DateTime> workDeadlineAt =
      GeneratedColumn<DateTime>('work_deadline_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
      'completed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _pickupDeadlineAtMeta =
      const VerificationMeta('pickupDeadlineAt');
  @override
  late final GeneratedColumn<DateTime> pickupDeadlineAt =
      GeneratedColumn<DateTime>('pickup_deadline_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _pickedUpAtMeta =
      const VerificationMeta('pickedUpAt');
  @override
  late final GeneratedColumn<DateTime> pickedUpAt = GeneratedColumn<DateTime>(
      'picked_up_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _cancelledAtMeta =
      const VerificationMeta('cancelledAt');
  @override
  late final GeneratedColumn<DateTime> cancelledAt = GeneratedColumn<DateTime>(
      'cancelled_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        syncUuid,
        serviceCode,
        customerName,
        customerPhone,
        deviceType,
        brandModel,
        serialNumber,
        accessories,
        physicalCondition,
        complaint,
        diagnosis,
        repairAction,
        status,
        cancelReason,
        cancelNote,
        estimatedCost,
        finalCost,
        internalCost,
        paymentMethod,
        technicianName,
        receivedByName,
        pickedUpBy,
        notes,
        receivedAt,
        checkStartedAt,
        checkAlarmAt,
        checkFollowupAt,
        workStartedAt,
        workDeadlineAt,
        completedAt,
        pickupDeadlineAt,
        pickedUpAt,
        cancelledAt,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_orders';
  @override
  VerificationContext validateIntegrity(Insertable<ServiceOrder> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(_syncUuidMeta,
          syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta));
    } else if (isInserting) {
      context.missing(_syncUuidMeta);
    }
    if (data.containsKey('service_code')) {
      context.handle(
          _serviceCodeMeta,
          serviceCode.isAcceptableOrUnknown(
              data['service_code']!, _serviceCodeMeta));
    } else if (isInserting) {
      context.missing(_serviceCodeMeta);
    }
    if (data.containsKey('customer_name')) {
      context.handle(
          _customerNameMeta,
          customerName.isAcceptableOrUnknown(
              data['customer_name']!, _customerNameMeta));
    } else if (isInserting) {
      context.missing(_customerNameMeta);
    }
    if (data.containsKey('customer_phone')) {
      context.handle(
          _customerPhoneMeta,
          customerPhone.isAcceptableOrUnknown(
              data['customer_phone']!, _customerPhoneMeta));
    }
    if (data.containsKey('device_type')) {
      context.handle(
          _deviceTypeMeta,
          deviceType.isAcceptableOrUnknown(
              data['device_type']!, _deviceTypeMeta));
    } else if (isInserting) {
      context.missing(_deviceTypeMeta);
    }
    if (data.containsKey('brand_model')) {
      context.handle(
          _brandModelMeta,
          brandModel.isAcceptableOrUnknown(
              data['brand_model']!, _brandModelMeta));
    } else if (isInserting) {
      context.missing(_brandModelMeta);
    }
    if (data.containsKey('serial_number')) {
      context.handle(
          _serialNumberMeta,
          serialNumber.isAcceptableOrUnknown(
              data['serial_number']!, _serialNumberMeta));
    }
    if (data.containsKey('accessories')) {
      context.handle(
          _accessoriesMeta,
          accessories.isAcceptableOrUnknown(
              data['accessories']!, _accessoriesMeta));
    }
    if (data.containsKey('physical_condition')) {
      context.handle(
          _physicalConditionMeta,
          physicalCondition.isAcceptableOrUnknown(
              data['physical_condition']!, _physicalConditionMeta));
    }
    if (data.containsKey('complaint')) {
      context.handle(_complaintMeta,
          complaint.isAcceptableOrUnknown(data['complaint']!, _complaintMeta));
    } else if (isInserting) {
      context.missing(_complaintMeta);
    }
    if (data.containsKey('diagnosis')) {
      context.handle(_diagnosisMeta,
          diagnosis.isAcceptableOrUnknown(data['diagnosis']!, _diagnosisMeta));
    }
    if (data.containsKey('repair_action')) {
      context.handle(
          _repairActionMeta,
          repairAction.isAcceptableOrUnknown(
              data['repair_action']!, _repairActionMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('cancel_reason')) {
      context.handle(
          _cancelReasonMeta,
          cancelReason.isAcceptableOrUnknown(
              data['cancel_reason']!, _cancelReasonMeta));
    }
    if (data.containsKey('cancel_note')) {
      context.handle(
          _cancelNoteMeta,
          cancelNote.isAcceptableOrUnknown(
              data['cancel_note']!, _cancelNoteMeta));
    }
    if (data.containsKey('estimated_cost')) {
      context.handle(
          _estimatedCostMeta,
          estimatedCost.isAcceptableOrUnknown(
              data['estimated_cost']!, _estimatedCostMeta));
    }
    if (data.containsKey('final_cost')) {
      context.handle(_finalCostMeta,
          finalCost.isAcceptableOrUnknown(data['final_cost']!, _finalCostMeta));
    }
    if (data.containsKey('internal_cost')) {
      context.handle(
          _internalCostMeta,
          internalCost.isAcceptableOrUnknown(
              data['internal_cost']!, _internalCostMeta));
    }
    if (data.containsKey('payment_method')) {
      context.handle(
          _paymentMethodMeta,
          paymentMethod.isAcceptableOrUnknown(
              data['payment_method']!, _paymentMethodMeta));
    }
    if (data.containsKey('technician_name')) {
      context.handle(
          _technicianNameMeta,
          technicianName.isAcceptableOrUnknown(
              data['technician_name']!, _technicianNameMeta));
    }
    if (data.containsKey('received_by_name')) {
      context.handle(
          _receivedByNameMeta,
          receivedByName.isAcceptableOrUnknown(
              data['received_by_name']!, _receivedByNameMeta));
    }
    if (data.containsKey('picked_up_by')) {
      context.handle(
          _pickedUpByMeta,
          pickedUpBy.isAcceptableOrUnknown(
              data['picked_up_by']!, _pickedUpByMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('received_at')) {
      context.handle(
          _receivedAtMeta,
          receivedAt.isAcceptableOrUnknown(
              data['received_at']!, _receivedAtMeta));
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('check_started_at')) {
      context.handle(
          _checkStartedAtMeta,
          checkStartedAt.isAcceptableOrUnknown(
              data['check_started_at']!, _checkStartedAtMeta));
    }
    if (data.containsKey('check_alarm_at')) {
      context.handle(
          _checkAlarmAtMeta,
          checkAlarmAt.isAcceptableOrUnknown(
              data['check_alarm_at']!, _checkAlarmAtMeta));
    }
    if (data.containsKey('check_followup_at')) {
      context.handle(
          _checkFollowupAtMeta,
          checkFollowupAt.isAcceptableOrUnknown(
              data['check_followup_at']!, _checkFollowupAtMeta));
    }
    if (data.containsKey('work_started_at')) {
      context.handle(
          _workStartedAtMeta,
          workStartedAt.isAcceptableOrUnknown(
              data['work_started_at']!, _workStartedAtMeta));
    }
    if (data.containsKey('work_deadline_at')) {
      context.handle(
          _workDeadlineAtMeta,
          workDeadlineAt.isAcceptableOrUnknown(
              data['work_deadline_at']!, _workDeadlineAtMeta));
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('pickup_deadline_at')) {
      context.handle(
          _pickupDeadlineAtMeta,
          pickupDeadlineAt.isAcceptableOrUnknown(
              data['pickup_deadline_at']!, _pickupDeadlineAtMeta));
    }
    if (data.containsKey('picked_up_at')) {
      context.handle(
          _pickedUpAtMeta,
          pickedUpAt.isAcceptableOrUnknown(
              data['picked_up_at']!, _pickedUpAtMeta));
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(
          _cancelledAtMeta,
          cancelledAt.isAcceptableOrUnknown(
              data['cancelled_at']!, _cancelledAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServiceOrder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServiceOrder(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      syncUuid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_uuid'])!,
      serviceCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}service_code'])!,
      customerName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customer_name'])!,
      customerPhone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customer_phone'])!,
      deviceType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_type'])!,
      brandModel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}brand_model'])!,
      serialNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}serial_number'])!,
      accessories: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}accessories'])!,
      physicalCondition: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}physical_condition'])!,
      complaint: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}complaint'])!,
      diagnosis: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}diagnosis'])!,
      repairAction: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}repair_action'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      cancelReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cancel_reason'])!,
      cancelNote: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cancel_note'])!,
      estimatedCost: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}estimated_cost'])!,
      finalCost: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}final_cost'])!,
      internalCost: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}internal_cost'])!,
      paymentMethod: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_method'])!,
      technicianName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}technician_name'])!,
      receivedByName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}received_by_name'])!,
      pickedUpBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}picked_up_by'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      receivedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}received_at'])!,
      checkStartedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}check_started_at']),
      checkAlarmAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}check_alarm_at']),
      checkFollowupAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}check_followup_at']),
      workStartedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}work_started_at']),
      workDeadlineAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}work_deadline_at']),
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}completed_at']),
      pickupDeadlineAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}pickup_deadline_at']),
      pickedUpAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}picked_up_at']),
      cancelledAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}cancelled_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ServiceOrdersTable createAlias(String alias) {
    return $ServiceOrdersTable(attachedDatabase, alias);
  }
}

class ServiceOrder extends DataClass implements Insertable<ServiceOrder> {
  final int id;
  final String syncUuid;
  final String serviceCode;
  final String customerName;
  final String customerPhone;
  final String deviceType;
  final String brandModel;
  final String serialNumber;
  final String accessories;
  final String physicalCondition;
  final String complaint;
  final String diagnosis;
  final String repairAction;
  final String status;
  final String cancelReason;
  final String cancelNote;
  final int estimatedCost;
  final int finalCost;
  final int internalCost;
  final String paymentMethod;
  final String technicianName;
  final String receivedByName;
  final String pickedUpBy;
  final String notes;
  final DateTime receivedAt;
  final DateTime? checkStartedAt;
  final DateTime? checkAlarmAt;
  final DateTime? checkFollowupAt;
  final DateTime? workStartedAt;
  final DateTime? workDeadlineAt;
  final DateTime? completedAt;
  final DateTime? pickupDeadlineAt;
  final DateTime? pickedUpAt;
  final DateTime? cancelledAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ServiceOrder(
      {required this.id,
      required this.syncUuid,
      required this.serviceCode,
      required this.customerName,
      required this.customerPhone,
      required this.deviceType,
      required this.brandModel,
      required this.serialNumber,
      required this.accessories,
      required this.physicalCondition,
      required this.complaint,
      required this.diagnosis,
      required this.repairAction,
      required this.status,
      required this.cancelReason,
      required this.cancelNote,
      required this.estimatedCost,
      required this.finalCost,
      required this.internalCost,
      required this.paymentMethod,
      required this.technicianName,
      required this.receivedByName,
      required this.pickedUpBy,
      required this.notes,
      required this.receivedAt,
      this.checkStartedAt,
      this.checkAlarmAt,
      this.checkFollowupAt,
      this.workStartedAt,
      this.workDeadlineAt,
      this.completedAt,
      this.pickupDeadlineAt,
      this.pickedUpAt,
      this.cancelledAt,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sync_uuid'] = Variable<String>(syncUuid);
    map['service_code'] = Variable<String>(serviceCode);
    map['customer_name'] = Variable<String>(customerName);
    map['customer_phone'] = Variable<String>(customerPhone);
    map['device_type'] = Variable<String>(deviceType);
    map['brand_model'] = Variable<String>(brandModel);
    map['serial_number'] = Variable<String>(serialNumber);
    map['accessories'] = Variable<String>(accessories);
    map['physical_condition'] = Variable<String>(physicalCondition);
    map['complaint'] = Variable<String>(complaint);
    map['diagnosis'] = Variable<String>(diagnosis);
    map['repair_action'] = Variable<String>(repairAction);
    map['status'] = Variable<String>(status);
    map['cancel_reason'] = Variable<String>(cancelReason);
    map['cancel_note'] = Variable<String>(cancelNote);
    map['estimated_cost'] = Variable<int>(estimatedCost);
    map['final_cost'] = Variable<int>(finalCost);
    map['internal_cost'] = Variable<int>(internalCost);
    map['payment_method'] = Variable<String>(paymentMethod);
    map['technician_name'] = Variable<String>(technicianName);
    map['received_by_name'] = Variable<String>(receivedByName);
    map['picked_up_by'] = Variable<String>(pickedUpBy);
    map['notes'] = Variable<String>(notes);
    map['received_at'] = Variable<DateTime>(receivedAt);
    if (!nullToAbsent || checkStartedAt != null) {
      map['check_started_at'] = Variable<DateTime>(checkStartedAt);
    }
    if (!nullToAbsent || checkAlarmAt != null) {
      map['check_alarm_at'] = Variable<DateTime>(checkAlarmAt);
    }
    if (!nullToAbsent || checkFollowupAt != null) {
      map['check_followup_at'] = Variable<DateTime>(checkFollowupAt);
    }
    if (!nullToAbsent || workStartedAt != null) {
      map['work_started_at'] = Variable<DateTime>(workStartedAt);
    }
    if (!nullToAbsent || workDeadlineAt != null) {
      map['work_deadline_at'] = Variable<DateTime>(workDeadlineAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || pickupDeadlineAt != null) {
      map['pickup_deadline_at'] = Variable<DateTime>(pickupDeadlineAt);
    }
    if (!nullToAbsent || pickedUpAt != null) {
      map['picked_up_at'] = Variable<DateTime>(pickedUpAt);
    }
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ServiceOrdersCompanion toCompanion(bool nullToAbsent) {
    return ServiceOrdersCompanion(
      id: Value(id),
      syncUuid: Value(syncUuid),
      serviceCode: Value(serviceCode),
      customerName: Value(customerName),
      customerPhone: Value(customerPhone),
      deviceType: Value(deviceType),
      brandModel: Value(brandModel),
      serialNumber: Value(serialNumber),
      accessories: Value(accessories),
      physicalCondition: Value(physicalCondition),
      complaint: Value(complaint),
      diagnosis: Value(diagnosis),
      repairAction: Value(repairAction),
      status: Value(status),
      cancelReason: Value(cancelReason),
      cancelNote: Value(cancelNote),
      estimatedCost: Value(estimatedCost),
      finalCost: Value(finalCost),
      internalCost: Value(internalCost),
      paymentMethod: Value(paymentMethod),
      technicianName: Value(technicianName),
      receivedByName: Value(receivedByName),
      pickedUpBy: Value(pickedUpBy),
      notes: Value(notes),
      receivedAt: Value(receivedAt),
      checkStartedAt: checkStartedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkStartedAt),
      checkAlarmAt: checkAlarmAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkAlarmAt),
      checkFollowupAt: checkFollowupAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkFollowupAt),
      workStartedAt: workStartedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(workStartedAt),
      workDeadlineAt: workDeadlineAt == null && nullToAbsent
          ? const Value.absent()
          : Value(workDeadlineAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      pickupDeadlineAt: pickupDeadlineAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pickupDeadlineAt),
      pickedUpAt: pickedUpAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pickedUpAt),
      cancelledAt: cancelledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelledAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ServiceOrder.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServiceOrder(
      id: serializer.fromJson<int>(json['id']),
      syncUuid: serializer.fromJson<String>(json['syncUuid']),
      serviceCode: serializer.fromJson<String>(json['serviceCode']),
      customerName: serializer.fromJson<String>(json['customerName']),
      customerPhone: serializer.fromJson<String>(json['customerPhone']),
      deviceType: serializer.fromJson<String>(json['deviceType']),
      brandModel: serializer.fromJson<String>(json['brandModel']),
      serialNumber: serializer.fromJson<String>(json['serialNumber']),
      accessories: serializer.fromJson<String>(json['accessories']),
      physicalCondition: serializer.fromJson<String>(json['physicalCondition']),
      complaint: serializer.fromJson<String>(json['complaint']),
      diagnosis: serializer.fromJson<String>(json['diagnosis']),
      repairAction: serializer.fromJson<String>(json['repairAction']),
      status: serializer.fromJson<String>(json['status']),
      cancelReason: serializer.fromJson<String>(json['cancelReason']),
      cancelNote: serializer.fromJson<String>(json['cancelNote']),
      estimatedCost: serializer.fromJson<int>(json['estimatedCost']),
      finalCost: serializer.fromJson<int>(json['finalCost']),
      internalCost: serializer.fromJson<int>(json['internalCost']),
      paymentMethod: serializer.fromJson<String>(json['paymentMethod']),
      technicianName: serializer.fromJson<String>(json['technicianName']),
      receivedByName: serializer.fromJson<String>(json['receivedByName']),
      pickedUpBy: serializer.fromJson<String>(json['pickedUpBy']),
      notes: serializer.fromJson<String>(json['notes']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      checkStartedAt: serializer.fromJson<DateTime?>(json['checkStartedAt']),
      checkAlarmAt: serializer.fromJson<DateTime?>(json['checkAlarmAt']),
      checkFollowupAt: serializer.fromJson<DateTime?>(json['checkFollowupAt']),
      workStartedAt: serializer.fromJson<DateTime?>(json['workStartedAt']),
      workDeadlineAt: serializer.fromJson<DateTime?>(json['workDeadlineAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      pickupDeadlineAt:
          serializer.fromJson<DateTime?>(json['pickupDeadlineAt']),
      pickedUpAt: serializer.fromJson<DateTime?>(json['pickedUpAt']),
      cancelledAt: serializer.fromJson<DateTime?>(json['cancelledAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncUuid': serializer.toJson<String>(syncUuid),
      'serviceCode': serializer.toJson<String>(serviceCode),
      'customerName': serializer.toJson<String>(customerName),
      'customerPhone': serializer.toJson<String>(customerPhone),
      'deviceType': serializer.toJson<String>(deviceType),
      'brandModel': serializer.toJson<String>(brandModel),
      'serialNumber': serializer.toJson<String>(serialNumber),
      'accessories': serializer.toJson<String>(accessories),
      'physicalCondition': serializer.toJson<String>(physicalCondition),
      'complaint': serializer.toJson<String>(complaint),
      'diagnosis': serializer.toJson<String>(diagnosis),
      'repairAction': serializer.toJson<String>(repairAction),
      'status': serializer.toJson<String>(status),
      'cancelReason': serializer.toJson<String>(cancelReason),
      'cancelNote': serializer.toJson<String>(cancelNote),
      'estimatedCost': serializer.toJson<int>(estimatedCost),
      'finalCost': serializer.toJson<int>(finalCost),
      'internalCost': serializer.toJson<int>(internalCost),
      'paymentMethod': serializer.toJson<String>(paymentMethod),
      'technicianName': serializer.toJson<String>(technicianName),
      'receivedByName': serializer.toJson<String>(receivedByName),
      'pickedUpBy': serializer.toJson<String>(pickedUpBy),
      'notes': serializer.toJson<String>(notes),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'checkStartedAt': serializer.toJson<DateTime?>(checkStartedAt),
      'checkAlarmAt': serializer.toJson<DateTime?>(checkAlarmAt),
      'checkFollowupAt': serializer.toJson<DateTime?>(checkFollowupAt),
      'workStartedAt': serializer.toJson<DateTime?>(workStartedAt),
      'workDeadlineAt': serializer.toJson<DateTime?>(workDeadlineAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'pickupDeadlineAt': serializer.toJson<DateTime?>(pickupDeadlineAt),
      'pickedUpAt': serializer.toJson<DateTime?>(pickedUpAt),
      'cancelledAt': serializer.toJson<DateTime?>(cancelledAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ServiceOrder copyWith(
          {int? id,
          String? syncUuid,
          String? serviceCode,
          String? customerName,
          String? customerPhone,
          String? deviceType,
          String? brandModel,
          String? serialNumber,
          String? accessories,
          String? physicalCondition,
          String? complaint,
          String? diagnosis,
          String? repairAction,
          String? status,
          String? cancelReason,
          String? cancelNote,
          int? estimatedCost,
          int? finalCost,
          int? internalCost,
          String? paymentMethod,
          String? technicianName,
          String? receivedByName,
          String? pickedUpBy,
          String? notes,
          DateTime? receivedAt,
          Value<DateTime?> checkStartedAt = const Value.absent(),
          Value<DateTime?> checkAlarmAt = const Value.absent(),
          Value<DateTime?> checkFollowupAt = const Value.absent(),
          Value<DateTime?> workStartedAt = const Value.absent(),
          Value<DateTime?> workDeadlineAt = const Value.absent(),
          Value<DateTime?> completedAt = const Value.absent(),
          Value<DateTime?> pickupDeadlineAt = const Value.absent(),
          Value<DateTime?> pickedUpAt = const Value.absent(),
          Value<DateTime?> cancelledAt = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      ServiceOrder(
        id: id ?? this.id,
        syncUuid: syncUuid ?? this.syncUuid,
        serviceCode: serviceCode ?? this.serviceCode,
        customerName: customerName ?? this.customerName,
        customerPhone: customerPhone ?? this.customerPhone,
        deviceType: deviceType ?? this.deviceType,
        brandModel: brandModel ?? this.brandModel,
        serialNumber: serialNumber ?? this.serialNumber,
        accessories: accessories ?? this.accessories,
        physicalCondition: physicalCondition ?? this.physicalCondition,
        complaint: complaint ?? this.complaint,
        diagnosis: diagnosis ?? this.diagnosis,
        repairAction: repairAction ?? this.repairAction,
        status: status ?? this.status,
        cancelReason: cancelReason ?? this.cancelReason,
        cancelNote: cancelNote ?? this.cancelNote,
        estimatedCost: estimatedCost ?? this.estimatedCost,
        finalCost: finalCost ?? this.finalCost,
        internalCost: internalCost ?? this.internalCost,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        technicianName: technicianName ?? this.technicianName,
        receivedByName: receivedByName ?? this.receivedByName,
        pickedUpBy: pickedUpBy ?? this.pickedUpBy,
        notes: notes ?? this.notes,
        receivedAt: receivedAt ?? this.receivedAt,
        checkStartedAt:
            checkStartedAt.present ? checkStartedAt.value : this.checkStartedAt,
        checkAlarmAt:
            checkAlarmAt.present ? checkAlarmAt.value : this.checkAlarmAt,
        checkFollowupAt: checkFollowupAt.present
            ? checkFollowupAt.value
            : this.checkFollowupAt,
        workStartedAt:
            workStartedAt.present ? workStartedAt.value : this.workStartedAt,
        workDeadlineAt:
            workDeadlineAt.present ? workDeadlineAt.value : this.workDeadlineAt,
        completedAt: completedAt.present ? completedAt.value : this.completedAt,
        pickupDeadlineAt: pickupDeadlineAt.present
            ? pickupDeadlineAt.value
            : this.pickupDeadlineAt,
        pickedUpAt: pickedUpAt.present ? pickedUpAt.value : this.pickedUpAt,
        cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ServiceOrder copyWithCompanion(ServiceOrdersCompanion data) {
    return ServiceOrder(
      id: data.id.present ? data.id.value : this.id,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      serviceCode:
          data.serviceCode.present ? data.serviceCode.value : this.serviceCode,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      customerPhone: data.customerPhone.present
          ? data.customerPhone.value
          : this.customerPhone,
      deviceType:
          data.deviceType.present ? data.deviceType.value : this.deviceType,
      brandModel:
          data.brandModel.present ? data.brandModel.value : this.brandModel,
      serialNumber: data.serialNumber.present
          ? data.serialNumber.value
          : this.serialNumber,
      accessories:
          data.accessories.present ? data.accessories.value : this.accessories,
      physicalCondition: data.physicalCondition.present
          ? data.physicalCondition.value
          : this.physicalCondition,
      complaint: data.complaint.present ? data.complaint.value : this.complaint,
      diagnosis: data.diagnosis.present ? data.diagnosis.value : this.diagnosis,
      repairAction: data.repairAction.present
          ? data.repairAction.value
          : this.repairAction,
      status: data.status.present ? data.status.value : this.status,
      cancelReason: data.cancelReason.present
          ? data.cancelReason.value
          : this.cancelReason,
      cancelNote:
          data.cancelNote.present ? data.cancelNote.value : this.cancelNote,
      estimatedCost: data.estimatedCost.present
          ? data.estimatedCost.value
          : this.estimatedCost,
      finalCost: data.finalCost.present ? data.finalCost.value : this.finalCost,
      internalCost: data.internalCost.present
          ? data.internalCost.value
          : this.internalCost,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      technicianName: data.technicianName.present
          ? data.technicianName.value
          : this.technicianName,
      receivedByName: data.receivedByName.present
          ? data.receivedByName.value
          : this.receivedByName,
      pickedUpBy:
          data.pickedUpBy.present ? data.pickedUpBy.value : this.pickedUpBy,
      notes: data.notes.present ? data.notes.value : this.notes,
      receivedAt:
          data.receivedAt.present ? data.receivedAt.value : this.receivedAt,
      checkStartedAt: data.checkStartedAt.present
          ? data.checkStartedAt.value
          : this.checkStartedAt,
      checkAlarmAt: data.checkAlarmAt.present
          ? data.checkAlarmAt.value
          : this.checkAlarmAt,
      checkFollowupAt: data.checkFollowupAt.present
          ? data.checkFollowupAt.value
          : this.checkFollowupAt,
      workStartedAt: data.workStartedAt.present
          ? data.workStartedAt.value
          : this.workStartedAt,
      workDeadlineAt: data.workDeadlineAt.present
          ? data.workDeadlineAt.value
          : this.workDeadlineAt,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      pickupDeadlineAt: data.pickupDeadlineAt.present
          ? data.pickupDeadlineAt.value
          : this.pickupDeadlineAt,
      pickedUpAt:
          data.pickedUpAt.present ? data.pickedUpAt.value : this.pickedUpAt,
      cancelledAt:
          data.cancelledAt.present ? data.cancelledAt.value : this.cancelledAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServiceOrder(')
          ..write('id: $id, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('serviceCode: $serviceCode, ')
          ..write('customerName: $customerName, ')
          ..write('customerPhone: $customerPhone, ')
          ..write('deviceType: $deviceType, ')
          ..write('brandModel: $brandModel, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('accessories: $accessories, ')
          ..write('physicalCondition: $physicalCondition, ')
          ..write('complaint: $complaint, ')
          ..write('diagnosis: $diagnosis, ')
          ..write('repairAction: $repairAction, ')
          ..write('status: $status, ')
          ..write('cancelReason: $cancelReason, ')
          ..write('cancelNote: $cancelNote, ')
          ..write('estimatedCost: $estimatedCost, ')
          ..write('finalCost: $finalCost, ')
          ..write('internalCost: $internalCost, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('technicianName: $technicianName, ')
          ..write('receivedByName: $receivedByName, ')
          ..write('pickedUpBy: $pickedUpBy, ')
          ..write('notes: $notes, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('checkStartedAt: $checkStartedAt, ')
          ..write('checkAlarmAt: $checkAlarmAt, ')
          ..write('checkFollowupAt: $checkFollowupAt, ')
          ..write('workStartedAt: $workStartedAt, ')
          ..write('workDeadlineAt: $workDeadlineAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('pickupDeadlineAt: $pickupDeadlineAt, ')
          ..write('pickedUpAt: $pickedUpAt, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        syncUuid,
        serviceCode,
        customerName,
        customerPhone,
        deviceType,
        brandModel,
        serialNumber,
        accessories,
        physicalCondition,
        complaint,
        diagnosis,
        repairAction,
        status,
        cancelReason,
        cancelNote,
        estimatedCost,
        finalCost,
        internalCost,
        paymentMethod,
        technicianName,
        receivedByName,
        pickedUpBy,
        notes,
        receivedAt,
        checkStartedAt,
        checkAlarmAt,
        checkFollowupAt,
        workStartedAt,
        workDeadlineAt,
        completedAt,
        pickupDeadlineAt,
        pickedUpAt,
        cancelledAt,
        createdAt,
        updatedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServiceOrder &&
          other.id == this.id &&
          other.syncUuid == this.syncUuid &&
          other.serviceCode == this.serviceCode &&
          other.customerName == this.customerName &&
          other.customerPhone == this.customerPhone &&
          other.deviceType == this.deviceType &&
          other.brandModel == this.brandModel &&
          other.serialNumber == this.serialNumber &&
          other.accessories == this.accessories &&
          other.physicalCondition == this.physicalCondition &&
          other.complaint == this.complaint &&
          other.diagnosis == this.diagnosis &&
          other.repairAction == this.repairAction &&
          other.status == this.status &&
          other.cancelReason == this.cancelReason &&
          other.cancelNote == this.cancelNote &&
          other.estimatedCost == this.estimatedCost &&
          other.finalCost == this.finalCost &&
          other.internalCost == this.internalCost &&
          other.paymentMethod == this.paymentMethod &&
          other.technicianName == this.technicianName &&
          other.receivedByName == this.receivedByName &&
          other.pickedUpBy == this.pickedUpBy &&
          other.notes == this.notes &&
          other.receivedAt == this.receivedAt &&
          other.checkStartedAt == this.checkStartedAt &&
          other.checkAlarmAt == this.checkAlarmAt &&
          other.checkFollowupAt == this.checkFollowupAt &&
          other.workStartedAt == this.workStartedAt &&
          other.workDeadlineAt == this.workDeadlineAt &&
          other.completedAt == this.completedAt &&
          other.pickupDeadlineAt == this.pickupDeadlineAt &&
          other.pickedUpAt == this.pickedUpAt &&
          other.cancelledAt == this.cancelledAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ServiceOrdersCompanion extends UpdateCompanion<ServiceOrder> {
  final Value<int> id;
  final Value<String> syncUuid;
  final Value<String> serviceCode;
  final Value<String> customerName;
  final Value<String> customerPhone;
  final Value<String> deviceType;
  final Value<String> brandModel;
  final Value<String> serialNumber;
  final Value<String> accessories;
  final Value<String> physicalCondition;
  final Value<String> complaint;
  final Value<String> diagnosis;
  final Value<String> repairAction;
  final Value<String> status;
  final Value<String> cancelReason;
  final Value<String> cancelNote;
  final Value<int> estimatedCost;
  final Value<int> finalCost;
  final Value<int> internalCost;
  final Value<String> paymentMethod;
  final Value<String> technicianName;
  final Value<String> receivedByName;
  final Value<String> pickedUpBy;
  final Value<String> notes;
  final Value<DateTime> receivedAt;
  final Value<DateTime?> checkStartedAt;
  final Value<DateTime?> checkAlarmAt;
  final Value<DateTime?> checkFollowupAt;
  final Value<DateTime?> workStartedAt;
  final Value<DateTime?> workDeadlineAt;
  final Value<DateTime?> completedAt;
  final Value<DateTime?> pickupDeadlineAt;
  final Value<DateTime?> pickedUpAt;
  final Value<DateTime?> cancelledAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ServiceOrdersCompanion({
    this.id = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.serviceCode = const Value.absent(),
    this.customerName = const Value.absent(),
    this.customerPhone = const Value.absent(),
    this.deviceType = const Value.absent(),
    this.brandModel = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.accessories = const Value.absent(),
    this.physicalCondition = const Value.absent(),
    this.complaint = const Value.absent(),
    this.diagnosis = const Value.absent(),
    this.repairAction = const Value.absent(),
    this.status = const Value.absent(),
    this.cancelReason = const Value.absent(),
    this.cancelNote = const Value.absent(),
    this.estimatedCost = const Value.absent(),
    this.finalCost = const Value.absent(),
    this.internalCost = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.technicianName = const Value.absent(),
    this.receivedByName = const Value.absent(),
    this.pickedUpBy = const Value.absent(),
    this.notes = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.checkStartedAt = const Value.absent(),
    this.checkAlarmAt = const Value.absent(),
    this.checkFollowupAt = const Value.absent(),
    this.workStartedAt = const Value.absent(),
    this.workDeadlineAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.pickupDeadlineAt = const Value.absent(),
    this.pickedUpAt = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ServiceOrdersCompanion.insert({
    this.id = const Value.absent(),
    required String syncUuid,
    required String serviceCode,
    required String customerName,
    this.customerPhone = const Value.absent(),
    required String deviceType,
    required String brandModel,
    this.serialNumber = const Value.absent(),
    this.accessories = const Value.absent(),
    this.physicalCondition = const Value.absent(),
    required String complaint,
    this.diagnosis = const Value.absent(),
    this.repairAction = const Value.absent(),
    this.status = const Value.absent(),
    this.cancelReason = const Value.absent(),
    this.cancelNote = const Value.absent(),
    this.estimatedCost = const Value.absent(),
    this.finalCost = const Value.absent(),
    this.internalCost = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.technicianName = const Value.absent(),
    this.receivedByName = const Value.absent(),
    this.pickedUpBy = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime receivedAt,
    this.checkStartedAt = const Value.absent(),
    this.checkAlarmAt = const Value.absent(),
    this.checkFollowupAt = const Value.absent(),
    this.workStartedAt = const Value.absent(),
    this.workDeadlineAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.pickupDeadlineAt = const Value.absent(),
    this.pickedUpAt = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : syncUuid = Value(syncUuid),
        serviceCode = Value(serviceCode),
        customerName = Value(customerName),
        deviceType = Value(deviceType),
        brandModel = Value(brandModel),
        complaint = Value(complaint),
        receivedAt = Value(receivedAt);
  static Insertable<ServiceOrder> custom({
    Expression<int>? id,
    Expression<String>? syncUuid,
    Expression<String>? serviceCode,
    Expression<String>? customerName,
    Expression<String>? customerPhone,
    Expression<String>? deviceType,
    Expression<String>? brandModel,
    Expression<String>? serialNumber,
    Expression<String>? accessories,
    Expression<String>? physicalCondition,
    Expression<String>? complaint,
    Expression<String>? diagnosis,
    Expression<String>? repairAction,
    Expression<String>? status,
    Expression<String>? cancelReason,
    Expression<String>? cancelNote,
    Expression<int>? estimatedCost,
    Expression<int>? finalCost,
    Expression<int>? internalCost,
    Expression<String>? paymentMethod,
    Expression<String>? technicianName,
    Expression<String>? receivedByName,
    Expression<String>? pickedUpBy,
    Expression<String>? notes,
    Expression<DateTime>? receivedAt,
    Expression<DateTime>? checkStartedAt,
    Expression<DateTime>? checkAlarmAt,
    Expression<DateTime>? checkFollowupAt,
    Expression<DateTime>? workStartedAt,
    Expression<DateTime>? workDeadlineAt,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? pickupDeadlineAt,
    Expression<DateTime>? pickedUpAt,
    Expression<DateTime>? cancelledAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (serviceCode != null) 'service_code': serviceCode,
      if (customerName != null) 'customer_name': customerName,
      if (customerPhone != null) 'customer_phone': customerPhone,
      if (deviceType != null) 'device_type': deviceType,
      if (brandModel != null) 'brand_model': brandModel,
      if (serialNumber != null) 'serial_number': serialNumber,
      if (accessories != null) 'accessories': accessories,
      if (physicalCondition != null) 'physical_condition': physicalCondition,
      if (complaint != null) 'complaint': complaint,
      if (diagnosis != null) 'diagnosis': diagnosis,
      if (repairAction != null) 'repair_action': repairAction,
      if (status != null) 'status': status,
      if (cancelReason != null) 'cancel_reason': cancelReason,
      if (cancelNote != null) 'cancel_note': cancelNote,
      if (estimatedCost != null) 'estimated_cost': estimatedCost,
      if (finalCost != null) 'final_cost': finalCost,
      if (internalCost != null) 'internal_cost': internalCost,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (technicianName != null) 'technician_name': technicianName,
      if (receivedByName != null) 'received_by_name': receivedByName,
      if (pickedUpBy != null) 'picked_up_by': pickedUpBy,
      if (notes != null) 'notes': notes,
      if (receivedAt != null) 'received_at': receivedAt,
      if (checkStartedAt != null) 'check_started_at': checkStartedAt,
      if (checkAlarmAt != null) 'check_alarm_at': checkAlarmAt,
      if (checkFollowupAt != null) 'check_followup_at': checkFollowupAt,
      if (workStartedAt != null) 'work_started_at': workStartedAt,
      if (workDeadlineAt != null) 'work_deadline_at': workDeadlineAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (pickupDeadlineAt != null) 'pickup_deadline_at': pickupDeadlineAt,
      if (pickedUpAt != null) 'picked_up_at': pickedUpAt,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ServiceOrdersCompanion copyWith(
      {Value<int>? id,
      Value<String>? syncUuid,
      Value<String>? serviceCode,
      Value<String>? customerName,
      Value<String>? customerPhone,
      Value<String>? deviceType,
      Value<String>? brandModel,
      Value<String>? serialNumber,
      Value<String>? accessories,
      Value<String>? physicalCondition,
      Value<String>? complaint,
      Value<String>? diagnosis,
      Value<String>? repairAction,
      Value<String>? status,
      Value<String>? cancelReason,
      Value<String>? cancelNote,
      Value<int>? estimatedCost,
      Value<int>? finalCost,
      Value<int>? internalCost,
      Value<String>? paymentMethod,
      Value<String>? technicianName,
      Value<String>? receivedByName,
      Value<String>? pickedUpBy,
      Value<String>? notes,
      Value<DateTime>? receivedAt,
      Value<DateTime?>? checkStartedAt,
      Value<DateTime?>? checkAlarmAt,
      Value<DateTime?>? checkFollowupAt,
      Value<DateTime?>? workStartedAt,
      Value<DateTime?>? workDeadlineAt,
      Value<DateTime?>? completedAt,
      Value<DateTime?>? pickupDeadlineAt,
      Value<DateTime?>? pickedUpAt,
      Value<DateTime?>? cancelledAt,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return ServiceOrdersCompanion(
      id: id ?? this.id,
      syncUuid: syncUuid ?? this.syncUuid,
      serviceCode: serviceCode ?? this.serviceCode,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      deviceType: deviceType ?? this.deviceType,
      brandModel: brandModel ?? this.brandModel,
      serialNumber: serialNumber ?? this.serialNumber,
      accessories: accessories ?? this.accessories,
      physicalCondition: physicalCondition ?? this.physicalCondition,
      complaint: complaint ?? this.complaint,
      diagnosis: diagnosis ?? this.diagnosis,
      repairAction: repairAction ?? this.repairAction,
      status: status ?? this.status,
      cancelReason: cancelReason ?? this.cancelReason,
      cancelNote: cancelNote ?? this.cancelNote,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      finalCost: finalCost ?? this.finalCost,
      internalCost: internalCost ?? this.internalCost,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      technicianName: technicianName ?? this.technicianName,
      receivedByName: receivedByName ?? this.receivedByName,
      pickedUpBy: pickedUpBy ?? this.pickedUpBy,
      notes: notes ?? this.notes,
      receivedAt: receivedAt ?? this.receivedAt,
      checkStartedAt: checkStartedAt ?? this.checkStartedAt,
      checkAlarmAt: checkAlarmAt ?? this.checkAlarmAt,
      checkFollowupAt: checkFollowupAt ?? this.checkFollowupAt,
      workStartedAt: workStartedAt ?? this.workStartedAt,
      workDeadlineAt: workDeadlineAt ?? this.workDeadlineAt,
      completedAt: completedAt ?? this.completedAt,
      pickupDeadlineAt: pickupDeadlineAt ?? this.pickupDeadlineAt,
      pickedUpAt: pickedUpAt ?? this.pickedUpAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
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
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (serviceCode.present) {
      map['service_code'] = Variable<String>(serviceCode.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (customerPhone.present) {
      map['customer_phone'] = Variable<String>(customerPhone.value);
    }
    if (deviceType.present) {
      map['device_type'] = Variable<String>(deviceType.value);
    }
    if (brandModel.present) {
      map['brand_model'] = Variable<String>(brandModel.value);
    }
    if (serialNumber.present) {
      map['serial_number'] = Variable<String>(serialNumber.value);
    }
    if (accessories.present) {
      map['accessories'] = Variable<String>(accessories.value);
    }
    if (physicalCondition.present) {
      map['physical_condition'] = Variable<String>(physicalCondition.value);
    }
    if (complaint.present) {
      map['complaint'] = Variable<String>(complaint.value);
    }
    if (diagnosis.present) {
      map['diagnosis'] = Variable<String>(diagnosis.value);
    }
    if (repairAction.present) {
      map['repair_action'] = Variable<String>(repairAction.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (cancelReason.present) {
      map['cancel_reason'] = Variable<String>(cancelReason.value);
    }
    if (cancelNote.present) {
      map['cancel_note'] = Variable<String>(cancelNote.value);
    }
    if (estimatedCost.present) {
      map['estimated_cost'] = Variable<int>(estimatedCost.value);
    }
    if (finalCost.present) {
      map['final_cost'] = Variable<int>(finalCost.value);
    }
    if (internalCost.present) {
      map['internal_cost'] = Variable<int>(internalCost.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (technicianName.present) {
      map['technician_name'] = Variable<String>(technicianName.value);
    }
    if (receivedByName.present) {
      map['received_by_name'] = Variable<String>(receivedByName.value);
    }
    if (pickedUpBy.present) {
      map['picked_up_by'] = Variable<String>(pickedUpBy.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (checkStartedAt.present) {
      map['check_started_at'] = Variable<DateTime>(checkStartedAt.value);
    }
    if (checkAlarmAt.present) {
      map['check_alarm_at'] = Variable<DateTime>(checkAlarmAt.value);
    }
    if (checkFollowupAt.present) {
      map['check_followup_at'] = Variable<DateTime>(checkFollowupAt.value);
    }
    if (workStartedAt.present) {
      map['work_started_at'] = Variable<DateTime>(workStartedAt.value);
    }
    if (workDeadlineAt.present) {
      map['work_deadline_at'] = Variable<DateTime>(workDeadlineAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (pickupDeadlineAt.present) {
      map['pickup_deadline_at'] = Variable<DateTime>(pickupDeadlineAt.value);
    }
    if (pickedUpAt.present) {
      map['picked_up_at'] = Variable<DateTime>(pickedUpAt.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt.value);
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
    return (StringBuffer('ServiceOrdersCompanion(')
          ..write('id: $id, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('serviceCode: $serviceCode, ')
          ..write('customerName: $customerName, ')
          ..write('customerPhone: $customerPhone, ')
          ..write('deviceType: $deviceType, ')
          ..write('brandModel: $brandModel, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('accessories: $accessories, ')
          ..write('physicalCondition: $physicalCondition, ')
          ..write('complaint: $complaint, ')
          ..write('diagnosis: $diagnosis, ')
          ..write('repairAction: $repairAction, ')
          ..write('status: $status, ')
          ..write('cancelReason: $cancelReason, ')
          ..write('cancelNote: $cancelNote, ')
          ..write('estimatedCost: $estimatedCost, ')
          ..write('finalCost: $finalCost, ')
          ..write('internalCost: $internalCost, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('technicianName: $technicianName, ')
          ..write('receivedByName: $receivedByName, ')
          ..write('pickedUpBy: $pickedUpBy, ')
          ..write('notes: $notes, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('checkStartedAt: $checkStartedAt, ')
          ..write('checkAlarmAt: $checkAlarmAt, ')
          ..write('checkFollowupAt: $checkFollowupAt, ')
          ..write('workStartedAt: $workStartedAt, ')
          ..write('workDeadlineAt: $workDeadlineAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('pickupDeadlineAt: $pickupDeadlineAt, ')
          ..write('pickedUpAt: $pickedUpAt, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ServiceLogsTable extends ServiceLogs
    with TableInfo<$ServiceLogsTable, ServiceLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _syncUuidMeta =
      const VerificationMeta('syncUuid');
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
      'sync_uuid', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 4, maxTextLength: 80),
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _serviceOrderUuidMeta =
      const VerificationMeta('serviceOrderUuid');
  @override
  late final GeneratedColumn<String> serviceOrderUuid = GeneratedColumn<String>(
      'service_order_uuid', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 4, maxTextLength: 80),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _serviceCodeMeta =
      const VerificationMeta('serviceCode');
  @override
  late final GeneratedColumn<String> serviceCode = GeneratedColumn<String>(
      'service_code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _fromStatusMeta =
      const VerificationMeta('fromStatus');
  @override
  late final GeneratedColumn<String> fromStatus = GeneratedColumn<String>(
      'from_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _toStatusMeta =
      const VerificationMeta('toStatus');
  @override
  late final GeneratedColumn<String> toStatus = GeneratedColumn<String>(
      'to_status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actorNameMeta =
      const VerificationMeta('actorName');
  @override
  late final GeneratedColumn<String> actorName = GeneratedColumn<String>(
      'actor_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _actorRoleMeta =
      const VerificationMeta('actorRole');
  @override
  late final GeneratedColumn<String> actorRole = GeneratedColumn<String>(
      'actor_role', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        syncUuid,
        serviceOrderUuid,
        serviceCode,
        fromStatus,
        toStatus,
        actorName,
        actorRole,
        note,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_logs';
  @override
  VerificationContext validateIntegrity(Insertable<ServiceLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(_syncUuidMeta,
          syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta));
    } else if (isInserting) {
      context.missing(_syncUuidMeta);
    }
    if (data.containsKey('service_order_uuid')) {
      context.handle(
          _serviceOrderUuidMeta,
          serviceOrderUuid.isAcceptableOrUnknown(
              data['service_order_uuid']!, _serviceOrderUuidMeta));
    } else if (isInserting) {
      context.missing(_serviceOrderUuidMeta);
    }
    if (data.containsKey('service_code')) {
      context.handle(
          _serviceCodeMeta,
          serviceCode.isAcceptableOrUnknown(
              data['service_code']!, _serviceCodeMeta));
    }
    if (data.containsKey('from_status')) {
      context.handle(
          _fromStatusMeta,
          fromStatus.isAcceptableOrUnknown(
              data['from_status']!, _fromStatusMeta));
    }
    if (data.containsKey('to_status')) {
      context.handle(_toStatusMeta,
          toStatus.isAcceptableOrUnknown(data['to_status']!, _toStatusMeta));
    } else if (isInserting) {
      context.missing(_toStatusMeta);
    }
    if (data.containsKey('actor_name')) {
      context.handle(_actorNameMeta,
          actorName.isAcceptableOrUnknown(data['actor_name']!, _actorNameMeta));
    }
    if (data.containsKey('actor_role')) {
      context.handle(_actorRoleMeta,
          actorRole.isAcceptableOrUnknown(data['actor_role']!, _actorRoleMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServiceLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServiceLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      syncUuid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_uuid'])!,
      serviceOrderUuid: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}service_order_uuid'])!,
      serviceCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}service_code'])!,
      fromStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}from_status'])!,
      toStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}to_status'])!,
      actorName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}actor_name'])!,
      actorRole: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}actor_role'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ServiceLogsTable createAlias(String alias) {
    return $ServiceLogsTable(attachedDatabase, alias);
  }
}

class ServiceLog extends DataClass implements Insertable<ServiceLog> {
  final int id;
  final String syncUuid;
  final String serviceOrderUuid;
  final String serviceCode;
  final String fromStatus;
  final String toStatus;
  final String actorName;
  final String actorRole;
  final String note;
  final DateTime createdAt;
  const ServiceLog(
      {required this.id,
      required this.syncUuid,
      required this.serviceOrderUuid,
      required this.serviceCode,
      required this.fromStatus,
      required this.toStatus,
      required this.actorName,
      required this.actorRole,
      required this.note,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sync_uuid'] = Variable<String>(syncUuid);
    map['service_order_uuid'] = Variable<String>(serviceOrderUuid);
    map['service_code'] = Variable<String>(serviceCode);
    map['from_status'] = Variable<String>(fromStatus);
    map['to_status'] = Variable<String>(toStatus);
    map['actor_name'] = Variable<String>(actorName);
    map['actor_role'] = Variable<String>(actorRole);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ServiceLogsCompanion toCompanion(bool nullToAbsent) {
    return ServiceLogsCompanion(
      id: Value(id),
      syncUuid: Value(syncUuid),
      serviceOrderUuid: Value(serviceOrderUuid),
      serviceCode: Value(serviceCode),
      fromStatus: Value(fromStatus),
      toStatus: Value(toStatus),
      actorName: Value(actorName),
      actorRole: Value(actorRole),
      note: Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory ServiceLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServiceLog(
      id: serializer.fromJson<int>(json['id']),
      syncUuid: serializer.fromJson<String>(json['syncUuid']),
      serviceOrderUuid: serializer.fromJson<String>(json['serviceOrderUuid']),
      serviceCode: serializer.fromJson<String>(json['serviceCode']),
      fromStatus: serializer.fromJson<String>(json['fromStatus']),
      toStatus: serializer.fromJson<String>(json['toStatus']),
      actorName: serializer.fromJson<String>(json['actorName']),
      actorRole: serializer.fromJson<String>(json['actorRole']),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncUuid': serializer.toJson<String>(syncUuid),
      'serviceOrderUuid': serializer.toJson<String>(serviceOrderUuid),
      'serviceCode': serializer.toJson<String>(serviceCode),
      'fromStatus': serializer.toJson<String>(fromStatus),
      'toStatus': serializer.toJson<String>(toStatus),
      'actorName': serializer.toJson<String>(actorName),
      'actorRole': serializer.toJson<String>(actorRole),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ServiceLog copyWith(
          {int? id,
          String? syncUuid,
          String? serviceOrderUuid,
          String? serviceCode,
          String? fromStatus,
          String? toStatus,
          String? actorName,
          String? actorRole,
          String? note,
          DateTime? createdAt}) =>
      ServiceLog(
        id: id ?? this.id,
        syncUuid: syncUuid ?? this.syncUuid,
        serviceOrderUuid: serviceOrderUuid ?? this.serviceOrderUuid,
        serviceCode: serviceCode ?? this.serviceCode,
        fromStatus: fromStatus ?? this.fromStatus,
        toStatus: toStatus ?? this.toStatus,
        actorName: actorName ?? this.actorName,
        actorRole: actorRole ?? this.actorRole,
        note: note ?? this.note,
        createdAt: createdAt ?? this.createdAt,
      );
  ServiceLog copyWithCompanion(ServiceLogsCompanion data) {
    return ServiceLog(
      id: data.id.present ? data.id.value : this.id,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      serviceOrderUuid: data.serviceOrderUuid.present
          ? data.serviceOrderUuid.value
          : this.serviceOrderUuid,
      serviceCode:
          data.serviceCode.present ? data.serviceCode.value : this.serviceCode,
      fromStatus:
          data.fromStatus.present ? data.fromStatus.value : this.fromStatus,
      toStatus: data.toStatus.present ? data.toStatus.value : this.toStatus,
      actorName: data.actorName.present ? data.actorName.value : this.actorName,
      actorRole: data.actorRole.present ? data.actorRole.value : this.actorRole,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServiceLog(')
          ..write('id: $id, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('serviceOrderUuid: $serviceOrderUuid, ')
          ..write('serviceCode: $serviceCode, ')
          ..write('fromStatus: $fromStatus, ')
          ..write('toStatus: $toStatus, ')
          ..write('actorName: $actorName, ')
          ..write('actorRole: $actorRole, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, syncUuid, serviceOrderUuid, serviceCode,
      fromStatus, toStatus, actorName, actorRole, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServiceLog &&
          other.id == this.id &&
          other.syncUuid == this.syncUuid &&
          other.serviceOrderUuid == this.serviceOrderUuid &&
          other.serviceCode == this.serviceCode &&
          other.fromStatus == this.fromStatus &&
          other.toStatus == this.toStatus &&
          other.actorName == this.actorName &&
          other.actorRole == this.actorRole &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class ServiceLogsCompanion extends UpdateCompanion<ServiceLog> {
  final Value<int> id;
  final Value<String> syncUuid;
  final Value<String> serviceOrderUuid;
  final Value<String> serviceCode;
  final Value<String> fromStatus;
  final Value<String> toStatus;
  final Value<String> actorName;
  final Value<String> actorRole;
  final Value<String> note;
  final Value<DateTime> createdAt;
  const ServiceLogsCompanion({
    this.id = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.serviceOrderUuid = const Value.absent(),
    this.serviceCode = const Value.absent(),
    this.fromStatus = const Value.absent(),
    this.toStatus = const Value.absent(),
    this.actorName = const Value.absent(),
    this.actorRole = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ServiceLogsCompanion.insert({
    this.id = const Value.absent(),
    required String syncUuid,
    required String serviceOrderUuid,
    this.serviceCode = const Value.absent(),
    this.fromStatus = const Value.absent(),
    required String toStatus,
    this.actorName = const Value.absent(),
    this.actorRole = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : syncUuid = Value(syncUuid),
        serviceOrderUuid = Value(serviceOrderUuid),
        toStatus = Value(toStatus);
  static Insertable<ServiceLog> custom({
    Expression<int>? id,
    Expression<String>? syncUuid,
    Expression<String>? serviceOrderUuid,
    Expression<String>? serviceCode,
    Expression<String>? fromStatus,
    Expression<String>? toStatus,
    Expression<String>? actorName,
    Expression<String>? actorRole,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (serviceOrderUuid != null) 'service_order_uuid': serviceOrderUuid,
      if (serviceCode != null) 'service_code': serviceCode,
      if (fromStatus != null) 'from_status': fromStatus,
      if (toStatus != null) 'to_status': toStatus,
      if (actorName != null) 'actor_name': actorName,
      if (actorRole != null) 'actor_role': actorRole,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ServiceLogsCompanion copyWith(
      {Value<int>? id,
      Value<String>? syncUuid,
      Value<String>? serviceOrderUuid,
      Value<String>? serviceCode,
      Value<String>? fromStatus,
      Value<String>? toStatus,
      Value<String>? actorName,
      Value<String>? actorRole,
      Value<String>? note,
      Value<DateTime>? createdAt}) {
    return ServiceLogsCompanion(
      id: id ?? this.id,
      syncUuid: syncUuid ?? this.syncUuid,
      serviceOrderUuid: serviceOrderUuid ?? this.serviceOrderUuid,
      serviceCode: serviceCode ?? this.serviceCode,
      fromStatus: fromStatus ?? this.fromStatus,
      toStatus: toStatus ?? this.toStatus,
      actorName: actorName ?? this.actorName,
      actorRole: actorRole ?? this.actorRole,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (serviceOrderUuid.present) {
      map['service_order_uuid'] = Variable<String>(serviceOrderUuid.value);
    }
    if (serviceCode.present) {
      map['service_code'] = Variable<String>(serviceCode.value);
    }
    if (fromStatus.present) {
      map['from_status'] = Variable<String>(fromStatus.value);
    }
    if (toStatus.present) {
      map['to_status'] = Variable<String>(toStatus.value);
    }
    if (actorName.present) {
      map['actor_name'] = Variable<String>(actorName.value);
    }
    if (actorRole.present) {
      map['actor_role'] = Variable<String>(actorRole.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServiceLogsCompanion(')
          ..write('id: $id, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('serviceOrderUuid: $serviceOrderUuid, ')
          ..write('serviceCode: $serviceCode, ')
          ..write('fromStatus: $fromStatus, ')
          ..write('toStatus: $toStatus, ')
          ..write('actorName: $actorName, ')
          ..write('actorRole: $actorRole, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $ServiceOrdersTable serviceOrders = $ServiceOrdersTable(this);
  late final $ServiceLogsTable serviceLogs = $ServiceLogsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [users, serviceOrders, serviceLogs];
}

typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  Value<int> id,
  required String name,
  required String role,
  required String pinHash,
  Value<bool> isActive,
  Value<DateTime> createdAt,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> role,
  Value<String> pinHash,
  Value<bool> isActive,
  Value<DateTime> createdAt,
});

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pinHash => $composableBuilder(
      column: $table.pinHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pinHash => $composableBuilder(
      column: $table.pinHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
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

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UsersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UsersTable,
    User,
    $$UsersTableFilterComposer,
    $$UsersTableOrderingComposer,
    $$UsersTableAnnotationComposer,
    $$UsersTableCreateCompanionBuilder,
    $$UsersTableUpdateCompanionBuilder,
    (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
    User,
    PrefetchHooks Function()> {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> pinHash = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              UsersCompanion(
            id: id,
            name: name,
            role: role,
            pinHash: pinHash,
            isActive: isActive,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String role,
            required String pinHash,
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              UsersCompanion.insert(
            id: id,
            name: name,
            role: role,
            pinHash: pinHash,
            isActive: isActive,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$UsersTable, User>(table),
                    BaseReferences<_$AppDatabase, $UsersTable, User>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UsersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UsersTable,
    User,
    $$UsersTableFilterComposer,
    $$UsersTableOrderingComposer,
    $$UsersTableAnnotationComposer,
    $$UsersTableCreateCompanionBuilder,
    $$UsersTableUpdateCompanionBuilder,
    (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
    User,
    PrefetchHooks Function()>;
typedef $$ServiceOrdersTableCreateCompanionBuilder = ServiceOrdersCompanion
    Function({
  Value<int> id,
  required String syncUuid,
  required String serviceCode,
  required String customerName,
  Value<String> customerPhone,
  required String deviceType,
  required String brandModel,
  Value<String> serialNumber,
  Value<String> accessories,
  Value<String> physicalCondition,
  required String complaint,
  Value<String> diagnosis,
  Value<String> repairAction,
  Value<String> status,
  Value<String> cancelReason,
  Value<String> cancelNote,
  Value<int> estimatedCost,
  Value<int> finalCost,
  Value<int> internalCost,
  Value<String> paymentMethod,
  Value<String> technicianName,
  Value<String> receivedByName,
  Value<String> pickedUpBy,
  Value<String> notes,
  required DateTime receivedAt,
  Value<DateTime?> checkStartedAt,
  Value<DateTime?> checkAlarmAt,
  Value<DateTime?> checkFollowupAt,
  Value<DateTime?> workStartedAt,
  Value<DateTime?> workDeadlineAt,
  Value<DateTime?> completedAt,
  Value<DateTime?> pickupDeadlineAt,
  Value<DateTime?> pickedUpAt,
  Value<DateTime?> cancelledAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$ServiceOrdersTableUpdateCompanionBuilder = ServiceOrdersCompanion
    Function({
  Value<int> id,
  Value<String> syncUuid,
  Value<String> serviceCode,
  Value<String> customerName,
  Value<String> customerPhone,
  Value<String> deviceType,
  Value<String> brandModel,
  Value<String> serialNumber,
  Value<String> accessories,
  Value<String> physicalCondition,
  Value<String> complaint,
  Value<String> diagnosis,
  Value<String> repairAction,
  Value<String> status,
  Value<String> cancelReason,
  Value<String> cancelNote,
  Value<int> estimatedCost,
  Value<int> finalCost,
  Value<int> internalCost,
  Value<String> paymentMethod,
  Value<String> technicianName,
  Value<String> receivedByName,
  Value<String> pickedUpBy,
  Value<String> notes,
  Value<DateTime> receivedAt,
  Value<DateTime?> checkStartedAt,
  Value<DateTime?> checkAlarmAt,
  Value<DateTime?> checkFollowupAt,
  Value<DateTime?> workStartedAt,
  Value<DateTime?> workDeadlineAt,
  Value<DateTime?> completedAt,
  Value<DateTime?> pickupDeadlineAt,
  Value<DateTime?> pickedUpAt,
  Value<DateTime?> cancelledAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$ServiceOrdersTableFilterComposer
    extends Composer<_$AppDatabase, $ServiceOrdersTable> {
  $$ServiceOrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncUuid => $composableBuilder(
      column: $table.syncUuid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serviceCode => $composableBuilder(
      column: $table.serviceCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerName => $composableBuilder(
      column: $table.customerName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerPhone => $composableBuilder(
      column: $table.customerPhone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceType => $composableBuilder(
      column: $table.deviceType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get brandModel => $composableBuilder(
      column: $table.brandModel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serialNumber => $composableBuilder(
      column: $table.serialNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accessories => $composableBuilder(
      column: $table.accessories, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get physicalCondition => $composableBuilder(
      column: $table.physicalCondition,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get complaint => $composableBuilder(
      column: $table.complaint, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get diagnosis => $composableBuilder(
      column: $table.diagnosis, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repairAction => $composableBuilder(
      column: $table.repairAction, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cancelReason => $composableBuilder(
      column: $table.cancelReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cancelNote => $composableBuilder(
      column: $table.cancelNote, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get estimatedCost => $composableBuilder(
      column: $table.estimatedCost, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get finalCost => $composableBuilder(
      column: $table.finalCost, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get internalCost => $composableBuilder(
      column: $table.internalCost, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get technicianName => $composableBuilder(
      column: $table.technicianName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get receivedByName => $composableBuilder(
      column: $table.receivedByName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pickedUpBy => $composableBuilder(
      column: $table.pickedUpBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
      column: $table.receivedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get checkStartedAt => $composableBuilder(
      column: $table.checkStartedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get checkAlarmAt => $composableBuilder(
      column: $table.checkAlarmAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get checkFollowupAt => $composableBuilder(
      column: $table.checkFollowupAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get workStartedAt => $composableBuilder(
      column: $table.workStartedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get workDeadlineAt => $composableBuilder(
      column: $table.workDeadlineAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get pickupDeadlineAt => $composableBuilder(
      column: $table.pickupDeadlineAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get pickedUpAt => $composableBuilder(
      column: $table.pickedUpAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get cancelledAt => $composableBuilder(
      column: $table.cancelledAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ServiceOrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $ServiceOrdersTable> {
  $$ServiceOrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncUuid => $composableBuilder(
      column: $table.syncUuid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serviceCode => $composableBuilder(
      column: $table.serviceCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerName => $composableBuilder(
      column: $table.customerName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerPhone => $composableBuilder(
      column: $table.customerPhone,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceType => $composableBuilder(
      column: $table.deviceType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get brandModel => $composableBuilder(
      column: $table.brandModel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serialNumber => $composableBuilder(
      column: $table.serialNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accessories => $composableBuilder(
      column: $table.accessories, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get physicalCondition => $composableBuilder(
      column: $table.physicalCondition,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get complaint => $composableBuilder(
      column: $table.complaint, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get diagnosis => $composableBuilder(
      column: $table.diagnosis, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repairAction => $composableBuilder(
      column: $table.repairAction,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cancelReason => $composableBuilder(
      column: $table.cancelReason,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cancelNote => $composableBuilder(
      column: $table.cancelNote, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get estimatedCost => $composableBuilder(
      column: $table.estimatedCost,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get finalCost => $composableBuilder(
      column: $table.finalCost, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get internalCost => $composableBuilder(
      column: $table.internalCost,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get technicianName => $composableBuilder(
      column: $table.technicianName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get receivedByName => $composableBuilder(
      column: $table.receivedByName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pickedUpBy => $composableBuilder(
      column: $table.pickedUpBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
      column: $table.receivedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get checkStartedAt => $composableBuilder(
      column: $table.checkStartedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get checkAlarmAt => $composableBuilder(
      column: $table.checkAlarmAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get checkFollowupAt => $composableBuilder(
      column: $table.checkFollowupAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get workStartedAt => $composableBuilder(
      column: $table.workStartedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get workDeadlineAt => $composableBuilder(
      column: $table.workDeadlineAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get pickupDeadlineAt => $composableBuilder(
      column: $table.pickupDeadlineAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get pickedUpAt => $composableBuilder(
      column: $table.pickedUpAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get cancelledAt => $composableBuilder(
      column: $table.cancelledAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ServiceOrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServiceOrdersTable> {
  $$ServiceOrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<String> get serviceCode => $composableBuilder(
      column: $table.serviceCode, builder: (column) => column);

  GeneratedColumn<String> get customerName => $composableBuilder(
      column: $table.customerName, builder: (column) => column);

  GeneratedColumn<String> get customerPhone => $composableBuilder(
      column: $table.customerPhone, builder: (column) => column);

  GeneratedColumn<String> get deviceType => $composableBuilder(
      column: $table.deviceType, builder: (column) => column);

  GeneratedColumn<String> get brandModel => $composableBuilder(
      column: $table.brandModel, builder: (column) => column);

  GeneratedColumn<String> get serialNumber => $composableBuilder(
      column: $table.serialNumber, builder: (column) => column);

  GeneratedColumn<String> get accessories => $composableBuilder(
      column: $table.accessories, builder: (column) => column);

  GeneratedColumn<String> get physicalCondition => $composableBuilder(
      column: $table.physicalCondition, builder: (column) => column);

  GeneratedColumn<String> get complaint =>
      $composableBuilder(column: $table.complaint, builder: (column) => column);

  GeneratedColumn<String> get diagnosis =>
      $composableBuilder(column: $table.diagnosis, builder: (column) => column);

  GeneratedColumn<String> get repairAction => $composableBuilder(
      column: $table.repairAction, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get cancelReason => $composableBuilder(
      column: $table.cancelReason, builder: (column) => column);

  GeneratedColumn<String> get cancelNote => $composableBuilder(
      column: $table.cancelNote, builder: (column) => column);

  GeneratedColumn<int> get estimatedCost => $composableBuilder(
      column: $table.estimatedCost, builder: (column) => column);

  GeneratedColumn<int> get finalCost =>
      $composableBuilder(column: $table.finalCost, builder: (column) => column);

  GeneratedColumn<int> get internalCost => $composableBuilder(
      column: $table.internalCost, builder: (column) => column);

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod, builder: (column) => column);

  GeneratedColumn<String> get technicianName => $composableBuilder(
      column: $table.technicianName, builder: (column) => column);

  GeneratedColumn<String> get receivedByName => $composableBuilder(
      column: $table.receivedByName, builder: (column) => column);

  GeneratedColumn<String> get pickedUpBy => $composableBuilder(
      column: $table.pickedUpBy, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
      column: $table.receivedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get checkStartedAt => $composableBuilder(
      column: $table.checkStartedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get checkAlarmAt => $composableBuilder(
      column: $table.checkAlarmAt, builder: (column) => column);

  GeneratedColumn<DateTime> get checkFollowupAt => $composableBuilder(
      column: $table.checkFollowupAt, builder: (column) => column);

  GeneratedColumn<DateTime> get workStartedAt => $composableBuilder(
      column: $table.workStartedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get workDeadlineAt => $composableBuilder(
      column: $table.workDeadlineAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get pickupDeadlineAt => $composableBuilder(
      column: $table.pickupDeadlineAt, builder: (column) => column);

  GeneratedColumn<DateTime> get pickedUpAt => $composableBuilder(
      column: $table.pickedUpAt, builder: (column) => column);

  GeneratedColumn<DateTime> get cancelledAt => $composableBuilder(
      column: $table.cancelledAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ServiceOrdersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ServiceOrdersTable,
    ServiceOrder,
    $$ServiceOrdersTableFilterComposer,
    $$ServiceOrdersTableOrderingComposer,
    $$ServiceOrdersTableAnnotationComposer,
    $$ServiceOrdersTableCreateCompanionBuilder,
    $$ServiceOrdersTableUpdateCompanionBuilder,
    (
      ServiceOrder,
      BaseReferences<_$AppDatabase, $ServiceOrdersTable, ServiceOrder>
    ),
    ServiceOrder,
    PrefetchHooks Function()> {
  $$ServiceOrdersTableTableManager(_$AppDatabase db, $ServiceOrdersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServiceOrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServiceOrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServiceOrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> syncUuid = const Value.absent(),
            Value<String> serviceCode = const Value.absent(),
            Value<String> customerName = const Value.absent(),
            Value<String> customerPhone = const Value.absent(),
            Value<String> deviceType = const Value.absent(),
            Value<String> brandModel = const Value.absent(),
            Value<String> serialNumber = const Value.absent(),
            Value<String> accessories = const Value.absent(),
            Value<String> physicalCondition = const Value.absent(),
            Value<String> complaint = const Value.absent(),
            Value<String> diagnosis = const Value.absent(),
            Value<String> repairAction = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> cancelReason = const Value.absent(),
            Value<String> cancelNote = const Value.absent(),
            Value<int> estimatedCost = const Value.absent(),
            Value<int> finalCost = const Value.absent(),
            Value<int> internalCost = const Value.absent(),
            Value<String> paymentMethod = const Value.absent(),
            Value<String> technicianName = const Value.absent(),
            Value<String> receivedByName = const Value.absent(),
            Value<String> pickedUpBy = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<DateTime> receivedAt = const Value.absent(),
            Value<DateTime?> checkStartedAt = const Value.absent(),
            Value<DateTime?> checkAlarmAt = const Value.absent(),
            Value<DateTime?> checkFollowupAt = const Value.absent(),
            Value<DateTime?> workStartedAt = const Value.absent(),
            Value<DateTime?> workDeadlineAt = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<DateTime?> pickupDeadlineAt = const Value.absent(),
            Value<DateTime?> pickedUpAt = const Value.absent(),
            Value<DateTime?> cancelledAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ServiceOrdersCompanion(
            id: id,
            syncUuid: syncUuid,
            serviceCode: serviceCode,
            customerName: customerName,
            customerPhone: customerPhone,
            deviceType: deviceType,
            brandModel: brandModel,
            serialNumber: serialNumber,
            accessories: accessories,
            physicalCondition: physicalCondition,
            complaint: complaint,
            diagnosis: diagnosis,
            repairAction: repairAction,
            status: status,
            cancelReason: cancelReason,
            cancelNote: cancelNote,
            estimatedCost: estimatedCost,
            finalCost: finalCost,
            internalCost: internalCost,
            paymentMethod: paymentMethod,
            technicianName: technicianName,
            receivedByName: receivedByName,
            pickedUpBy: pickedUpBy,
            notes: notes,
            receivedAt: receivedAt,
            checkStartedAt: checkStartedAt,
            checkAlarmAt: checkAlarmAt,
            checkFollowupAt: checkFollowupAt,
            workStartedAt: workStartedAt,
            workDeadlineAt: workDeadlineAt,
            completedAt: completedAt,
            pickupDeadlineAt: pickupDeadlineAt,
            pickedUpAt: pickedUpAt,
            cancelledAt: cancelledAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String syncUuid,
            required String serviceCode,
            required String customerName,
            Value<String> customerPhone = const Value.absent(),
            required String deviceType,
            required String brandModel,
            Value<String> serialNumber = const Value.absent(),
            Value<String> accessories = const Value.absent(),
            Value<String> physicalCondition = const Value.absent(),
            required String complaint,
            Value<String> diagnosis = const Value.absent(),
            Value<String> repairAction = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> cancelReason = const Value.absent(),
            Value<String> cancelNote = const Value.absent(),
            Value<int> estimatedCost = const Value.absent(),
            Value<int> finalCost = const Value.absent(),
            Value<int> internalCost = const Value.absent(),
            Value<String> paymentMethod = const Value.absent(),
            Value<String> technicianName = const Value.absent(),
            Value<String> receivedByName = const Value.absent(),
            Value<String> pickedUpBy = const Value.absent(),
            Value<String> notes = const Value.absent(),
            required DateTime receivedAt,
            Value<DateTime?> checkStartedAt = const Value.absent(),
            Value<DateTime?> checkAlarmAt = const Value.absent(),
            Value<DateTime?> checkFollowupAt = const Value.absent(),
            Value<DateTime?> workStartedAt = const Value.absent(),
            Value<DateTime?> workDeadlineAt = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<DateTime?> pickupDeadlineAt = const Value.absent(),
            Value<DateTime?> pickedUpAt = const Value.absent(),
            Value<DateTime?> cancelledAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ServiceOrdersCompanion.insert(
            id: id,
            syncUuid: syncUuid,
            serviceCode: serviceCode,
            customerName: customerName,
            customerPhone: customerPhone,
            deviceType: deviceType,
            brandModel: brandModel,
            serialNumber: serialNumber,
            accessories: accessories,
            physicalCondition: physicalCondition,
            complaint: complaint,
            diagnosis: diagnosis,
            repairAction: repairAction,
            status: status,
            cancelReason: cancelReason,
            cancelNote: cancelNote,
            estimatedCost: estimatedCost,
            finalCost: finalCost,
            internalCost: internalCost,
            paymentMethod: paymentMethod,
            technicianName: technicianName,
            receivedByName: receivedByName,
            pickedUpBy: pickedUpBy,
            notes: notes,
            receivedAt: receivedAt,
            checkStartedAt: checkStartedAt,
            checkAlarmAt: checkAlarmAt,
            checkFollowupAt: checkFollowupAt,
            workStartedAt: workStartedAt,
            workDeadlineAt: workDeadlineAt,
            completedAt: completedAt,
            pickupDeadlineAt: pickupDeadlineAt,
            pickedUpAt: pickedUpAt,
            cancelledAt: cancelledAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ServiceOrdersTable, ServiceOrder>(table),
                    BaseReferences<_$AppDatabase, $ServiceOrdersTable,
                        ServiceOrder>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ServiceOrdersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ServiceOrdersTable,
    ServiceOrder,
    $$ServiceOrdersTableFilterComposer,
    $$ServiceOrdersTableOrderingComposer,
    $$ServiceOrdersTableAnnotationComposer,
    $$ServiceOrdersTableCreateCompanionBuilder,
    $$ServiceOrdersTableUpdateCompanionBuilder,
    (
      ServiceOrder,
      BaseReferences<_$AppDatabase, $ServiceOrdersTable, ServiceOrder>
    ),
    ServiceOrder,
    PrefetchHooks Function()>;
typedef $$ServiceLogsTableCreateCompanionBuilder = ServiceLogsCompanion
    Function({
  Value<int> id,
  required String syncUuid,
  required String serviceOrderUuid,
  Value<String> serviceCode,
  Value<String> fromStatus,
  required String toStatus,
  Value<String> actorName,
  Value<String> actorRole,
  Value<String> note,
  Value<DateTime> createdAt,
});
typedef $$ServiceLogsTableUpdateCompanionBuilder = ServiceLogsCompanion
    Function({
  Value<int> id,
  Value<String> syncUuid,
  Value<String> serviceOrderUuid,
  Value<String> serviceCode,
  Value<String> fromStatus,
  Value<String> toStatus,
  Value<String> actorName,
  Value<String> actorRole,
  Value<String> note,
  Value<DateTime> createdAt,
});

class $$ServiceLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ServiceLogsTable> {
  $$ServiceLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncUuid => $composableBuilder(
      column: $table.syncUuid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serviceOrderUuid => $composableBuilder(
      column: $table.serviceOrderUuid,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serviceCode => $composableBuilder(
      column: $table.serviceCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fromStatus => $composableBuilder(
      column: $table.fromStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toStatus => $composableBuilder(
      column: $table.toStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actorName => $composableBuilder(
      column: $table.actorName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actorRole => $composableBuilder(
      column: $table.actorRole, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$ServiceLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ServiceLogsTable> {
  $$ServiceLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncUuid => $composableBuilder(
      column: $table.syncUuid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serviceOrderUuid => $composableBuilder(
      column: $table.serviceOrderUuid,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serviceCode => $composableBuilder(
      column: $table.serviceCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fromStatus => $composableBuilder(
      column: $table.fromStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toStatus => $composableBuilder(
      column: $table.toStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actorName => $composableBuilder(
      column: $table.actorName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actorRole => $composableBuilder(
      column: $table.actorRole, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$ServiceLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServiceLogsTable> {
  $$ServiceLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<String> get serviceOrderUuid => $composableBuilder(
      column: $table.serviceOrderUuid, builder: (column) => column);

  GeneratedColumn<String> get serviceCode => $composableBuilder(
      column: $table.serviceCode, builder: (column) => column);

  GeneratedColumn<String> get fromStatus => $composableBuilder(
      column: $table.fromStatus, builder: (column) => column);

  GeneratedColumn<String> get toStatus =>
      $composableBuilder(column: $table.toStatus, builder: (column) => column);

  GeneratedColumn<String> get actorName =>
      $composableBuilder(column: $table.actorName, builder: (column) => column);

  GeneratedColumn<String> get actorRole =>
      $composableBuilder(column: $table.actorRole, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ServiceLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ServiceLogsTable,
    ServiceLog,
    $$ServiceLogsTableFilterComposer,
    $$ServiceLogsTableOrderingComposer,
    $$ServiceLogsTableAnnotationComposer,
    $$ServiceLogsTableCreateCompanionBuilder,
    $$ServiceLogsTableUpdateCompanionBuilder,
    (ServiceLog, BaseReferences<_$AppDatabase, $ServiceLogsTable, ServiceLog>),
    ServiceLog,
    PrefetchHooks Function()> {
  $$ServiceLogsTableTableManager(_$AppDatabase db, $ServiceLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServiceLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServiceLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServiceLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> syncUuid = const Value.absent(),
            Value<String> serviceOrderUuid = const Value.absent(),
            Value<String> serviceCode = const Value.absent(),
            Value<String> fromStatus = const Value.absent(),
            Value<String> toStatus = const Value.absent(),
            Value<String> actorName = const Value.absent(),
            Value<String> actorRole = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ServiceLogsCompanion(
            id: id,
            syncUuid: syncUuid,
            serviceOrderUuid: serviceOrderUuid,
            serviceCode: serviceCode,
            fromStatus: fromStatus,
            toStatus: toStatus,
            actorName: actorName,
            actorRole: actorRole,
            note: note,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String syncUuid,
            required String serviceOrderUuid,
            Value<String> serviceCode = const Value.absent(),
            Value<String> fromStatus = const Value.absent(),
            required String toStatus,
            Value<String> actorName = const Value.absent(),
            Value<String> actorRole = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ServiceLogsCompanion.insert(
            id: id,
            syncUuid: syncUuid,
            serviceOrderUuid: serviceOrderUuid,
            serviceCode: serviceCode,
            fromStatus: fromStatus,
            toStatus: toStatus,
            actorName: actorName,
            actorRole: actorRole,
            note: note,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ServiceLogsTable, ServiceLog>(table),
                    BaseReferences<_$AppDatabase, $ServiceLogsTable,
                        ServiceLog>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ServiceLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ServiceLogsTable,
    ServiceLog,
    $$ServiceLogsTableFilterComposer,
    $$ServiceLogsTableOrderingComposer,
    $$ServiceLogsTableAnnotationComposer,
    $$ServiceLogsTableCreateCompanionBuilder,
    $$ServiceLogsTableUpdateCompanionBuilder,
    (ServiceLog, BaseReferences<_$AppDatabase, $ServiceLogsTable, ServiceLog>),
    ServiceLog,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$ServiceOrdersTableTableManager get serviceOrders =>
      $$ServiceOrdersTableTableManager(_db, _db.serviceOrders);
  $$ServiceLogsTableTableManager get serviceLogs =>
      $$ServiceLogsTableTableManager(_db, _db.serviceLogs);
}
