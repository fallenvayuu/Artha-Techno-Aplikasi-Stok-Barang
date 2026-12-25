import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../constants/app_constants.dart';
import '../database/app_database.dart';
import '../utils/formatters.dart';
import 'background_monitor_service.dart';

/// Provider status aktif/nonaktif notifikasi pop-up latar belakang.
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
      await BackgroundMonitorService.start();
    } else {
      await BackgroundMonitorService.stop();
    }
    await NotificationService.instance.setEnabled(value);
    if (mounted) state = value;
  }
}

/// Layanan notifikasi pop-up (heads-up banner ala WhatsApp) prioritas tinggi
/// yang langsung tampil tanpa delay — baik sebelum login PIN, saat Admin/Karyawan,
/// di latar belakang, maupun saat layar terkunci/mati.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _prefEnabled = 'notif_enabled';
  static const String _prefLastWarrantySummaryDate =
      'notif_last_warranty_summary_date_v2';
  static const String _prefScheduledIds = 'notif_scheduled_warranty_ids_v2';

  // Gunakan ID channel v2 agar Android membuat ulang channel dengan importance MAX,
  // getar kuat, LED, suara, dan visibilitas layar kunci penuh.
  static const String _channelStockInId = 'artha_stock_in_v2';
  static const String _channelStockOutId = 'artha_stock_out_v2';
  static const String _channelWarrantyId = 'artha_warranty_v2';

  static const int _warrantySummaryId = 19001;
  static const int _testNotificationId = 19999;

  static final Int64List _vibrationPattern =
      Int64List.fromList([0, 300, 120, 300]);

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get _isAndroidSupported => !Platform.environment.containsKey('FLUTTER_TEST') && Platform.isAndroid;

  /// Inisialisasi plugin notifikasi, timezone, dan channel prioritas maksimal.
  Future<void> initialize() async {
    if (_initialized || !_isAndroidSupported) return;

    try {
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const androidSettings =
        AndroidInitializationSettings('ic_stat_notification');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          _channelStockInId,
          'Barang Masuk (Instan)',
          description:
              'Pop-up instan tanpa delay saat barang masuk (termasuk layar terkunci).',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          vibrationPattern: _vibrationPattern,
          enableLights: true,
          ledColor: const Color(0xFF15803D),
          showBadge: true,
        ),
      );
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          _channelStockOutId,
          'Barang Keluar & Terjual (Instan)',
          description:
              'Pop-up instan tanpa delay saat barang keluar/terjual (termasuk layar terkunci).',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          vibrationPattern: _vibrationPattern,
          enableLights: true,
          ledColor: const Color(0xFFB91C1C),
          showBadge: true,
        ),
      );
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          _channelWarrantyId,
          'Peringatan Garansi / Expired (Instan)',
          description:
              'Pengingat instan & tepat waktu saat masa garansi/expired hampir habis.',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          vibrationPattern: _vibrationPattern,
          enableLights: true,
          ledColor: const Color(0xFFB45309),
          showBadge: true,
        ),
      );
    }

    _initialized = true;
  }

  /// Meminta izin notifikasi runtime (Android 13+) & izin alarm tepat waktu.
  Future<bool> requestPermission() async {
    if (!_isAndroidSupported) return false;
    await initialize();

    var status = await Permission.notification.status;
    if (!status.isGranted) {
      status = await Permission.notification.request();
    }

    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestExactAlarmsPermission();
      await androidPlugin?.requestFullScreenIntentPermission();
    } catch (_) {}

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
    required Color ledColor,
  }) {
    return AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      icon: 'ic_stat_notification',
      color: const Color(0xFF1098DB),
      largeIcon: const DrawableResourceAndroidBitmap('ic_notification_large'),
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      vibrationPattern: _vibrationPattern,
      enableLights: true,
      ledColor: ledColor,
      ledOnMs: 600,
      ledOffMs: 400,
      fullScreenIntent: true,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.alarm,
      channelShowBadge: true,
      ticker: title,
      subText: subText,
      autoCancel: true,
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
        summaryText: subText,
      ),
    );
  }

  Future<void> _showImmediate({
    required int id,
    required String title,
    required String body,
    required NotificationDetails details,
  }) async {
    // Nyalakan layar sebentar (3 detik) bila layar sedang mati agar pop-up langsung terlihat.
    await BackgroundMonitorService.wakeScreen();
    await _plugin.show(id, title, body, details);
  }

  /// Notifikasi pop-up instan saat Barang Masuk (atau stok awal barang baru).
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
        channelName: 'Barang Masuk (Instan)',
        channelDescription: 'Pop-up instan saat ada barang masuk.',
        title: title,
        body: body,
        subText: AppConstants.appName,
        ledColor: const Color(0xFF15803D),
      ),
    );

    final id = DateTime.now().millisecondsSinceEpoch.remainder(100000) + 1000;
    await _showImmediate(id: id, title: title, body: body, details: details);
  }

  /// Notifikasi pop-up instan saat Barang Keluar / Terjual.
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
        channelName: 'Barang Keluar & Terjual (Instan)',
        channelDescription: 'Pop-up instan saat barang keluar/terjual.',
        title: title,
        body: body,
        subText: AppConstants.appName,
        ledColor: const Color(0xFFB91C1C),
      ),
    );

    final id = DateTime.now().millisecondsSinceEpoch.remainder(100000) + 1000;
    await _showImmediate(id: id, title: title, body: body, details: details);
  }

  /// Sinkronkan pengingat garansi/expired terjadwal tepat waktu
  /// (H-30, H-7, H-1, Hari H pukul 09:00 WIB) dan tampilkan ringkasan segera bila diminta.
  Future<void> syncWarrantyReminders(
    List<Item> items, {
    bool showImmediateSummary = false,
    bool forceImmediate = false,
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
            channelName: 'Peringatan Garansi / Expired (Instan)',
            channelDescription:
                'Pengingat tepat waktu garansi barang hampir habis.',
            title: title,
            body: body,
            subText: AppConstants.appName,
            ledColor: const Color(0xFFB45309),
          ),
        );

        try {
          await _plugin.zonedSchedule(
            notifId,
            title,
            body,
            tz.TZDateTime.from(triggerDateTime, tz.local),
            details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
          scheduledIds.add(notifId.toString());
        } catch (_) {
          // Fallback jika izin exact alarm ditolak pengguna.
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
    }

    await prefs.setStringList(_prefScheduledIds, scheduledIds);

    if (showImmediateSummary && expiringNow.isNotEmpty) {
      final todayKey = '${today.year}-${today.month}-${today.day}';
      final lastShown = prefs.getString(_prefLastWarrantySummaryDate);
      if (forceImmediate || lastShown != todayKey) {
        await showWarrantySummaryNow(expiringNow);
        await prefs.setString(_prefLastWarrantySummaryDate, todayKey);
      }
    }
  }

  /// Menampilkan pop-up instan untuk barang yang garansi/expired-nya hampir habis atau sudah lewat.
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
        ? 'Garansi / Expired: ${first.name}'
        : '$count Barang Garansi Mau Habis';
    final body = count == 1
        ? '${first.name} (${first.stock} unit) berakhir $statusLabel (${AppFormatters.date(first.expiryDate!)}).'
        : 'Terdekat: ${first.name} ($statusLabel). Ketuk aplikasi untuk cek daftar lengkap.';

    final details = NotificationDetails(
      android: _buildHeadsUpDetails(
        channelId: _channelWarrantyId,
        channelName: 'Peringatan Garansi / Expired (Instan)',
        channelDescription: 'Pengingat garansi barang hampir habis.',
        title: title,
        body: body,
        subText: AppConstants.appName,
        ledColor: const Color(0xFFB45309),
      ),
    );

    await _showImmediate(
      id: _warrantySummaryId,
      title: title,
      body: body,
      details: details,
    );
  }

  /// Mengirim notifikasi uji coba untuk langsung mengecek pop-up & layar kunci.
  Future<void> sendTestNotification({required UserRole role}) async {
    if (!_isAndroidSupported) return;
    await requestPermission();

    final title = 'Tes Notifikasi Instan (${role.label})';
    const body =
        'Notifikasi pop-up CV Artha Techno aktif tanpa delay (termasuk latar belakang & layar terkunci)!';

    final details = NotificationDetails(
      android: _buildHeadsUpDetails(
        channelId: _channelStockInId,
        channelName: 'Barang Masuk (Instan)',
        channelDescription: 'Tes notifikasi pop-up CV Artha Techno.',
        title: title,
        body: body,
        subText: AppConstants.appName,
        ledColor: const Color(0xFF15803D),
      ),
    );

    await _showImmediate(
      id: _testNotificationId,
      title: title,
      body: body,
      details: details,
    );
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
