import 'package:drift/drift.dart';

import '../app_database.dart';
import '../../constants/app_constants.dart';
import '../../utils/security_utils.dart';

/// Operasi database untuk manajemen pengguna dan autentikasi PIN.
class UserDao {
  UserDao(this._db);
  final AppDatabase _db;

  Future<List<User>> getAllUsers() {
    return (_db.select(_db.users)
          ..orderBy([
            (u) => OrderingTerm.desc(u.isActive),
            (u) => OrderingTerm.asc(u.role),
            (u) => OrderingTerm.asc(u.name),
          ]))
        .get();
  }

  Stream<List<User>> watchAllUsers() {
    return (_db.select(_db.users)
          ..orderBy([
            (u) => OrderingTerm.desc(u.isActive),
            (u) => OrderingTerm.asc(u.role),
            (u) => OrderingTerm.asc(u.name),
          ]))
        .watch();
  }

  Future<List<User>> getActiveUsers() {
    return (_db.select(_db.users)
          ..where((u) => u.isActive.equals(true))
          ..orderBy([(u) => OrderingTerm.asc(u.name)]))
        .get();
  }

  Future<User?> getUserById(int id) {
    return (_db.select(_db.users)..where((u) => u.id.equals(id)))
        .getSingleOrNull();
  }

  /// Login berdasarkan PIN (mencari pengguna aktif dengan hash PIN cocok).
  Future<User?> authenticateByPin(String pin, {int? userId}) async {
    final hash = SecurityUtils.hashPin(pin);
    final query = _db.select(_db.users)
      ..where((u) => u.isActive.equals(true) & u.pinHash.equals(hash));
    if (userId != null) {
      query.where((u) => u.id.equals(userId));
    }
    final matches = await query.get();
    if (matches.isEmpty) return null;
    return matches.first;
  }

  Future<int> createUser({
    required String name,
    required UserRole role,
    required String pin,
  }) async {
    final hash = SecurityUtils.hashPin(pin);
    final duplicate = await (_db.select(_db.users)
          ..where((u) => u.isActive.equals(true) & u.pinHash.equals(hash)))
        .getSingleOrNull();
    if (duplicate != null) {
      throw StateError(
        'PIN tersebut sudah dipakai pengguna aktif lain (${duplicate.name}). Gunakan PIN berbeda.',
      );
    }
    return _db.into(_db.users).insert(
          UsersCompanion.insert(
            name: name.trim(),
            role: role.code,
            pinHash: hash,
          ),
        );
  }

  Future<void> updateUser({
    required int userId,
    required String name,
    required UserRole role,
    required bool isActive,
    String? newPin,
  }) async {
    final target = await getUserById(userId);
    if (target == null) {
      throw StateError('Pengguna tidak ditemukan.');
    }

    // Pastikan selalu ada minimal 1 Admin aktif.
    final removingAdmin = target.role == UserRole.admin.code &&
        target.isActive &&
        (role != UserRole.admin || !isActive);
    if (removingAdmin) {
      final activeAdmins = await (_db.select(_db.users)
            ..where((u) =>
                u.role.equals(UserRole.admin.code) & u.isActive.equals(true)))
          .get();
      if (activeAdmins.length <= 1) {
        throw StateError('Minimal harus ada 1 Admin aktif di aplikasi.');
      }
    }

    String pinHash = target.pinHash;
    if (newPin != null && newPin.isNotEmpty) {
      pinHash = SecurityUtils.hashPin(newPin);
      final duplicate = await (_db.select(_db.users)
            ..where((u) =>
                u.isActive.equals(true) &
                u.pinHash.equals(pinHash) &
                u.id.isNotValue(userId)))
          .getSingleOrNull();
      if (duplicate != null) {
        throw StateError(
          'PIN tersebut sudah dipakai pengguna aktif lain (${duplicate.name}).',
        );
      }
    }

    await (_db.update(_db.users)..where((u) => u.id.equals(userId))).write(
      UsersCompanion(
        name: Value(name.trim()),
        role: Value(role.code),
        isActive: Value(isActive),
        pinHash: Value(pinHash),
      ),
    );
  }
}
