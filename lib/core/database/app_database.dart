import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../constants/app_constants.dart';
import '../utils/security_utils.dart';

part 'app_database.g.dart';

/// Tabel pengguna untuk login PIN (Admin & Karyawan).
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 2, max: 80)();
  TextColumn get role => text()(); // admin | karyawan
  TextColumn get pinHash => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Tabel master data barang.
class Items extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get barcode => text().withLength(min: 1, max: 100).unique()();
  TextColumn get name => text().withLength(min: 1, max: 150)();
  TextColumn get category => text()(); // Laptop | PC | Printer | Aksesori | Sparepart
  TextColumn get brand => text().withDefault(const Constant(''))();
  TextColumn get modelType => text().withDefault(const Constant(''))();
  TextColumn get specProcessor => text().withDefault(const Constant(''))();
  TextColumn get specRam => text().withDefault(const Constant(''))();
  TextColumn get specStorage => text().withDefault(const Constant(''))();
  TextColumn get specOther => text().withDefault(const Constant(''))();
  TextColumn get condition => text()(); // Baru | Bekas | Refurbished | Rusak
  DateTimeColumn get entryDate => dateTime()();
  DateTimeColumn get expiryDate => dateTime().nullable()();
  IntColumn get purchasePrice => integer().withDefault(const Constant(0))();
  IntColumn get salePrice => integer().withDefault(const Constant(0))();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  IntColumn get minStock => integer().withDefault(const Constant(1))();
  TextColumn get supplier => text().withDefault(const Constant(''))();
  TextColumn get rackLocation => text().withDefault(const Constant(''))();
  TextColumn get photoPath => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Tabel nomor seri per unit (wajib untuk Laptop, PC, dan Printer).
class SerialNumbers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get itemId =>
      integer().references(Items, #id, onDelete: KeyAction.restrict)();
  TextColumn get serialNumber => text().withLength(min: 1, max: 120)();
  TextColumn get status =>
      text().withDefault(const Constant('tersedia'))(); // tersedia | terjual | retur | rusak | dipakai_toko | koreksi_keluar
  DateTimeColumn get dateIn => dateTime()();
  DateTimeColumn get dateOut => dateTime().nullable()();
  IntColumn get inTransactionId => integer().nullable()();
  IntColumn get outTransactionId => integer().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {itemId, serialNumber},
      ];
}

/// Tabel riwayat transaksi stok (append-only / tidak pernah dihapus).
class StockTransactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get itemId =>
      integer().references(Items, #id, onDelete: KeyAction.restrict)();
  IntColumn get userId =>
      integer().references(Users, #id, onDelete: KeyAction.restrict)();
  TextColumn get type =>
      text()(); // masuk | keluar | koreksi_masuk | koreksi_keluar
  IntColumn get quantity => integer()();
  IntColumn get stockBefore => integer()();
  IntColumn get stockAfter => integer()();
  DateTimeColumn get transactionDate => dateTime()();
  IntColumn get unitPrice => integer().withDefault(const Constant(0))();
  TextColumn get partyName =>
      text().withDefault(const Constant(''))(); // Supplier (masuk) / Pembeli atau tujuan (keluar)
  TextColumn get outReason =>
      text().nullable()(); // terjual | retur | rusak | dipakai_toko
  TextColumn get serialNumbersJson =>
      text().withDefault(const Constant('[]'))(); // Daftar SN terkait transaksi
  IntColumn get referenceTransactionId =>
      integer().nullable()(); // Diisi saat koreksi merujuk transaksi lain
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Mendapatkan path file SQLite lokal aplikasi.
Future<File> getDatabaseFile() async {
  final dir = await getApplicationDocumentsDirectory();
  return File(p.join(dir.path, AppConstants.dbFileName));
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final file = await getDatabaseFile();
    return NativeDatabase.createInBackground(
      file,
      setup: (rawDb) {
        rawDb.execute('PRAGMA foreign_keys = ON;');
        rawDb.execute('PRAGMA journal_mode = WAL;');
      },
    );
  });
}

@DriftDatabase(tables: [Users, Items, SerialNumbers, StockTransactions])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultUsers();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
          final existingUsers = await select(users).get();
          if (existingUsers.isEmpty) {
            await _seedDefaultUsers();
          }
        },
      );

  Future<void> _seedDefaultUsers() async {
    await batch((b) {
      b.insertAll(users, [
        UsersCompanion.insert(
          name: 'Admin Toko',
          role: UserRole.admin.code,
          pinHash: SecurityUtils.hashPin(AppConstants.defaultAdminPin),
        ),
        UsersCompanion.insert(
          name: 'Karyawan',
          role: UserRole.karyawan.code,
          pinHash: SecurityUtils.hashPin(AppConstants.defaultStaffPin),
        ),
      ]);
    });
  }

  /// Menyamakan WAL ke file database utama sebelum backup.
  Future<void> flushForBackup() async {
    await customStatement('PRAGMA wal_checkpoint(FULL);');
  }
}
