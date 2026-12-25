import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/services/notification_service.dart';

/// Pengguna yang sedang login saat ini.
class CurrentUserNotifier extends StateNotifier<User?> {
  CurrentUserNotifier(this._ref) : super(null);
  final Ref _ref;

  Future<bool> loginWithPin(String pin, {int? userId}) async {
    final dao = _ref.read(userDaoProvider);
    final user = await dao.authenticateByPin(pin, userId: userId);
    if (user == null) return false;
    state = user;
    // Minta izin notifikasi & sinkronkan pengingat garansi untuk Admin maupun Karyawan.
    _syncWarrantyOnLogin();
    return true;
  }

  Future<void> _syncWarrantyOnLogin() async {
    try {
      await NotificationService.instance.requestPermission();
      final items = await _ref.read(itemDaoProvider).getAllItems();
      await NotificationService.instance.syncWarrantyReminders(
        items,
        showImmediateSummary: true,
      );
    } catch (_) {
      // Abaikan agar proses login tidak pernah terhambat.
    }
  }

  /// Segarkan profil pengguna aktif (misal setelah ubah nama/role di Pengaturan).
  Future<void> refreshCurrentUser() async {
    final current = state;
    if (current == null) return;
    final fresh = await _ref.read(userDaoProvider).getUserById(current.id);
    if (fresh == null || !fresh.isActive) {
      state = null;
    } else {
      state = fresh;
    }
  }

  void logout() {
    state = null;
  }
}

final currentUserProvider = StateNotifierProvider<CurrentUserNotifier, User?>(
  (ref) => CurrentUserNotifier(ref),
);

/// Bernilai true jika pengguna yang login adalah Admin.
final isAdminProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user != null && UserRole.fromCode(user.role) == UserRole.admin;
});

/// Daftar seluruh pengguna (untuk halaman Kelola Pengguna).
final allUsersProvider = StreamProvider<List<User>>((ref) {
  return ref.watch(userDaoProvider).watchAllUsers();
});

/// Daftar pengguna aktif (untuk layar Login PIN).
final activeUsersProvider = FutureProvider<List<User>>((ref) {
  return ref.watch(userDaoProvider).getActiveUsers();
});
