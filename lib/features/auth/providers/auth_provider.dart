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
    _syncAlarmsOnLogin();
    return true;
  }

  Future<void> _syncAlarmsOnLogin() async {
    try {
      await NotificationService.instance.requestPermission();
      final orders = await _ref.read(serviceDaoProvider).getActiveOrders();
      await NotificationService.instance.syncServiceAlarms(
        orders,
        showOverdueSummary: true,
      );
    } catch (_) {}
  }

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

final isAdminProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user != null && UserRole.fromCode(user.role) == UserRole.admin;
});

final allUsersProvider = StreamProvider<List<User>>((ref) {
  return ref.watch(userDaoProvider).watchAllUsers();
});

final activeUsersProvider = FutureProvider<List<User>>((ref) {
  return ref.watch(userDaoProvider).getActiveUsers();
});
