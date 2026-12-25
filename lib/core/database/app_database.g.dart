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

class $ItemsTable extends Items with TableInfo<$ItemsTable, Item> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _barcodeMeta =
      const VerificationMeta('barcode');
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
      'barcode', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 150),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
      'brand', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _modelTypeMeta =
      const VerificationMeta('modelType');
  @override
  late final GeneratedColumn<String> modelType = GeneratedColumn<String>(
      'model_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _specProcessorMeta =
      const VerificationMeta('specProcessor');
  @override
  late final GeneratedColumn<String> specProcessor = GeneratedColumn<String>(
      'spec_processor', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _specRamMeta =
      const VerificationMeta('specRam');
  @override
  late final GeneratedColumn<String> specRam = GeneratedColumn<String>(
      'spec_ram', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _specStorageMeta =
      const VerificationMeta('specStorage');
  @override
  late final GeneratedColumn<String> specStorage = GeneratedColumn<String>(
      'spec_storage', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _specOtherMeta =
      const VerificationMeta('specOther');
  @override
  late final GeneratedColumn<String> specOther = GeneratedColumn<String>(
      'spec_other', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _conditionMeta =
      const VerificationMeta('condition');
  @override
  late final GeneratedColumn<String> condition = GeneratedColumn<String>(
      'condition', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entryDateMeta =
      const VerificationMeta('entryDate');
  @override
  late final GeneratedColumn<DateTime> entryDate = GeneratedColumn<DateTime>(
      'entry_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _expiryDateMeta =
      const VerificationMeta('expiryDate');
  @override
  late final GeneratedColumn<DateTime> expiryDate = GeneratedColumn<DateTime>(
      'expiry_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _purchasePriceMeta =
      const VerificationMeta('purchasePrice');
  @override
  late final GeneratedColumn<int> purchasePrice = GeneratedColumn<int>(
      'purchase_price', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _salePriceMeta =
      const VerificationMeta('salePrice');
  @override
  late final GeneratedColumn<int> salePrice = GeneratedColumn<int>(
      'sale_price', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _stockMeta = const VerificationMeta('stock');
  @override
  late final GeneratedColumn<int> stock = GeneratedColumn<int>(
      'stock', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _minStockMeta =
      const VerificationMeta('minStock');
  @override
  late final GeneratedColumn<int> minStock = GeneratedColumn<int>(
      'min_stock', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _supplierMeta =
      const VerificationMeta('supplier');
  @override
  late final GeneratedColumn<String> supplier = GeneratedColumn<String>(
      'supplier', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _rackLocationMeta =
      const VerificationMeta('rackLocation');
  @override
  late final GeneratedColumn<String> rackLocation = GeneratedColumn<String>(
      'rack_location', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _photoPathMeta =
      const VerificationMeta('photoPath');
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
      'photo_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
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
        barcode,
        name,
        category,
        brand,
        modelType,
        specProcessor,
        specRam,
        specStorage,
        specOther,
        condition,
        entryDate,
        expiryDate,
        purchasePrice,
        salePrice,
        stock,
        minStock,
        supplier,
        rackLocation,
        photoPath,
        notes,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(Insertable<Item> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('barcode')) {
      context.handle(_barcodeMeta,
          barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta));
    } else if (isInserting) {
      context.missing(_barcodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
          _brandMeta, brand.isAcceptableOrUnknown(data['brand']!, _brandMeta));
    }
    if (data.containsKey('model_type')) {
      context.handle(_modelTypeMeta,
          modelType.isAcceptableOrUnknown(data['model_type']!, _modelTypeMeta));
    }
    if (data.containsKey('spec_processor')) {
      context.handle(
          _specProcessorMeta,
          specProcessor.isAcceptableOrUnknown(
              data['spec_processor']!, _specProcessorMeta));
    }
    if (data.containsKey('spec_ram')) {
      context.handle(_specRamMeta,
          specRam.isAcceptableOrUnknown(data['spec_ram']!, _specRamMeta));
    }
    if (data.containsKey('spec_storage')) {
      context.handle(
          _specStorageMeta,
          specStorage.isAcceptableOrUnknown(
              data['spec_storage']!, _specStorageMeta));
    }
    if (data.containsKey('spec_other')) {
      context.handle(_specOtherMeta,
          specOther.isAcceptableOrUnknown(data['spec_other']!, _specOtherMeta));
    }
    if (data.containsKey('condition')) {
      context.handle(_conditionMeta,
          condition.isAcceptableOrUnknown(data['condition']!, _conditionMeta));
    } else if (isInserting) {
      context.missing(_conditionMeta);
    }
    if (data.containsKey('entry_date')) {
      context.handle(_entryDateMeta,
          entryDate.isAcceptableOrUnknown(data['entry_date']!, _entryDateMeta));
    } else if (isInserting) {
      context.missing(_entryDateMeta);
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
          _expiryDateMeta,
          expiryDate.isAcceptableOrUnknown(
              data['expiry_date']!, _expiryDateMeta));
    }
    if (data.containsKey('purchase_price')) {
      context.handle(
          _purchasePriceMeta,
          purchasePrice.isAcceptableOrUnknown(
              data['purchase_price']!, _purchasePriceMeta));
    }
    if (data.containsKey('sale_price')) {
      context.handle(_salePriceMeta,
          salePrice.isAcceptableOrUnknown(data['sale_price']!, _salePriceMeta));
    }
    if (data.containsKey('stock')) {
      context.handle(
          _stockMeta, stock.isAcceptableOrUnknown(data['stock']!, _stockMeta));
    }
    if (data.containsKey('min_stock')) {
      context.handle(_minStockMeta,
          minStock.isAcceptableOrUnknown(data['min_stock']!, _minStockMeta));
    }
    if (data.containsKey('supplier')) {
      context.handle(_supplierMeta,
          supplier.isAcceptableOrUnknown(data['supplier']!, _supplierMeta));
    }
    if (data.containsKey('rack_location')) {
      context.handle(
          _rackLocationMeta,
          rackLocation.isAcceptableOrUnknown(
              data['rack_location']!, _rackLocationMeta));
    }
    if (data.containsKey('photo_path')) {
      context.handle(_photoPathMeta,
          photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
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
  Item map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Item(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      barcode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}barcode'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      brand: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}brand'])!,
      modelType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}model_type'])!,
      specProcessor: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}spec_processor'])!,
      specRam: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}spec_ram'])!,
      specStorage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}spec_storage'])!,
      specOther: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}spec_other'])!,
      condition: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}condition'])!,
      entryDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}entry_date'])!,
      expiryDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}expiry_date']),
      purchasePrice: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}purchase_price'])!,
      salePrice: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sale_price'])!,
      stock: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}stock'])!,
      minStock: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}min_stock'])!,
      supplier: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}supplier'])!,
      rackLocation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}rack_location'])!,
      photoPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}photo_path']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }
}

