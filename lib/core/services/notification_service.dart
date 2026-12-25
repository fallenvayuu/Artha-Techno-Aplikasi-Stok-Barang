import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../constants/app_constants.dart';
import '../database/app_database.dart';
import '../utils/formatters.dart';

/// Provider status aktif/nonaktif notifikasi pop-up lokal.
final notificationsEnabledProvider =
    StateNotifierProvider<NotificationsEnabledNotifier, bool>((ref) {
  return NotificationsEnabledNotifier();
});

class NotificationsEnabledNotifier extends StateNotifier<bool> {
  NotificationsEnabledNotifier() : super(true) {
    _load();
  }

  Future<void> _load() async {
    final enabled = await NotificationService.instance.isEnabled();
    if (mounted) state = enabled;
  }

  Future<void> setEnabled(bool value) async {
    if (value) {
      await NotificationService.instance.requestPermission();
    }
    await NotificationService.instance.setEnabled(value);
    if (mounted) state = value;
  }
}

/// Layanan notifikasi pop-up (heads-up banner ala WhatsApp) untuk Android.
/// Bekerja 100% offline dengan `flutter_local_notifications` dan mendukung
/// pengingat terjadwal di latar belakang untuk garansi/expired yang akan habis.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _prefEnabled = 'notif_enabled';
  static const String _prefLastWarrantySummaryDate =
      'notif_last_warranty_summary_date';
  static const String _prefScheduledIds = 'notif_scheduled_warranty_ids';

  static const String _channelStockInId = 'artha_stock_in';
  static const String _channelStockOutId = 'artha_stock_out';
  static const String _channelWarrantyId = 'artha_warranty';

  static const int _warrantySummaryId = 19001;
  static const int _testNotificationId = 19999;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get _isAndroidSupported => !kIsWeb && Platform.isAndroid;

  /// Inisialisasi plugin notifikasi, timezone, dan channel prioritas tinggi.
  Future<void> initialize() async {
    if (_initialized || !_isAndroidSupported) return;

    try {
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelStockInId,
          'Barang Masuk',
          description:
              'Notifikasi pop-up saat ada barang masuk atau stok awal baru.',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelStockOutId,
          'Barang Keluar & Terjual',
          description:
              'Notifikasi pop-up saat barang keluar, terjual, retur, atau rusak.',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelWarrantyId,
          'Peringatan Garansi / Expired',
          description:
              'Pengingat latar belakang ketika masa garansi atau expired barang hampir habis.',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
    }

    _initialized = true;
  }

  /// Meminta izin notifikasi runtime (wajib pada Android 13+).
  Future<bool> requestPermission() async {
    if (!_isAndroidSupported) return false;
    await initialize();

    var status = await Permission.notification.status;
    if (!status.isGranted) {
      status = await Permission.notification.request();
    }
    return status.isGranted;
  }

  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefEnabled) ?? true;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefEnabled, enabled);
    if (!enabled) {
      await _cancelScheduledWarrantyNotifications();
    }
  }

  AndroidNotificationDetails _buildHeadsUpDetails({
    required String channelId,
    required String channelName,
    required String channelDescription,
    required String title,
    required String body,
    required String subText,
  }) {
    return AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.message,
      ticker: title,
      subText: subText,
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
        summaryText: subText,
      ),
    );
  }

  /// Notifikasi pop-up saat Barang Masuk (atau stok awal barang baru).
  Future<void> showStockInNotification({
    required String itemName,
    required int quantity,
    required int newStock,
    required String actorName,
    required UserRole actorRole,
    String supplier = '',
    int? unitPurchasePrice,
    bool showPurchasePrice = true,
    bool isNewItem = false,
  }) async {
    if (!_isAndroidSupported || !await isEnabled()) return;
    await initialize();

    final title = isNewItem
        ? 'Barang Baru Masuk (+$quantity)'
        : 'Barang Masuk (+$quantity unit)';

    final buffer = StringBuffer('$itemName • Stok kini: $newStock unit');
    if (supplier.trim().isNotEmpty) {
      buffer.write('\nSupplier: ${supplier.trim()}');
    }
    if (showPurchasePrice &&
        unitPurchasePrice != null &&
        unitPurchasePrice > 0) {
      buffer.write(
        '\nModal: ${AppFormatters.rupiah(unitPurchasePrice * quantity)}',
      );
    }
    buffer.write('\nOleh: $actorName (${actorRole.label})');

    final body = buffer.toString();
    final details = NotificationDetails(
      android: _buildHeadsUpDetails(
        channelId: _channelStockInId,
        channelName: 'Barang Masuk',
        channelDescription: 'Notifikasi pop-up saat ada barang masuk.',
        title: title,
        body: body,
        subText: AppConstants.appName,
      ),
    );

    final id = DateTime.now().millisecondsSinceEpoch.remainder(100000) + 1000;
    await _plugin.show(id, title, body, details);
  }

  /// Notifikasi pop-up saat Barang Keluar / Terjual.
  Future<void> showStockOutNotification({
    required String itemName,
    required int quantity,
    required int remainingStock,
    required OutReason reason,
    required String actorName,
    required UserRole actorRole,
    String buyerOrDestination = '',
    int salePricePerUnit = 0,
  }) async {
    if (!_isAndroidSupported || !await isEnabled()) return;
    await initialize();

    final isSold = reason == OutReason.terjual;
    final title = isSold
        ? 'Barang Terjual (-$quantity unit)'
        : 'Barang Keluar • ${reason.label} (-$quantity)';

    final buffer = StringBuffer('$itemName • Sisa stok: $remainingStock unit');
    if (buyerOrDestination.trim().isNotEmpty) {
      buffer.write('\nTujuan: ${buyerOrDestination.trim()}');
    }
    if (salePricePerUnit > 0) {
      buffer.write(
        '\nTotal: ${AppFormatters.rupiah(salePricePerUnit * quantity)}',
      );
    }
    buffer.write('\nOleh: $actorName (${actorRole.label})');

    final body = buffer.toString();
    final details = NotificationDetails(
      android: _buildHeadsUpDetails(
        channelId: _channelStockOutId,
        channelName: 'Barang Keluar & Terjual',
        channelDescription: 'Notifikasi pop-up saat barang keluar/terjual.',
        title: title,
        body: body,
        subText: AppConstants.appName,
      ),
    );

    final id = DateTime.now().millisecondsSinceEpoch.remainder(100000) + 1000;
    await _plugin.show(id, title, body, details);
  }

  /// Sinkronkan pengingat garansi/expired terjadwal di latar belakang
  /// (H-30, H-7, H-1, dan Hari H pukul 09:00 WIB) dan opsional tampilkan ringkasan hari ini.
  Future<void> syncWarrantyReminders(
    List<Item> items, {
    bool showImmediateSummary = false,
  }) async {
    if (!_isAndroidSupported || !await isEnabled()) return;
    await initialize();

    await _cancelScheduledWarrantyNotifications();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final warningCutoff =
        today.add(const Duration(days: AppConstants.expiryWarningDays));

    final expiringNow = <Item>[];
    final scheduledIds = <String>[];
    final prefs = await SharedPreferences.getInstance();

    const milestones = [30, 7, 1, 0];

    for (final item in items) {
      final expiry = item.expiryDate;
      if (expiry == null || item.stock <= 0) continue;

      final expiryDay = DateTime(expiry.year, expiry.month, expiry.day);
      if (!expiryDay.isAfter(warningCutoff)) {
        expiringNow.add(item);
      }

      // Jadwalkan notifikasi pop-up latar belakang jam 09:00 WIB pada H-30, H-7, H-1, H-0.
      for (final daysBefore in milestones) {
        final triggerDay = expiryDay.subtract(Duration(days: daysBefore));
        final triggerDateTime = DateTime(
          triggerDay.year,
          triggerDay.month,
          triggerDay.day,
          9,
          0,
        );
        if (!triggerDateTime.isAfter(now)) continue;

        final notifId = 20000 + ((item.id * 10 + daysBefore) % 19000);
        final title = daysBefore == 0
            ? 'Garansi / Expired Berakhir Hari Ini'
            : 'Garansi Mau Habis (H-$daysBefore)';
        final body =
            '${item.name} (${item.stock} unit) • Berakhir ${AppFormatters.date(expiryDay)}';

        final details = NotificationDetails(
          android: _buildHeadsUpDetails(
            channelId: _channelWarrantyId,
            channelName: 'Peringatan Garansi / Expired',
            channelDescription:
                'Pengingat latar belakang garansi barang hampir habis.',
            title: title,
            body: body,
            subText: AppConstants.appName,
          ),
        );

        try {
          await _plugin.zonedSchedule(
            notifId,
            title,
            body,
            tz.TZDateTime.from(triggerDateTime, tz.local),
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
          scheduledIds.add(notifId.toString());
        } catch (e) {
          debugPrint('Gagal menjadwalkan notifikasi garansi: $e');
        }
      }
    }

    await prefs.setStringList(_prefScheduledIds, scheduledIds);

    // Tampilkan maksimal 1 ringkasan pop-up per hari saat pengguna membuka/login aplikasi.
    if (showImmediateSummary && expiringNow.isNotEmpty) {
      final todayKey = '${today.year}-${today.month}-${today.day}';
      final lastShown = prefs.getString(_prefLastWarrantySummaryDate);
      if (lastShown != todayKey) {
        await showWarrantySummaryNow(expiringNow);
        await prefs.setString(_prefLastWarrantySummaryDate, todayKey);
      }
    }
  }

  /// Menampilkan pop-up ringkasan barang yang garansi/expired-nya hampir habis.
  Future<void> showWarrantySummaryNow(List<Item> expiringItems) async {
    if (!_isAndroidSupported || expiringItems.isEmpty) return;
    await initialize();

    expiringItems.sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));
    final first = expiringItems.first;
    final today = DateTime.now();
    final diffDays = DateTime(
      first.expiryDate!.year,
      first.expiryDate!.month,
      first.expiryDate!.day,
    )
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
    final statusLabel = diffDays < 0
        ? 'lewat ${diffDays.abs()} hari'
        : (diffDays == 0 ? 'hari ini' : '$diffDays hari lagi');

    final count = expiringItems.length;
    final title = count == 1
        ? 'Garansi Mau Habis: ${first.name}'
        : '$count Barang Garansi Mau Habis';
    final body = count == 1
        ? '${first.name} (${first.stock} unit) berakhir $statusLabel (${AppFormatters.date(first.expiryDate!)}).'
        : 'Terdekat: ${first.name} ($statusLabel). Ketuk aplikasi untuk cek daftar lengkap.';

    final details = NotificationDetails(
      android: _buildHeadsUpDetails(
        channelId: _channelWarrantyId,
        channelName: 'Peringatan Garansi / Expired',
        channelDescription: 'Pengingat garansi barang hampir habis.',
        title: title,
        body: body,
        subText: AppConstants.appName,
      ),
    );

    await _plugin.show(_warrantySummaryId, title, body, details);
  }

  /// Mengirim notifikasi uji coba agar pengguna bisa langsung mengecek banner pop-up.
  Future<void> sendTestNotification({required UserRole role}) async {
    if (!_isAndroidSupported) return;
    await requestPermission();

    final title = 'Tes Notifikasi (${role.label})';
    const body =
        'Notifikasi pop-up CV Artha Techno aktif! Anda akan menerima pemberitahuan saat barang masuk, keluar/terjual, dan garansi mau habis.';

    final details = NotificationDetails(
      android: _buildHeadsUpDetails(
        channelId: _channelStockInId,
        channelName: 'Barang Masuk',
        channelDescription: 'Tes notifikasi pop-up CV Artha Techno.',
        title: title,
        body: body,
        subText: AppConstants.appName,
      ),
    );

    await _plugin.show(_testNotificationId, title, body, details);
  }

  Future<void> _cancelScheduledWarrantyNotifications() async {
    if (!_isAndroidSupported) return;
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_prefScheduledIds) ?? const [];
    for (final raw in ids) {
      final id = int.tryParse(raw);
      if (id != null) {
        await _plugin.cancel(id);
      }
    }
    await prefs.remove(_prefScheduledIds);
  }
}