class Item extends DataClass implements Insertable<Item> {
  final int id;
  final String barcode;
  final String name;
  final String category;
  final String brand;
  final String modelType;
  final String specProcessor;
  final String specRam;
  final String specStorage;
  final String specOther;
  final String condition;
  final DateTime entryDate;
  final DateTime? expiryDate;
  final int purchasePrice;
  final int salePrice;
  final int stock;
  final int minStock;
  final String supplier;
  final String rackLocation;
  final String? photoPath;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Item(
      {required this.id,
      required this.barcode,
      required this.name,
      required this.category,
      required this.brand,
      required this.modelType,
      required this.specProcessor,
      required this.specRam,
      required this.specStorage,
      required this.specOther,
      required this.condition,
      required this.entryDate,
      this.expiryDate,
      required this.purchasePrice,
      required this.salePrice,
      required this.stock,
      required this.minStock,
      required this.supplier,
      required this.rackLocation,
      this.photoPath,
      required this.notes,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['barcode'] = Variable<String>(barcode);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['brand'] = Variable<String>(brand);
    map['model_type'] = Variable<String>(modelType);
    map['spec_processor'] = Variable<String>(specProcessor);
    map['spec_ram'] = Variable<String>(specRam);
    map['spec_storage'] = Variable<String>(specStorage);
    map['spec_other'] = Variable<String>(specOther);
    map['condition'] = Variable<String>(condition);
    map['entry_date'] = Variable<DateTime>(entryDate);
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<DateTime>(expiryDate);
    }
    map['purchase_price'] = Variable<int>(purchasePrice);
    map['sale_price'] = Variable<int>(salePrice);
    map['stock'] = Variable<int>(stock);
    map['min_stock'] = Variable<int>(minStock);
    map['supplier'] = Variable<String>(supplier);
    map['rack_location'] = Variable<String>(rackLocation);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      barcode: Value(barcode),
      name: Value(name),
      category: Value(category),
      brand: Value(brand),
      modelType: Value(modelType),
      specProcessor: Value(specProcessor),
      specRam: Value(specRam),
      specStorage: Value(specStorage),
      specOther: Value(specOther),
      condition: Value(condition),
      entryDate: Value(entryDate),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      purchasePrice: Value(purchasePrice),
      salePrice: Value(salePrice),
      stock: Value(stock),
      minStock: Value(minStock),
      supplier: Value(supplier),
      rackLocation: Value(rackLocation),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      notes: Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Item.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Item(
      id: serializer.fromJson<int>(json['id']),
      barcode: serializer.fromJson<String>(json['barcode']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      brand: serializer.fromJson<String>(json['brand']),
      modelType: serializer.fromJson<String>(json['modelType']),
      specProcessor: serializer.fromJson<String>(json['specProcessor']),
      specRam: serializer.fromJson<String>(json['specRam']),
      specStorage: serializer.fromJson<String>(json['specStorage']),
      specOther: serializer.fromJson<String>(json['specOther']),
      condition: serializer.fromJson<String>(json['condition']),
      entryDate: serializer.fromJson<DateTime>(json['entryDate']),
      expiryDate: serializer.fromJson<DateTime?>(json['expiryDate']),
      purchasePrice: serializer.fromJson<int>(json['purchasePrice']),
      salePrice: serializer.fromJson<int>(json['salePrice']),
      stock: serializer.fromJson<int>(json['stock']),
      minStock: serializer.fromJson<int>(json['minStock']),
      supplier: serializer.fromJson<String>(json['supplier']),
      rackLocation: serializer.fromJson<String>(json['rackLocation']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'barcode': serializer.toJson<String>(barcode),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'brand': serializer.toJson<String>(brand),
      'modelType': serializer.toJson<String>(modelType),
      'specProcessor': serializer.toJson<String>(specProcessor),
      'specRam': serializer.toJson<String>(specRam),
      'specStorage': serializer.toJson<String>(specStorage),
      'specOther': serializer.toJson<String>(specOther),
      'condition': serializer.toJson<String>(condition),
      'entryDate': serializer.toJson<DateTime>(entryDate),
      'expiryDate': serializer.toJson<DateTime?>(expiryDate),
      'purchasePrice': serializer.toJson<int>(purchasePrice),
      'salePrice': serializer.toJson<int>(salePrice),
      'stock': serializer.toJson<int>(stock),
      'minStock': serializer.toJson<int>(minStock),
      'supplier': serializer.toJson<String>(supplier),
      'rackLocation': serializer.toJson<String>(rackLocation),
      'photoPath': serializer.toJson<String?>(photoPath),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Item copyWith(
          {int? id,
          String? barcode,
          String? name,
          String? category,
          String? brand,
          String? modelType,
          String? specProcessor,
          String? specRam,
          String? specStorage,
          String? specOther,
          String? condition,
          DateTime? entryDate,
          Value<DateTime?> expiryDate = const Value.absent(),
          int? purchasePrice,
          int? salePrice,
          int? stock,
          int? minStock,
          String? supplier,
          String? rackLocation,
          Value<String?> photoPath = const Value.absent(),
          String? notes,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Item(
        id: id ?? this.id,
        barcode: barcode ?? this.barcode,
        name: name ?? this.name,
        category: category ?? this.category,
        brand: brand ?? this.brand,
        modelType: modelType ?? this.modelType,
        specProcessor: specProcessor ?? this.specProcessor,
        specRam: specRam ?? this.specRam,
        specStorage: specStorage ?? this.specStorage,
        specOther: specOther ?? this.specOther,
        condition: condition ?? this.condition,
        entryDate: entryDate ?? this.entryDate,
        expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
        purchasePrice: purchasePrice ?? this.purchasePrice,
        salePrice: salePrice ?? this.salePrice,
        stock: stock ?? this.stock,
        minStock: minStock ?? this.minStock,
        supplier: supplier ?? this.supplier,
        rackLocation: rackLocation ?? this.rackLocation,
        photoPath: photoPath.present ? photoPath.value : this.photoPath,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Item copyWithCompanion(ItemsCompanion data) {
    return Item(
      id: data.id.present ? data.id.value : this.id,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      brand: data.brand.present ? data.brand.value : this.brand,
      modelType: data.modelType.present ? data.modelType.value : this.modelType,
      specProcessor: data.specProcessor.present
          ? data.specProcessor.value
          : this.specProcessor,
      specRam: data.specRam.present ? data.specRam.value : this.specRam,
      specStorage:
          data.specStorage.present ? data.specStorage.value : this.specStorage,
      specOther: data.specOther.present ? data.specOther.value : this.specOther,
      condition: data.condition.present ? data.condition.value : this.condition,
      entryDate: data.entryDate.present ? data.entryDate.value : this.entryDate,
      expiryDate:
          data.expiryDate.present ? data.expiryDate.value : this.expiryDate,
      purchasePrice: data.purchasePrice.present
          ? data.purchasePrice.value
          : this.purchasePrice,
      salePrice: data.salePrice.present ? data.salePrice.value : this.salePrice,
      stock: data.stock.present ? data.stock.value : this.stock,
      minStock: data.minStock.present ? data.minStock.value : this.minStock,
      supplier: data.supplier.present ? data.supplier.value : this.supplier,
      rackLocation: data.rackLocation.present
          ? data.rackLocation.value
          : this.rackLocation,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Item(')
          ..write('id: $id, ')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('brand: $brand, ')
          ..write('modelType: $modelType, ')
          ..write('specProcessor: $specProcessor, ')
          ..write('specRam: $specRam, ')
          ..write('specStorage: $specStorage, ')
          ..write('specOther: $specOther, ')
          ..write('condition: $condition, ')
          ..write('entryDate: $entryDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('purchasePrice: $purchasePrice, ')
          ..write('salePrice: $salePrice, ')
          ..write('stock: $stock, ')
          ..write('minStock: $minStock, ')
          ..write('supplier: $supplier, ')
          ..write('rackLocation: $rackLocation, ')
          ..write('photoPath: $photoPath, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        barcode,
        name,
        category,
        brand,
        modelType,
        specProcessor,
        specRam,
        specStorage,
        specOther,
        condition,
        entryDate,
        expiryDate,
        purchasePrice,
        salePrice,
        stock,
        minStock,
        supplier,
        rackLocation,
        photoPath,
        notes,
        createdAt,
        updatedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Item &&
          other.id == this.id &&
          other.barcode == this.barcode &&
          other.name == this.name &&
          other.category == this.category &&
          other.brand == this.brand &&
          other.modelType == this.modelType &&
          other.specProcessor == this.specProcessor &&
          other.specRam == this.specRam &&
          other.specStorage == this.specStorage &&
          other.specOther == this.specOther &&
          other.condition == this.condition &&
          other.entryDate == this.entryDate &&
          other.expiryDate == this.expiryDate &&
          other.purchasePrice == this.purchasePrice &&
          other.salePrice == this.salePrice &&
          other.stock == this.stock &&
          other.minStock == this.minStock &&
          other.supplier == this.supplier &&
          other.rackLocation == this.rackLocation &&
          other.photoPath == this.photoPath &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ItemsCompanion extends UpdateCompanion<Item> {
  final Value<int> id;
  final Value<String> barcode;
  final Value<String> name;
  final Value<String> category;
  final Value<String> brand;
  final Value<String> modelType;
  final Value<String> specProcessor;
  final Value<String> specRam;
  final Value<String> specStorage;
  final Value<String> specOther;
  final Value<String> condition;
  final Value<DateTime> entryDate;
  final Value<DateTime?> expiryDate;
  final Value<int> purchasePrice;
  final Value<int> salePrice;
  final Value<int> stock;
  final Value<int> minStock;
  final Value<String> supplier;
  final Value<String> rackLocation;
  final Value<String?> photoPath;
  final Value<String> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.barcode = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.brand = const Value.absent(),
    this.modelType = const Value.absent(),
    this.specProcessor = const Value.absent(),
    this.specRam = const Value.absent(),
    this.specStorage = const Value.absent(),
    this.specOther = const Value.absent(),
    this.condition = const Value.absent(),
    this.entryDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.purchasePrice = const Value.absent(),
    this.salePrice = const Value.absent(),
    this.stock = const Value.absent(),
    this.minStock = const Value.absent(),
    this.supplier = const Value.absent(),
    this.rackLocation = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ItemsCompanion.insert({
    this.id = const Value.absent(),
    required String barcode,
    required String name,
    required String category,
    this.brand = const Value.absent(),
    this.modelType = const Value.absent(),
    this.specProcessor = const Value.absent(),
    this.specRam = const Value.absent(),
    this.specStorage = const Value.absent(),
    this.specOther = const Value.absent(),
    required String condition,
    required DateTime entryDate,
    this.expiryDate = const Value.absent(),
    this.purchasePrice = const Value.absent(),
    this.salePrice = const Value.absent(),
    this.stock = const Value.absent(),
    this.minStock = const Value.absent(),
    this.supplier = const Value.absent(),
    this.rackLocation = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : barcode = Value(barcode),
        name = Value(name),
        category = Value(category),
        condition = Value(condition),
        entryDate = Value(entryDate);
  static Insertable<Item> custom({
    Expression<int>? id,
    Expression<String>? barcode,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? brand,
    Expression<String>? modelType,
    Expression<String>? specProcessor,
    Expression<String>? specRam,
    Expression<String>? specStorage,
    Expression<String>? specOther,
    Expression<String>? condition,
    Expression<DateTime>? entryDate,
    Expression<DateTime>? expiryDate,
    Expression<int>? purchasePrice,
    Expression<int>? salePrice,
    Expression<int>? stock,
    Expression<int>? minStock,
    Expression<String>? supplier,
    Expression<String>? rackLocation,
    Expression<String>? photoPath,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (barcode != null) 'barcode': barcode,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (brand != null) 'brand': brand,
      if (modelType != null) 'model_type': modelType,
      if (specProcessor != null) 'spec_processor': specProcessor,
      if (specRam != null) 'spec_ram': specRam,
      if (specStorage != null) 'spec_storage': specStorage,
      if (specOther != null) 'spec_other': specOther,
      if (condition != null) 'condition': condition,
      if (entryDate != null) 'entry_date': entryDate,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (purchasePrice != null) 'purchase_price': purchasePrice,
      if (salePrice != null) 'sale_price': salePrice,
      if (stock != null) 'stock': stock,
      if (minStock != null) 'min_stock': minStock,
      if (supplier != null) 'supplier': supplier,
      if (rackLocation != null) 'rack_location': rackLocation,
      if (photoPath != null) 'photo_path': photoPath,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ItemsCompanion copyWith(
      {Value<int>? id,
      Value<String>? barcode,
      Value<String>? name,
      Value<String>? category,
      Value<String>? brand,
      Value<String>? modelType,
      Value<String>? specProcessor,
      Value<String>? specRam,
      Value<String>? specStorage,
      Value<String>? specOther,
      Value<String>? condition,
      Value<DateTime>? entryDate,
      Value<DateTime?>? expiryDate,
      Value<int>? purchasePrice,
      Value<int>? salePrice,
      Value<int>? stock,
      Value<int>? minStock,
      Value<String>? supplier,
      Value<String>? rackLocation,
      Value<String?>? photoPath,
      Value<String>? notes,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return ItemsCompanion(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      modelType: modelType ?? this.modelType,
      specProcessor: specProcessor ?? this.specProcessor,
      specRam: specRam ?? this.specRam,
      specStorage: specStorage ?? this.specStorage,
      specOther: specOther ?? this.specOther,
      condition: condition ?? this.condition,
      entryDate: entryDate ?? this.entryDate,
      expiryDate: expiryDate ?? this.expiryDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      salePrice: salePrice ?? this.salePrice,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      supplier: supplier ?? this.supplier,
      rackLocation: rackLocation ?? this.rackLocation,
      photoPath: photoPath ?? this.photoPath,
      notes: notes ?? this.notes,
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
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (modelType.present) {
      map['model_type'] = Variable<String>(modelType.value);
    }
    if (specProcessor.present) {
      map['spec_processor'] = Variable<String>(specProcessor.value);
    }
    if (specRam.present) {
      map['spec_ram'] = Variable<String>(specRam.value);
    }
    if (specStorage.present) {
      map['spec_storage'] = Variable<String>(specStorage.value);
    }
    if (specOther.present) {
      map['spec_other'] = Variable<String>(specOther.value);
    }
    if (condition.present) {
      map['condition'] = Variable<String>(condition.value);
    }
    if (entryDate.present) {
      map['entry_date'] = Variable<DateTime>(entryDate.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<DateTime>(expiryDate.value);
    }
    if (purchasePrice.present) {
      map['purchase_price'] = Variable<int>(purchasePrice.value);
    }
    if (salePrice.present) {
      map['sale_price'] = Variable<int>(salePrice.value);
    }
    if (stock.present) {
      map['stock'] = Variable<int>(stock.value);
    }
    if (minStock.present) {
      map['min_stock'] = Variable<int>(minStock.value);
    }
    if (supplier.present) {
      map['supplier'] = Variable<String>(supplier.value);
    }
    if (rackLocation.present) {
      map['rack_location'] = Variable<String>(rackLocation.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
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
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('brand: $brand, ')
          ..write('modelType: $modelType, ')
          ..write('specProcessor: $specProcessor, ')
          ..write('specRam: $specRam, ')
          ..write('specStorage: $specStorage, ')
          ..write('specOther: $specOther, ')
          ..write('condition: $condition, ')
          ..write('entryDate: $entryDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('purchasePrice: $purchasePrice, ')
          ..write('salePrice: $salePrice, ')
          ..write('stock: $stock, ')
          ..write('minStock: $minStock, ')
          ..write('supplier: $supplier, ')
          ..write('rackLocation: $rackLocation, ')
          ..write('photoPath: $photoPath, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SerialNumbersTable extends SerialNumbers
    with TableInfo<$SerialNumbersTable, SerialNumber> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SerialNumbersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
      'item_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES items (id) ON DELETE RESTRICT'));
  static const VerificationMeta _serialNumberMeta =
      const VerificationMeta('serialNumber');
  @override
  late final GeneratedColumn<String> serialNumber = GeneratedColumn<String>(
      'serial_number', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 120),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('tersedia'));
  static const VerificationMeta _dateInMeta = const VerificationMeta('dateIn');
  @override
  late final GeneratedColumn<DateTime> dateIn = GeneratedColumn<DateTime>(
      'date_in', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _dateOutMeta =
      const VerificationMeta('dateOut');
  @override
  late final GeneratedColumn<DateTime> dateOut = GeneratedColumn<DateTime>(
      'date_out', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _inTransactionIdMeta =
      const VerificationMeta('inTransactionId');
  @override
  late final GeneratedColumn<int> inTransactionId = GeneratedColumn<int>(
      'in_transaction_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _outTransactionIdMeta =
      const VerificationMeta('outTransactionId');
  @override
  late final GeneratedColumn<int> outTransactionId = GeneratedColumn<int>(
      'out_transaction_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        itemId,
        serialNumber,
        status,
        dateIn,
        dateOut,
        inTransactionId,
        outTransactionId,
        notes
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'serial_numbers';
  @override
  VerificationContext validateIntegrity(Insertable<SerialNumber> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_id')) {
      context.handle(_itemIdMeta,
          itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta));
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('serial_number')) {
      context.handle(
          _serialNumberMeta,
          serialNumber.isAcceptableOrUnknown(
              data['serial_number']!, _serialNumberMeta));
    } else if (isInserting) {
      context.missing(_serialNumberMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('date_in')) {
      context.handle(_dateInMeta,
          dateIn.isAcceptableOrUnknown(data['date_in']!, _dateInMeta));
    } else if (isInserting) {
      context.missing(_dateInMeta);
    }
    if (data.containsKey('date_out')) {
      context.handle(_dateOutMeta,
          dateOut.isAcceptableOrUnknown(data['date_out']!, _dateOutMeta));
    }
    if (data.containsKey('in_transaction_id')) {
      context.handle(
          _inTransactionIdMeta,
          inTransactionId.isAcceptableOrUnknown(
              data['in_transaction_id']!, _inTransactionIdMeta));
    }
    if (data.containsKey('out_transaction_id')) {
      context.handle(
          _outTransactionIdMeta,
          outTransactionId.isAcceptableOrUnknown(
              data['out_transaction_id']!, _outTransactionIdMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {itemId, serialNumber},
      ];
  @override
  SerialNumber map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SerialNumber(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      itemId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}item_id'])!,
      serialNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}serial_number'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      dateIn: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_in'])!,
      dateOut: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_out']),
      inTransactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}in_transaction_id']),
      outTransactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}out_transaction_id']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
    );
  }

  @override
  $SerialNumbersTable createAlias(String alias) {
    return $SerialNumbersTable(attachedDatabase, alias);
  }
}

class SerialNumber extends DataClass implements Insertable<SerialNumber> {
  final int id;
  final int itemId;
  final String serialNumber;
  final String status;
  final DateTime dateIn;
  final DateTime? dateOut;
  final int? inTransactionId;
  final int? outTransactionId;
  final String notes;
  const SerialNumber(
      {required this.id,
      required this.itemId,
      required this.serialNumber,
      required this.status,
      required this.dateIn,
      this.dateOut,
      this.inTransactionId,
      this.outTransactionId,
      required this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item_id'] = Variable<int>(itemId);
    map['serial_number'] = Variable<String>(serialNumber);
    map['status'] = Variable<String>(status);
    map['date_in'] = Variable<DateTime>(dateIn);
    if (!nullToAbsent || dateOut != null) {
      map['date_out'] = Variable<DateTime>(dateOut);
    }
    if (!nullToAbsent || inTransactionId != null) {
      map['in_transaction_id'] = Variable<int>(inTransactionId);
    }
    if (!nullToAbsent || outTransactionId != null) {
      map['out_transaction_id'] = Variable<int>(outTransactionId);
    }
    map['notes'] = Variable<String>(notes);
    return map;
  }

  SerialNumbersCompanion toCompanion(bool nullToAbsent) {
    return SerialNumbersCompanion(
      id: Value(id),
      itemId: Value(itemId),
      serialNumber: Value(serialNumber),
      status: Value(status),
      dateIn: Value(dateIn),
      dateOut: dateOut == null && nullToAbsent
          ? const Value.absent()
          : Value(dateOut),
      inTransactionId: inTransactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(inTransactionId),
      outTransactionId: outTransactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(outTransactionId),
      notes: Value(notes),
    );
  }

  factory SerialNumber.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SerialNumber(
      id: serializer.fromJson<int>(json['id']),
      itemId: serializer.fromJson<int>(json['itemId']),
      serialNumber: serializer.fromJson<String>(json['serialNumber']),
      status: serializer.fromJson<String>(json['status']),
      dateIn: serializer.fromJson<DateTime>(json['dateIn']),
      dateOut: serializer.fromJson<DateTime?>(json['dateOut']),
      inTransactionId: serializer.fromJson<int?>(json['inTransactionId']),
      outTransactionId: serializer.fromJson<int?>(json['outTransactionId']),
      notes: serializer.fromJson<String>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemId': serializer.toJson<int>(itemId),
      'serialNumber': serializer.toJson<String>(serialNumber),
      'status': serializer.toJson<String>(status),
      'dateIn': serializer.toJson<DateTime>(dateIn),
      'dateOut': serializer.toJson<DateTime?>(dateOut),
      'inTransactionId': serializer.toJson<int?>(inTransactionId),
      'outTransactionId': serializer.toJson<int?>(outTransactionId),
      'notes': serializer.toJson<String>(notes),
    };
  }

  SerialNumber copyWith(
          {int? id,
          int? itemId,
          String? serialNumber,
          String? status,
          DateTime? dateIn,
          Value<DateTime?> dateOut = const Value.absent(),
          Value<int?> inTransactionId = const Value.absent(),
          Value<int?> outTransactionId = const Value.absent(),
          String? notes}) =>
      SerialNumber(
        id: id ?? this.id,
        itemId: itemId ?? this.itemId,
        serialNumber: serialNumber ?? this.serialNumber,
        status: status ?? this.status,
        dateIn: dateIn ?? this.dateIn,
        dateOut: dateOut.present ? dateOut.value : this.dateOut,
        inTransactionId: inTransactionId.present
            ? inTransactionId.value
            : this.inTransactionId,
        outTransactionId: outTransactionId.present
            ? outTransactionId.value
            : this.outTransactionId,
        notes: notes ?? this.notes,
      );
  SerialNumber copyWithCompanion(SerialNumbersCompanion data) {
    return SerialNumber(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      serialNumber: data.serialNumber.present
          ? data.serialNumber.value
          : this.serialNumber,
      status: data.status.present ? data.status.value : this.status,
      dateIn: data.dateIn.present ? data.dateIn.value : this.dateIn,
      dateOut: data.dateOut.present ? data.dateOut.value : this.dateOut,
      inTransactionId: data.inTransactionId.present
          ? data.inTransactionId.value
          : this.inTransactionId,
      outTransactionId: data.outTransactionId.present
          ? data.outTransactionId.value
          : this.outTransactionId,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SerialNumber(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('status: $status, ')
          ..write('dateIn: $dateIn, ')
          ..write('dateOut: $dateOut, ')
          ..write('inTransactionId: $inTransactionId, ')
          ..write('outTransactionId: $outTransactionId, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, itemId, serialNumber, status, dateIn,
      dateOut, inTransactionId, outTransactionId, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SerialNumber &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.serialNumber == this.serialNumber &&
          other.status == this.status &&
          other.dateIn == this.dateIn &&
          other.dateOut == this.dateOut &&
          other.inTransactionId == this.inTransactionId &&
          other.outTransactionId == this.outTransactionId &&
          other.notes == this.notes);
}

class SerialNumbersCompanion extends UpdateCompanion<SerialNumber> {
  final Value<int> id;
  final Value<int> itemId;
  final Value<String> serialNumber;
  final Value<String> status;
  final Value<DateTime> dateIn;
  final Value<DateTime?> dateOut;
  final Value<int?> inTransactionId;
  final Value<int?> outTransactionId;
  final Value<String> notes;
  const SerialNumbersCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.status = const Value.absent(),
    this.dateIn = const Value.absent(),
    this.dateOut = const Value.absent(),
    this.inTransactionId = const Value.absent(),
    this.outTransactionId = const Value.absent(),
    this.notes = const Value.absent(),
  });
  SerialNumbersCompanion.insert({
    this.id = const Value.absent(),
    required int itemId,
    required String serialNumber,
    this.status = const Value.absent(),
    required DateTime dateIn,
    this.dateOut = const Value.absent(),
    this.inTransactionId = const Value.absent(),
    this.outTransactionId = const Value.absent(),
    this.notes = const Value.absent(),
  })  : itemId = Value(itemId),
        serialNumber = Value(serialNumber),
        dateIn = Value(dateIn);
  static Insertable<SerialNumber> custom({
    Expression<int>? id,
    Expression<int>? itemId,
    Expression<String>? serialNumber,
    Expression<String>? status,
    Expression<DateTime>? dateIn,
    Expression<DateTime>? dateOut,
    Expression<int>? inTransactionId,
    Expression<int>? outTransactionId,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (serialNumber != null) 'serial_number': serialNumber,
      if (status != null) 'status': status,
      if (dateIn != null) 'date_in': dateIn,
      if (dateOut != null) 'date_out': dateOut,
      if (inTransactionId != null) 'in_transaction_id': inTransactionId,
      if (outTransactionId != null) 'out_transaction_id': outTransactionId,
      if (notes != null) 'notes': notes,
    });
  }

  SerialNumbersCompanion copyWith(
      {Value<int>? id,
      Value<int>? itemId,
      Value<String>? serialNumber,
      Value<String>? status,
      Value<DateTime>? dateIn,
      Value<DateTime?>? dateOut,
      Value<int?>? inTransactionId,
      Value<int?>? outTransactionId,
      Value<String>? notes}) {
    return SerialNumbersCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      serialNumber: serialNumber ?? this.serialNumber,
      status: status ?? this.status,
      dateIn: dateIn ?? this.dateIn,
      dateOut: dateOut ?? this.dateOut,
      inTransactionId: inTransactionId ?? this.inTransactionId,
      outTransactionId: outTransactionId ?? this.outTransactionId,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (serialNumber.present) {
      map['serial_number'] = Variable<String>(serialNumber.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (dateIn.present) {
      map['date_in'] = Variable<DateTime>(dateIn.value);
    }
    if (dateOut.present) {
      map['date_out'] = Variable<DateTime>(dateOut.value);
    }
    if (inTransactionId.present) {
      map['in_transaction_id'] = Variable<int>(inTransactionId.value);
    }
    if (outTransactionId.present) {
      map['out_transaction_id'] = Variable<int>(outTransactionId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SerialNumbersCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('status: $status, ')
          ..write('dateIn: $dateIn, ')
          ..write('dateOut: $dateOut, ')
          ..write('inTransactionId: $inTransactionId, ')
          ..write('outTransactionId: $outTransactionId, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $StockTransactionsTable extends StockTransactions
    with TableInfo<$StockTransactionsTable, StockTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
      'item_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES items (id) ON DELETE RESTRICT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
      'user_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE RESTRICT'));
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
      'quantity', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _stockBeforeMeta =
      const VerificationMeta('stockBefore');
  @override
  late final GeneratedColumn<int> stockBefore = GeneratedColumn<int>(
      'stock_before', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _stockAfterMeta =
      const VerificationMeta('stockAfter');
  @override
  late final GeneratedColumn<int> stockAfter = GeneratedColumn<int>(
      'stock_after', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _transactionDateMeta =
      const VerificationMeta('transactionDate');
  @override
  late final GeneratedColumn<DateTime> transactionDate =
      GeneratedColumn<DateTime>('transaction_date', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _unitPriceMeta =
      const VerificationMeta('unitPrice');
  @override
  late final GeneratedColumn<int> unitPrice = GeneratedColumn<int>(
      'unit_price', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _partyNameMeta =
      const VerificationMeta('partyName');
  @override
  late final GeneratedColumn<String> partyName = GeneratedColumn<String>(
      'party_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _outReasonMeta =
      const VerificationMeta('outReason');
  @override
  late final GeneratedColumn<String> outReason = GeneratedColumn<String>(
      'out_reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _serialNumbersJsonMeta =
      const VerificationMeta('serialNumbersJson');
  @override
  late final GeneratedColumn<String> serialNumbersJson =
      GeneratedColumn<String>('serial_numbers_json', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('[]'));
  static const VerificationMeta _referenceTransactionIdMeta =
      const VerificationMeta('referenceTransactionId');
  @override
  late final GeneratedColumn<int> referenceTransactionId = GeneratedColumn<int>(
      'reference_transaction_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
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
        itemId,
        userId,
        type,
        quantity,
        stockBefore,
        stockAfter,
        transactionDate,
        unitPrice,
        partyName,
        outReason,
        serialNumbersJson,
        referenceTransactionId,
        notes,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_transactions';
  @override
  VerificationContext validateIntegrity(Insertable<StockTransaction> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_id')) {
      context.handle(_itemIdMeta,
          itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta));
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('stock_before')) {
      context.handle(
          _stockBeforeMeta,
          stockBefore.isAcceptableOrUnknown(
              data['stock_before']!, _stockBeforeMeta));
    } else if (isInserting) {
      context.missing(_stockBeforeMeta);
    }
    if (data.containsKey('stock_after')) {
      context.handle(
          _stockAfterMeta,
          stockAfter.isAcceptableOrUnknown(
              data['stock_after']!, _stockAfterMeta));
    } else if (isInserting) {
      context.missing(_stockAfterMeta);
    }
    if (data.containsKey('transaction_date')) {
      context.handle(
          _transactionDateMeta,
          transactionDate.isAcceptableOrUnknown(
              data['transaction_date']!, _transactionDateMeta));
    } else if (isInserting) {
      context.missing(_transactionDateMeta);
    }
    if (data.containsKey('unit_price')) {
      context.handle(_unitPriceMeta,
          unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta));
    }
    if (data.containsKey('party_name')) {
      context.handle(_partyNameMeta,
          partyName.isAcceptableOrUnknown(data['party_name']!, _partyNameMeta));
    }
    if (data.containsKey('out_reason')) {
      context.handle(_outReasonMeta,
          outReason.isAcceptableOrUnknown(data['out_reason']!, _outReasonMeta));
    }
    if (data.containsKey('serial_numbers_json')) {
      context.handle(
          _serialNumbersJsonMeta,
          serialNumbersJson.isAcceptableOrUnknown(
              data['serial_numbers_json']!, _serialNumbersJsonMeta));
    }
    if (data.containsKey('reference_transaction_id')) {
      context.handle(
          _referenceTransactionIdMeta,
          referenceTransactionId.isAcceptableOrUnknown(
              data['reference_transaction_id']!, _referenceTransactionIdMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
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
  StockTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockTransaction(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      itemId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}item_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}user_id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quantity'])!,
      stockBefore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}stock_before'])!,
      stockAfter: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}stock_after'])!,
      transactionDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}transaction_date'])!,
      unitPrice: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}unit_price'])!,
      partyName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}party_name'])!,
      outReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}out_reason']),
      serialNumbersJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}serial_numbers_json'])!,
      referenceTransactionId: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}reference_transaction_id']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $StockTransactionsTable createAlias(String alias) {
    return $StockTransactionsTable(attachedDatabase, alias);
  }
}

class StockTransaction extends DataClass
    implements Insertable<StockTransaction> {
  final int id;
  final int itemId;
  final int userId;
  final String type;
  final int quantity;
  final int stockBefore;
  final int stockAfter;
  final DateTime transactionDate;
  final int unitPrice;
  final String partyName;
  final String? outReason;
  final String serialNumbersJson;
  final int? referenceTransactionId;
  final String notes;
  final DateTime createdAt;
  const StockTransaction(
      {required this.id,
      required this.itemId,
      required this.userId,
      required this.type,
      required this.quantity,
      required this.stockBefore,
      required this.stockAfter,
      required this.transactionDate,
      required this.unitPrice,
      required this.partyName,
      this.outReason,
      required this.serialNumbersJson,
      this.referenceTransactionId,
      required this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item_id'] = Variable<int>(itemId);
    map['user_id'] = Variable<int>(userId);
    map['type'] = Variable<String>(type);
    map['quantity'] = Variable<int>(quantity);
    map['stock_before'] = Variable<int>(stockBefore);
    map['stock_after'] = Variable<int>(stockAfter);
    map['transaction_date'] = Variable<DateTime>(transactionDate);
    map['unit_price'] = Variable<int>(unitPrice);
    map['party_name'] = Variable<String>(partyName);
    if (!nullToAbsent || outReason != null) {
      map['out_reason'] = Variable<String>(outReason);
    }
    map['serial_numbers_json'] = Variable<String>(serialNumbersJson);
    if (!nullToAbsent || referenceTransactionId != null) {
      map['reference_transaction_id'] = Variable<int>(referenceTransactionId);
    }
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StockTransactionsCompanion toCompanion(bool nullToAbsent) {
    return StockTransactionsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      userId: Value(userId),
      type: Value(type),
      quantity: Value(quantity),
      stockBefore: Value(stockBefore),
      stockAfter: Value(stockAfter),
      transactionDate: Value(transactionDate),
      unitPrice: Value(unitPrice),
      partyName: Value(partyName),
      outReason: outReason == null && nullToAbsent
          ? const Value.absent()
          : Value(outReason),
      serialNumbersJson: Value(serialNumbersJson),
      referenceTransactionId: referenceTransactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceTransactionId),
      notes: Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory StockTransaction.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockTransaction(
      id: serializer.fromJson<int>(json['id']),
      itemId: serializer.fromJson<int>(json['itemId']),
      userId: serializer.fromJson<int>(json['userId']),
      type: serializer.fromJson<String>(json['type']),
      quantity: serializer.fromJson<int>(json['quantity']),
      stockBefore: serializer.fromJson<int>(json['stockBefore']),
      stockAfter: serializer.fromJson<int>(json['stockAfter']),
      transactionDate: serializer.fromJson<DateTime>(json['transactionDate']),
      unitPrice: serializer.fromJson<int>(json['unitPrice']),
      partyName: serializer.fromJson<String>(json['partyName']),
      outReason: serializer.fromJson<String?>(json['outReason']),
      serialNumbersJson: serializer.fromJson<String>(json['serialNumbersJson']),
      referenceTransactionId:
          serializer.fromJson<int?>(json['referenceTransactionId']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemId': serializer.toJson<int>(itemId),
      'userId': serializer.toJson<int>(userId),
      'type': serializer.toJson<String>(type),
      'quantity': serializer.toJson<int>(quantity),
      'stockBefore': serializer.toJson<int>(stockBefore),
      'stockAfter': serializer.toJson<int>(stockAfter),
      'transactionDate': serializer.toJson<DateTime>(transactionDate),
      'unitPrice': serializer.toJson<int>(unitPrice),
      'partyName': serializer.toJson<String>(partyName),
      'outReason': serializer.toJson<String?>(outReason),
      'serialNumbersJson': serializer.toJson<String>(serialNumbersJson),
      'referenceTransactionId': serializer.toJson<int?>(referenceTransactionId),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StockTransaction copyWith(
          {int? id,
          int? itemId,
          int? userId,
          String? type,
          int? quantity,
          int? stockBefore,
          int? stockAfter,
          DateTime? transactionDate,
          int? unitPrice,
          String? partyName,
          Value<String?> outReason = const Value.absent(),
          String? serialNumbersJson,
          Value<int?> referenceTransactionId = const Value.absent(),
          String? notes,
          DateTime? createdAt}) =>
      StockTransaction(
        id: id ?? this.id,
        itemId: itemId ?? this.itemId,
        userId: userId ?? this.userId,
        type: type ?? this.type,
        quantity: quantity ?? this.quantity,
        stockBefore: stockBefore ?? this.stockBefore,
        stockAfter: stockAfter ?? this.stockAfter,
        transactionDate: transactionDate ?? this.transactionDate,
        unitPrice: unitPrice ?? this.unitPrice,
        partyName: partyName ?? this.partyName,
        outReason: outReason.present ? outReason.value : this.outReason,
        serialNumbersJson: serialNumbersJson ?? this.serialNumbersJson,
        referenceTransactionId: referenceTransactionId.present
            ? referenceTransactionId.value
            : this.referenceTransactionId,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  StockTransaction copyWithCompanion(StockTransactionsCompanion data) {
    return StockTransaction(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      userId: data.userId.present ? data.userId.value : this.userId,
      type: data.type.present ? data.type.value : this.type,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      stockBefore:
          data.stockBefore.present ? data.stockBefore.value : this.stockBefore,
      stockAfter:
          data.stockAfter.present ? data.stockAfter.value : this.stockAfter,
      transactionDate: data.transactionDate.present
          ? data.transactionDate.value
          : this.transactionDate,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      partyName: data.partyName.present ? data.partyName.value : this.partyName,
      outReason: data.outReason.present ? data.outReason.value : this.outReason,
      serialNumbersJson: data.serialNumbersJson.present
          ? data.serialNumbersJson.value
          : this.serialNumbersJson,
      referenceTransactionId: data.referenceTransactionId.present
          ? data.referenceTransactionId.value
          : this.referenceTransactionId,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockTransaction(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('userId: $userId, ')
          ..write('type: $type, ')
          ..write('quantity: $quantity, ')
          ..write('stockBefore: $stockBefore, ')
          ..write('stockAfter: $stockAfter, ')
          ..write('transactionDate: $transactionDate, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('partyName: $partyName, ')
          ..write('outReason: $outReason, ')
          ..write('serialNumbersJson: $serialNumbersJson, ')
          ..write('referenceTransactionId: $referenceTransactionId, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      itemId,
      userId,
      type,
      quantity,
      stockBefore,
      stockAfter,
      transactionDate,
      unitPrice,
      partyName,
      outReason,
      serialNumbersJson,
      referenceTransactionId,
      notes,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockTransaction &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.userId == this.userId &&
          other.type == this.type &&
          other.quantity == this.quantity &&
          other.stockBefore == this.stockBefore &&
          other.stockAfter == this.stockAfter &&
          other.transactionDate == this.transactionDate &&
          other.unitPrice == this.unitPrice &&
          other.partyName == this.partyName &&
          other.outReason == this.outReason &&
          other.serialNumbersJson == this.serialNumbersJson &&
          other.referenceTransactionId == this.referenceTransactionId &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class StockTransactionsCompanion extends UpdateCompanion<StockTransaction> {
  final Value<int> id;
  final Value<int> itemId;
  final Value<int> userId;
  final Value<String> type;
  final Value<int> quantity;
  final Value<int> stockBefore;
  final Value<int> stockAfter;
  final Value<DateTime> transactionDate;
  final Value<int> unitPrice;
  final Value<String> partyName;
  final Value<String?> outReason;
  final Value<String> serialNumbersJson;
  final Value<int?> referenceTransactionId;
  final Value<String> notes;
  final Value<DateTime> createdAt;
  const StockTransactionsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.userId = const Value.absent(),
    this.type = const Value.absent(),
    this.quantity = const Value.absent(),
    this.stockBefore = const Value.absent(),
    this.stockAfter = const Value.absent(),
    this.transactionDate = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.partyName = const Value.absent(),
    this.outReason = const Value.absent(),
    this.serialNumbersJson = const Value.absent(),
    this.referenceTransactionId = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StockTransactionsCompanion.insert({
    this.id = const Value.absent(),
    required int itemId,
    required int userId,
    required String type,
    required int quantity,
    required int stockBefore,
    required int stockAfter,
    required DateTime transactionDate,
    this.unitPrice = const Value.absent(),
    this.partyName = const Value.absent(),
    this.outReason = const Value.absent(),
    this.serialNumbersJson = const Value.absent(),
    this.referenceTransactionId = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : itemId = Value(itemId),
        userId = Value(userId),
        type = Value(type),
        quantity = Value(quantity),
        stockBefore = Value(stockBefore),
        stockAfter = Value(stockAfter),
        transactionDate = Value(transactionDate);
  static Insertable<StockTransaction> custom({
    Expression<int>? id,
    Expression<int>? itemId,
    Expression<int>? userId,
    Expression<String>? type,
    Expression<int>? quantity,
    Expression<int>? stockBefore,
    Expression<int>? stockAfter,
    Expression<DateTime>? transactionDate,
    Expression<int>? unitPrice,
    Expression<String>? partyName,
    Expression<String>? outReason,
    Expression<String>? serialNumbersJson,
    Expression<int>? referenceTransactionId,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (userId != null) 'user_id': userId,
      if (type != null) 'type': type,
      if (quantity != null) 'quantity': quantity,
      if (stockBefore != null) 'stock_before': stockBefore,
      if (stockAfter != null) 'stock_after': stockAfter,
      if (transactionDate != null) 'transaction_date': transactionDate,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (partyName != null) 'party_name': partyName,
      if (outReason != null) 'out_reason': outReason,
      if (serialNumbersJson != null) 'serial_numbers_json': serialNumbersJson,
      if (referenceTransactionId != null)
        'reference_transaction_id': referenceTransactionId,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StockTransactionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? itemId,
      Value<int>? userId,
      Value<String>? type,
      Value<int>? quantity,
      Value<int>? stockBefore,
      Value<int>? stockAfter,
      Value<DateTime>? transactionDate,
      Value<int>? unitPrice,
      Value<String>? partyName,
      Value<String?>? outReason,
      Value<String>? serialNumbersJson,
      Value<int?>? referenceTransactionId,
      Value<String>? notes,
      Value<DateTime>? createdAt}) {
    return StockTransactionsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      stockBefore: stockBefore ?? this.stockBefore,
      stockAfter: stockAfter ?? this.stockAfter,
      transactionDate: transactionDate ?? this.transactionDate,
      unitPrice: unitPrice ?? this.unitPrice,
      partyName: partyName ?? this.partyName,
      outReason: outReason ?? this.outReason,
      serialNumbersJson: serialNumbersJson ?? this.serialNumbersJson,
      referenceTransactionId:
          referenceTransactionId ?? this.referenceTransactionId,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (stockBefore.present) {
      map['stock_before'] = Variable<int>(stockBefore.value);
    }
    if (stockAfter.present) {
      map['stock_after'] = Variable<int>(stockAfter.value);
    }
    if (transactionDate.present) {
      map['transaction_date'] = Variable<DateTime>(transactionDate.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<int>(unitPrice.value);
    }
    if (partyName.present) {
      map['party_name'] = Variable<String>(partyName.value);
    }
    if (outReason.present) {
      map['out_reason'] = Variable<String>(outReason.value);
    }
    if (serialNumbersJson.present) {
      map['serial_numbers_json'] = Variable<String>(serialNumbersJson.value);
    }
    if (referenceTransactionId.present) {
      map['reference_transaction_id'] =
          Variable<int>(referenceTransactionId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('userId: $userId, ')
          ..write('type: $type, ')
          ..write('quantity: $quantity, ')
          ..write('stockBefore: $stockBefore, ')
          ..write('stockAfter: $stockAfter, ')
          ..write('transactionDate: $transactionDate, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('partyName: $partyName, ')
          ..write('outReason: $outReason, ')
          ..write('serialNumbersJson: $serialNumbersJson, ')
          ..write('referenceTransactionId: $referenceTransactionId, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $SerialNumbersTable serialNumbers = $SerialNumbersTable(this);
  late final $StockTransactionsTable stockTransactions =
      $StockTransactionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [users, items, serialNumbers, stockTransactions];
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

final class $$UsersTableReferences
    extends BaseReferences<_$AppDatabase, $UsersTable, User> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StockTransactionsTable, List<StockTransaction>>
      _stockTransactionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.stockTransactions,
              aliasName: 'users__id__stock_transactions__user_id');

  $$StockTransactionsTableProcessedTableManager get stockTransactionsRefs {
    final manager =
        $$StockTransactionsTableTableManager($_db, $_db.stockTransactions)
            .filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_stockTransactionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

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

  Expression<bool> stockTransactionsRefs(
      Expression<bool> Function($$StockTransactionsTableFilterComposer f) f) {
    final $$StockTransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stockTransactions,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StockTransactionsTableFilterComposer(
              $db: $db,
              $table: $db.stockTransactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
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

  Expression<T> stockTransactionsRefs<T extends Object>(
      Expression<T> Function($$StockTransactionsTableAnnotationComposer a) f) {
    final $$StockTransactionsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.stockTransactions,
            getReferencedColumn: (t) => t.userId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$StockTransactionsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.stockTransactions,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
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
    (User, $$UsersTableReferences),
    User,
    PrefetchHooks Function({bool stockTransactionsRefs})> {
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
                    $$UsersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({stockTransactionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (stockTransactionsRefs) db.stockTransactions
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (stockTransactionsRefs)
                    await $_getPrefetchedDataByColumns<User, $UsersTable,
                            StockTransaction, $StockTransactionsTable>(
                        currentTable: table,
                        referencedTable: $$UsersTableReferences
                            ._stockTransactionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0)
                                .stockTransactionsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'user_id',
                        typedResults: items)
                ];
              },
            );
          },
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
    (User, $$UsersTableReferences),
    User,
    PrefetchHooks Function({bool stockTransactionsRefs})>;
typedef $$ItemsTableCreateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  required String barcode,
  required String name,
  required String category,
  Value<String> brand,
  Value<String> modelType,
  Value<String> specProcessor,
  Value<String> specRam,
  Value<String> specStorage,
  Value<String> specOther,
  required String condition,
  required DateTime entryDate,
  Value<DateTime?> expiryDate,
  Value<int> purchasePrice,
  Value<int> salePrice,
  Value<int> stock,
  Value<int> minStock,
  Value<String> supplier,
  Value<String> rackLocation,
  Value<String?> photoPath,
  Value<String> notes,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$ItemsTableUpdateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  Value<String> barcode,
  Value<String> name,
  Value<String> category,
  Value<String> brand,
  Value<String> modelType,
  Value<String> specProcessor,
  Value<String> specRam,
  Value<String> specStorage,
  Value<String> specOther,
  Value<String> condition,
  Value<DateTime> entryDate,
  Value<DateTime?> expiryDate,
  Value<int> purchasePrice,
  Value<int> salePrice,
  Value<int> stock,
  Value<int> minStock,
  Value<String> supplier,
  Value<String> rackLocation,
  Value<String?> photoPath,
  Value<String> notes,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$ItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ItemsTable, Item> {
  $$ItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SerialNumbersTable, List<SerialNumber>>
      _serialNumbersRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.serialNumbers,
              aliasName: 'items__id__serial_numbers__item_id');

  $$SerialNumbersTableProcessedTableManager get serialNumbersRefs {
    final manager = $$SerialNumbersTableTableManager($_db, $_db.serialNumbers)
        .filter((f) => f.itemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_serialNumbersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$StockTransactionsTable, List<StockTransaction>>
      _stockTransactionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.stockTransactions,
              aliasName: 'items__id__stock_transactions__item_id');

  $$StockTransactionsTableProcessedTableManager get stockTransactionsRefs {
    final manager =
        $$StockTransactionsTableTableManager($_db, $_db.stockTransactions)
            .filter((f) => f.itemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_stockTransactionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get brand => $composableBuilder(
      column: $table.brand, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get modelType => $composableBuilder(
      column: $table.modelType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get specProcessor => $composableBuilder(
      column: $table.specProcessor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get specRam => $composableBuilder(
      column: $table.specRam, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get specStorage => $composableBuilder(
      column: $table.specStorage, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get specOther => $composableBuilder(
      column: $table.specOther, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get condition => $composableBuilder(
      column: $table.condition, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get entryDate => $composableBuilder(
      column: $table.entryDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expiryDate => $composableBuilder(
      column: $table.expiryDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get purchasePrice => $composableBuilder(
      column: $table.purchasePrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get salePrice => $composableBuilder(
      column: $table.salePrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stock => $composableBuilder(
      column: $table.stock, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minStock => $composableBuilder(
      column: $table.minStock, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get supplier => $composableBuilder(
      column: $table.supplier, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rackLocation => $composableBuilder(
      column: $table.rackLocation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get photoPath => $composableBuilder(
      column: $table.photoPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> serialNumbersRefs(
      Expression<bool> Function($$SerialNumbersTableFilterComposer f) f) {
    final $$SerialNumbersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.serialNumbers,
        getReferencedColumn: (t) => t.itemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SerialNumbersTableFilterComposer(
              $db: $db,
              $table: $db.serialNumbers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> stockTransactionsRefs(
      Expression<bool> Function($$StockTransactionsTableFilterComposer f) f) {
    final $$StockTransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stockTransactions,
        getReferencedColumn: (t) => t.itemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StockTransactionsTableFilterComposer(
              $db: $db,
              $table: $db.stockTransactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get brand => $composableBuilder(
      column: $table.brand, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get modelType => $composableBuilder(
      column: $table.modelType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get specProcessor => $composableBuilder(
      column: $table.specProcessor,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get specRam => $composableBuilder(
      column: $table.specRam, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get specStorage => $composableBuilder(
      column: $table.specStorage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get specOther => $composableBuilder(
      column: $table.specOther, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get condition => $composableBuilder(
      column: $table.condition, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get entryDate => $composableBuilder(
      column: $table.entryDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expiryDate => $composableBuilder(
      column: $table.expiryDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get purchasePrice => $composableBuilder(
      column: $table.purchasePrice,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get salePrice => $composableBuilder(
      column: $table.salePrice, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stock => $composableBuilder(
      column: $table.stock, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minStock => $composableBuilder(
      column: $table.minStock, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get supplier => $composableBuilder(
      column: $table.supplier, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rackLocation => $composableBuilder(
      column: $table.rackLocation,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get photoPath => $composableBuilder(
      column: $table.photoPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get modelType =>
      $composableBuilder(column: $table.modelType, builder: (column) => column);

  GeneratedColumn<String> get specProcessor => $composableBuilder(
      column: $table.specProcessor, builder: (column) => column);

  GeneratedColumn<String> get specRam =>
      $composableBuilder(column: $table.specRam, builder: (column) => column);

  GeneratedColumn<String> get specStorage => $composableBuilder(
      column: $table.specStorage, builder: (column) => column);

  GeneratedColumn<String> get specOther =>
      $composableBuilder(column: $table.specOther, builder: (column) => column);

  GeneratedColumn<String> get condition =>
      $composableBuilder(column: $table.condition, builder: (column) => column);

  GeneratedColumn<DateTime> get entryDate =>
      $composableBuilder(column: $table.entryDate, builder: (column) => column);

  GeneratedColumn<DateTime> get expiryDate => $composableBuilder(
      column: $table.expiryDate, builder: (column) => column);

  GeneratedColumn<int> get purchasePrice => $composableBuilder(
      column: $table.purchasePrice, builder: (column) => column);

  GeneratedColumn<int> get salePrice =>
      $composableBuilder(column: $table.salePrice, builder: (column) => column);

  GeneratedColumn<int> get stock =>
      $composableBuilder(column: $table.stock, builder: (column) => column);

  GeneratedColumn<int> get minStock =>
      $composableBuilder(column: $table.minStock, builder: (column) => column);

  GeneratedColumn<String> get supplier =>
      $composableBuilder(column: $table.supplier, builder: (column) => column);

  GeneratedColumn<String> get rackLocation => $composableBuilder(
      column: $table.rackLocation, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> serialNumbersRefs<T extends Object>(
      Expression<T> Function($$SerialNumbersTableAnnotationComposer a) f) {
    final $$SerialNumbersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.serialNumbers,
        getReferencedColumn: (t) => t.itemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SerialNumbersTableAnnotationComposer(
              $db: $db,
              $table: $db.serialNumbers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> stockTransactionsRefs<T extends Object>(
      Expression<T> Function($$StockTransactionsTableAnnotationComposer a) f) {
    final $$StockTransactionsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.stockTransactions,
            getReferencedColumn: (t) => t.itemId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$StockTransactionsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.stockTransactions,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$ItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ItemsTable,
    Item,
    $$ItemsTableFilterComposer,
    $$ItemsTableOrderingComposer,
    $$ItemsTableAnnotationComposer,
    $$ItemsTableCreateCompanionBuilder,
    $$ItemsTableUpdateCompanionBuilder,
    (Item, $$ItemsTableReferences),
    Item,
    PrefetchHooks Function(
        {bool serialNumbersRefs, bool stockTransactionsRefs})> {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> barcode = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> brand = const Value.absent(),
            Value<String> modelType = const Value.absent(),
            Value<String> specProcessor = const Value.absent(),
            Value<String> specRam = const Value.absent(),
            Value<String> specStorage = const Value.absent(),
            Value<String> specOther = const Value.absent(),
            Value<String> condition = const Value.absent(),
            Value<DateTime> entryDate = const Value.absent(),
            Value<DateTime?> expiryDate = const Value.absent(),
            Value<int> purchasePrice = const Value.absent(),
            Value<int> salePrice = const Value.absent(),
            Value<int> stock = const Value.absent(),
            Value<int> minStock = const Value.absent(),
            Value<String> supplier = const Value.absent(),
            Value<String> rackLocation = const Value.absent(),
            Value<String?> photoPath = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ItemsCompanion(
            id: id,
            barcode: barcode,
            name: name,
            category: category,
            brand: brand,
            modelType: modelType,
            specProcessor: specProcessor,
            specRam: specRam,
            specStorage: specStorage,
            specOther: specOther,
            condition: condition,
            entryDate: entryDate,
            expiryDate: expiryDate,
            purchasePrice: purchasePrice,
            salePrice: salePrice,
            stock: stock,
            minStock: minStock,
            supplier: supplier,
            rackLocation: rackLocation,
            photoPath: photoPath,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String barcode,
            required String name,
            required String category,
            Value<String> brand = const Value.absent(),
            Value<String> modelType = const Value.absent(),
            Value<String> specProcessor = const Value.absent(),
            Value<String> specRam = const Value.absent(),
            Value<String> specStorage = const Value.absent(),
            Value<String> specOther = const Value.absent(),
            required String condition,
            required DateTime entryDate,
            Value<DateTime?> expiryDate = const Value.absent(),
            Value<int> purchasePrice = const Value.absent(),
            Value<int> salePrice = const Value.absent(),
            Value<int> stock = const Value.absent(),
            Value<int> minStock = const Value.absent(),
            Value<String> supplier = const Value.absent(),
            Value<String> rackLocation = const Value.absent(),
            Value<String?> photoPath = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ItemsCompanion.insert(
            id: id,
            barcode: barcode,
            name: name,
            category: category,
            brand: brand,
            modelType: modelType,
            specProcessor: specProcessor,
            specRam: specRam,
            specStorage: specStorage,
            specOther: specOther,
            condition: condition,
            entryDate: entryDate,
            expiryDate: expiryDate,
            purchasePrice: purchasePrice,
            salePrice: salePrice,
            stock: stock,
            minStock: minStock,
            supplier: supplier,
            rackLocation: rackLocation,
            photoPath: photoPath,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ItemsTable, Item>(table),
                    $$ItemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {serialNumbersRefs = false, stockTransactionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (serialNumbersRefs) db.serialNumbers,
                if (stockTransactionsRefs) db.stockTransactions
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (serialNumbersRefs)
                    await $_getPrefetchedDataByColumns<Item, $ItemsTable,
                            SerialNumber, $SerialNumbersTable>(
                        currentTable: table,
                        referencedTable:
                            $$ItemsTableReferences._serialNumbersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ItemsTableReferences(db, table, p0)
                                .serialNumbersRefs,
                        currentColumn: 'id',
                        referencedColumn: 'item_id',
                        typedResults: items),
                  if (stockTransactionsRefs)
                    await $_getPrefetchedDataByColumns<Item, $ItemsTable,
                            StockTransaction, $StockTransactionsTable>(
                        currentTable: table,
                        referencedTable: $$ItemsTableReferences
                            ._stockTransactionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ItemsTableReferences(db, table, p0)
                                .stockTransactionsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'item_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ItemsTable,
    Item,
    $$ItemsTableFilterComposer,
    $$ItemsTableOrderingComposer,
    $$ItemsTableAnnotationComposer,
    $$ItemsTableCreateCompanionBuilder,
    $$ItemsTableUpdateCompanionBuilder,
    (Item, $$ItemsTableReferences),
    Item,
    PrefetchHooks Function(
        {bool serialNumbersRefs, bool stockTransactionsRefs})>;
typedef $$SerialNumbersTableCreateCompanionBuilder = SerialNumbersCompanion
    Function({
  Value<int> id,
  required int itemId,
  required String serialNumber,
  Value<String> status,
  required DateTime dateIn,
  Value<DateTime?> dateOut,
  Value<int?> inTransactionId,
  Value<int?> outTransactionId,
  Value<String> notes,
});
typedef $$SerialNumbersTableUpdateCompanionBuilder = SerialNumbersCompanion
    Function({
  Value<int> id,
  Value<int> itemId,
  Value<String> serialNumber,
  Value<String> status,
  Value<DateTime> dateIn,
  Value<DateTime?> dateOut,
  Value<int?> inTransactionId,
  Value<int?> outTransactionId,
  Value<String> notes,
});

final class $$SerialNumbersTableReferences
    extends BaseReferences<_$AppDatabase, $SerialNumbersTable, SerialNumber> {
  $$SerialNumbersTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ItemsTable _itemIdTable(_$AppDatabase db) =>
      db.items.createAlias('serial_numbers__item_id__items__id');

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<int>('item_id')!;

    final manager = $$ItemsTableTableManager($_db, $_db.items)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SerialNumbersTableFilterComposer
    extends Composer<_$AppDatabase, $SerialNumbersTable> {
  $$SerialNumbersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serialNumber => $composableBuilder(
      column: $table.serialNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateIn => $composableBuilder(
      column: $table.dateIn, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateOut => $composableBuilder(
      column: $table.dateOut, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get inTransactionId => $composableBuilder(
      column: $table.inTransactionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get outTransactionId => $composableBuilder(
      column: $table.outTransactionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.itemId,
        referencedTable: $db.items,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ItemsTableFilterComposer(
              $db: $db,
              $table: $db.items,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SerialNumbersTableOrderingComposer
    extends Composer<_$AppDatabase, $SerialNumbersTable> {
  $$SerialNumbersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serialNumber => $composableBuilder(
      column: $table.serialNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateIn => $composableBuilder(
      column: $table.dateIn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateOut => $composableBuilder(
      column: $table.dateOut, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get inTransactionId => $composableBuilder(
      column: $table.inTransactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get outTransactionId => $composableBuilder(
      column: $table.outTransactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.itemId,
        referencedTable: $db.items,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ItemsTableOrderingComposer(
              $db: $db,
              $table: $db.items,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SerialNumbersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SerialNumbersTable> {
  $$SerialNumbersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serialNumber => $composableBuilder(
      column: $table.serialNumber, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get dateIn =>
      $composableBuilder(column: $table.dateIn, builder: (column) => column);

  GeneratedColumn<DateTime> get dateOut =>
      $composableBuilder(column: $table.dateOut, builder: (column) => column);

  GeneratedColumn<int> get inTransactionId => $composableBuilder(
      column: $table.inTransactionId, builder: (column) => column);

  GeneratedColumn<int> get outTransactionId => $composableBuilder(
      column: $table.outTransactionId, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.itemId,
        referencedTable: $db.items,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.items,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SerialNumbersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SerialNumbersTable,
    SerialNumber,
    $$SerialNumbersTableFilterComposer,
    $$SerialNumbersTableOrderingComposer,
    $$SerialNumbersTableAnnotationComposer,
    $$SerialNumbersTableCreateCompanionBuilder,
    $$SerialNumbersTableUpdateCompanionBuilder,
    (SerialNumber, $$SerialNumbersTableReferences),
    SerialNumber,
    PrefetchHooks Function({bool itemId})> {
  $$SerialNumbersTableTableManager(_$AppDatabase db, $SerialNumbersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SerialNumbersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SerialNumbersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SerialNumbersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> itemId = const Value.absent(),
            Value<String> serialNumber = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime> dateIn = const Value.absent(),
            Value<DateTime?> dateOut = const Value.absent(),
            Value<int?> inTransactionId = const Value.absent(),
            Value<int?> outTransactionId = const Value.absent(),
            Value<String> notes = const Value.absent(),
          }) =>
              SerialNumbersCompanion(
            id: id,
            itemId: itemId,
            serialNumber: serialNumber,
            status: status,
            dateIn: dateIn,
            dateOut: dateOut,
            inTransactionId: inTransactionId,
            outTransactionId: outTransactionId,
            notes: notes,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int itemId,
            required String serialNumber,
            Value<String> status = const Value.absent(),
            required DateTime dateIn,
            Value<DateTime?> dateOut = const Value.absent(),
            Value<int?> inTransactionId = const Value.absent(),
            Value<int?> outTransactionId = const Value.absent(),
            Value<String> notes = const Value.absent(),
          }) =>
              SerialNumbersCompanion.insert(
            id: id,
            itemId: itemId,
            serialNumber: serialNumber,
            status: status,
            dateIn: dateIn,
            dateOut: dateOut,
            inTransactionId: inTransactionId,
            outTransactionId: outTransactionId,
            notes: notes,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SerialNumbersTable, SerialNumber>(table),
                    $$SerialNumbersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({itemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (itemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.itemId,
                    referencedTable:
                        $$SerialNumbersTableReferences._itemIdTable(db),
                    referencedColumn:
                        $$SerialNumbersTableReferences._itemIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SerialNumbersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SerialNumbersTable,
    SerialNumber,
    $$SerialNumbersTableFilterComposer,
    $$SerialNumbersTableOrderingComposer,
    $$SerialNumbersTableAnnotationComposer,
    $$SerialNumbersTableCreateCompanionBuilder,
    $$SerialNumbersTableUpdateCompanionBuilder,
    (SerialNumber, $$SerialNumbersTableReferences),
    SerialNumber,
    PrefetchHooks Function({bool itemId})>;
typedef $$StockTransactionsTableCreateCompanionBuilder
    = StockTransactionsCompanion Function({
  Value<int> id,
  required int itemId,
  required int userId,
  required String type,
  required int quantity,
  required int stockBefore,
  required int stockAfter,
  required DateTime transactionDate,
  Value<int> unitPrice,
  Value<String> partyName,
  Value<String?> outReason,
  Value<String> serialNumbersJson,
  Value<int?> referenceTransactionId,
  Value<String> notes,
  Value<DateTime> createdAt,
});
typedef $$StockTransactionsTableUpdateCompanionBuilder
    = StockTransactionsCompanion Function({
  Value<int> id,
  Value<int> itemId,
  Value<int> userId,
  Value<String> type,
  Value<int> quantity,
  Value<int> stockBefore,
  Value<int> stockAfter,
  Value<DateTime> transactionDate,
  Value<int> unitPrice,
  Value<String> partyName,
  Value<String?> outReason,
  Value<String> serialNumbersJson,
  Value<int?> referenceTransactionId,
  Value<String> notes,
  Value<DateTime> createdAt,
});

final class $$StockTransactionsTableReferences extends BaseReferences<
    _$AppDatabase, $StockTransactionsTable, StockTransaction> {
  $$StockTransactionsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ItemsTable _itemIdTable(_$AppDatabase db) =>
      db.items.createAlias('stock_transactions__item_id__items__id');

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<int>('item_id')!;

    final manager = $$ItemsTableTableManager($_db, $_db.items)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $UsersTable _userIdTable(_$AppDatabase db) =>
      db.users.createAlias('stock_transactions__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StockTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $StockTransactionsTable> {
  $$StockTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stockBefore => $composableBuilder(
      column: $table.stockBefore, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stockAfter => $composableBuilder(
      column: $table.stockAfter, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get transactionDate => $composableBuilder(
      column: $table.transactionDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get unitPrice => $composableBuilder(
      column: $table.unitPrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get partyName => $composableBuilder(
      column: $table.partyName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get outReason => $composableBuilder(
      column: $table.outReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serialNumbersJson => $composableBuilder(
      column: $table.serialNumbersJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get referenceTransactionId => $composableBuilder(
      column: $table.referenceTransactionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.itemId,
        referencedTable: $db.items,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ItemsTableFilterComposer(
              $db: $db,
              $table: $db.items,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StockTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $StockTransactionsTable> {
  $$StockTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stockBefore => $composableBuilder(
      column: $table.stockBefore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stockAfter => $composableBuilder(
      column: $table.stockAfter, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get transactionDate => $composableBuilder(
      column: $table.transactionDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get unitPrice => $composableBuilder(
      column: $table.unitPrice, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get partyName => $composableBuilder(
      column: $table.partyName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get outReason => $composableBuilder(
      column: $table.outReason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serialNumbersJson => $composableBuilder(
      column: $table.serialNumbersJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get referenceTransactionId => $composableBuilder(
      column: $table.referenceTransactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.itemId,
        referencedTable: $db.items,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ItemsTableOrderingComposer(
              $db: $db,
              $table: $db.items,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StockTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockTransactionsTable> {
  $$StockTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get stockBefore => $composableBuilder(
      column: $table.stockBefore, builder: (column) => column);

  GeneratedColumn<int> get stockAfter => $composableBuilder(
      column: $table.stockAfter, builder: (column) => column);

  GeneratedColumn<DateTime> get transactionDate => $composableBuilder(
      column: $table.transactionDate, builder: (column) => column);

  GeneratedColumn<int> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<String> get partyName =>
      $composableBuilder(column: $table.partyName, builder: (column) => column);

  GeneratedColumn<String> get outReason =>
      $composableBuilder(column: $table.outReason, builder: (column) => column);

  GeneratedColumn<String> get serialNumbersJson => $composableBuilder(
      column: $table.serialNumbersJson, builder: (column) => column);

  GeneratedColumn<int> get referenceTransactionId => $composableBuilder(
      column: $table.referenceTransactionId, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.itemId,
        referencedTable: $db.items,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.items,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StockTransactionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StockTransactionsTable,
    StockTransaction,
    $$StockTransactionsTableFilterComposer,
    $$StockTransactionsTableOrderingComposer,
    $$StockTransactionsTableAnnotationComposer,
    $$StockTransactionsTableCreateCompanionBuilder,
    $$StockTransactionsTableUpdateCompanionBuilder,
    (StockTransaction, $$StockTransactionsTableReferences),
    StockTransaction,
    PrefetchHooks Function({bool itemId, bool userId})> {
  $$StockTransactionsTableTableManager(
      _$AppDatabase db, $StockTransactionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockTransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockTransactionsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> itemId = const Value.absent(),
            Value<int> userId = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<int> quantity = const Value.absent(),
            Value<int> stockBefore = const Value.absent(),
            Value<int> stockAfter = const Value.absent(),
            Value<DateTime> transactionDate = const Value.absent(),
            Value<int> unitPrice = const Value.absent(),
            Value<String> partyName = const Value.absent(),
            Value<String?> outReason = const Value.absent(),
            Value<String> serialNumbersJson = const Value.absent(),
            Value<int?> referenceTransactionId = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              StockTransactionsCompanion(
            id: id,
            itemId: itemId,
            userId: userId,
            type: type,
            quantity: quantity,
            stockBefore: stockBefore,
            stockAfter: stockAfter,
            transactionDate: transactionDate,
            unitPrice: unitPrice,
            partyName: partyName,
            outReason: outReason,
            serialNumbersJson: serialNumbersJson,
            referenceTransactionId: referenceTransactionId,
            notes: notes,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int itemId,
            required int userId,
            required String type,
            required int quantity,
            required int stockBefore,
            required int stockAfter,
            required DateTime transactionDate,
            Value<int> unitPrice = const Value.absent(),
            Value<String> partyName = const Value.absent(),
            Value<String?> outReason = const Value.absent(),
            Value<String> serialNumbersJson = const Value.absent(),
            Value<int?> referenceTransactionId = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              StockTransactionsCompanion.insert(
            id: id,
            itemId: itemId,
            userId: userId,
            type: type,
            quantity: quantity,
            stockBefore: stockBefore,
            stockAfter: stockAfter,
            transactionDate: transactionDate,
            unitPrice: unitPrice,
            partyName: partyName,
            outReason: outReason,
            serialNumbersJson: serialNumbersJson,
            referenceTransactionId: referenceTransactionId,
            notes: notes,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$StockTransactionsTable, StockTransaction>(
                        table),
                    $$StockTransactionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({itemId = false, userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (itemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.itemId,
                    referencedTable:
                        $$StockTransactionsTableReferences._itemIdTable(db),
                    referencedColumn:
                        $$StockTransactionsTableReferences._itemIdTable(db).id,
                  ) as T;
                }
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$StockTransactionsTableReferences._userIdTable(db),
                    referencedColumn:
                        $$StockTransactionsTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$StockTransactionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StockTransactionsTable,
    StockTransaction,
    $$StockTransactionsTableFilterComposer,
    $$StockTransactionsTableOrderingComposer,
    $$StockTransactionsTableAnnotationComposer,
    $$StockTransactionsTableCreateCompanionBuilder,
    $$StockTransactionsTableUpdateCompanionBuilder,
    (StockTransaction, $$StockTransactionsTableReferences),
    StockTransaction,
    PrefetchHooks Function({bool itemId, bool userId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$SerialNumbersTableTableManager get serialNumbers =>
      $$SerialNumbersTableTableManager(_db, _db.serialNumbers);
  $$StockTransactionsTableTableManager get stockTransactions =>
      $$StockTransactionsTableTableManager(_db, _db.stockTransactions);
}
