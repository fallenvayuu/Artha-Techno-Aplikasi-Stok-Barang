import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart' hide ServiceStatus;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../constants/app_constants.dart';
import '../database/app_database.dart';
import '../utils/formatters.dart';
import '../utils/service_alarm_helper.dart';
import 'background_monitor_service.dart';
import 'native_alarm_service.dart';

/// Provider status aktif/nonaktif notifikasi & alarm pop-up latar belakang.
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
    } else {
      await NativeAlarmService.instance.cancelAllServiceAlarms();
    }
    // Pastikan notifikasi permanen lama "Pemantau Aktif" selalu mati & bersih.
    await BackgroundMonitorService.stop();
    await NotificationService.instance.setEnabled(value);
    if (mounted) state = value;
  }
}

/// Layanan notifikasi pop-up instan untuk update servis & penghubung ke
/// engine alarm native (`AlarmManager.setAlarmClock` + `AlarmAlertActivity` bersuara).
/// Tidak pernah menampilkan notifikasi "sedang memantau" permanen.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _prefEnabled = 'notif_enabled';
  static const String _prefBatteryPrompted = 'battery_opt_prompted_v1';
  static const String _prefLastOverdueSummaryDate =
      'notif_last_service_overdue_date_v3';
  static const String _prefLegacyScheduledIds = 'notif_scheduled_service_ids_v3';

  static const String _channelUpdateId = 'artha_service_update_v3';
  static const String _channelAlertSummaryId = 'artha_service_work_v3';

  static const int _overdueSummaryId = 29001;

  static final Int64List _vibrationPattern =
      Int64List.fromList([0, 350, 120, 350]);

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get _isAndroidSupported =>
      !Platform.environment.containsKey('FLUTTER_TEST') && Platform.isAndroid;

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
          _channelUpdateId,
          'Update Servis Masuk & Status (Instan)',
          description:
              'Pop-up instan bersuara saat ada servisan baru, pindah status, selesai, diambil, atau cancel.',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          vibrationPattern: _vibrationPattern,
          enableLights: true,
          ledColor: const Color(0xFF1098DB),
          showBadge: true,
        ),
      );
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          _channelAlertSummaryId,
          'Peringatan Servis Lewat Batas',
          description:
              'Pop-up peringatan instan bila ada servis melewati batas cek, pengerjaan, atau pengambilan.',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          vibrationPattern: _vibrationPattern,
          enableLights: true,
          ledColor: const Color(0xFFB91C1C),
          showBadge: true,
        ),
      );
    }

    // Bersihkan notifikasi lama "Pemantau Aktif" (ID 1001) bila tersisa dari versi sebelumnya.
    await BackgroundMonitorService.stop();
    await _cancelLegacyScheduledNotifications();

    _initialized = true;
  }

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

    // Jalankan izin bebas pembatasan baterai secara otomatis di balik layar (sekali bila belum aktif).
    try {
      final ignored =
          await BackgroundMonitorService.isIgnoringBatteryOptimizations();
      if (!ignored) {
        final prefs = await SharedPreferences.getInstance();
        final prompted = prefs.getBool(_prefBatteryPrompted) ?? false;
        if (!prompted) {
          await prefs.setBool(_prefBatteryPrompted, true);
          await BackgroundMonitorService.requestIgnoreBatteryOptimizations();
        }
      }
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
      await _cancelLegacyScheduledNotifications();
      await NativeAlarmService.instance.cancelAllServiceAlarms();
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
    await BackgroundMonitorService.wakeScreen();
    await _plugin.show(id, title, body, details);
  }

  /// Pop-up instan bersuara saat servis baru diterima atau status berubah (lokal maupun HP ke-2).
  Future<void> showServiceEventNotification({
    required ServiceOrder order,
    required String eventTitle,
    required String actorLabel,
    String? extraNote,
  }) async {
    if (!_isAndroidSupported || !await isEnabled()) return;
    await initialize();

    final status = ServiceStatus.fromCode(order.status);
    final alarm = ServiceAlarmHelper.activeAlarmFor(order);

    final buffer = StringBuffer(
      '${order.customerName} • ${order.deviceType} ${order.brandModel} (${order.serviceCode})',
    );
    if (status == ServiceStatus.dibatalkan && order.cancelReason.isNotEmpty) {
      buffer.write('\nAlasan cancel: ${order.cancelReason}');
    }
    if (extraNote != null && extraNote.trim().isNotEmpty) {
      buffer.write('\n${extraNote.trim()}');
    }
    if (alarm != null) {
      buffer.write(
        '\n${alarm.shortLabel}: ${AppFormatters.dateTime(alarm.dueAt)}',
      );
    }
    if (actorLabel.trim().isNotEmpty) {
      buffer.write('\nOleh: ${actorLabel.trim()}');
    }

    final body = buffer.toString();
    final details = NotificationDetails(
      android: _buildHeadsUpDetails(
        channelId: _channelUpdateId,
        channelName: 'Update Servis Masuk & Status (Instan)',
        channelDescription: 'Pop-up instan perubahan data servis.',
        title: eventTitle,
        body: body,
        subText: AppConstants.appName,
        ledColor: ServiceAlarmHelper.statusColor(status),
      ),
    );

    final id = DateTime.now().millisecondsSinceEpoch.remainder(100000) + 2000;
    await _showImmediate(id: id, title: eventTitle, body: body, details: details);
  }

  /// Menjadwalkan seluruh alarm servis lewat native Android `AlarmManager.setAlarmClock`
  /// agar langsung berbunyi keras & menyalakan layar saat terkunci/mati.
  Future<void> syncServiceAlarms(
    List<ServiceOrder> orders, {
    bool showOverdueSummary = false,
    bool forceOverdueSummary = false,
  }) async {
    if (!_isAndroidSupported || !await isEnabled()) return;
    await initialize();

    // Hapus jadwal lama plugin lokal agar tidak berbunyi ganda.
    await _cancelLegacyScheduledNotifications();

    // Jadwalkan ulang lewat native AlarmManager.setAlarmClock (dengan nada pilihan pengguna).
    await NativeAlarmService.instance.syncServiceAlarmsToNative(orders);

    if (showOverdueSummary) {
      final now = DateTime.now();
      final overdueList = orders
          .map((o) => ServiceAlarmHelper.activeAlarmFor(o, now: now))
          .whereType<ActiveServiceAlarm>()
          .where((a) => a.isOverdue)
          .toList();

      if (overdueList.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        final todayKey = '${now.year}-${now.month}-${now.day}';
        final lastShown = prefs.getString(_prefLastOverdueSummaryDate);
        if (forceOverdueSummary || lastShown != todayKey) {
          await showOverdueSummaryNow(overdueList);
          await prefs.setString(_prefLastOverdueSummaryDate, todayKey);
        }
      }
    }
  }

  Future<void> showOverdueSummaryNow(
    List<ActiveServiceAlarm> overdueList,
  ) async {
    if (!_isAndroidSupported || overdueList.isEmpty) return;
    await initialize();

    overdueList.sort((a, b) => a.dueAt.compareTo(b.dueAt));
    final first = overdueList.first;
    final count = overdueList.length;

    final title = count == 1
        ? 'Alarm Terlambat: ${first.order.customerName}'
        : '$count Servis Melewati Jadwal Alarm!';
    final body = count == 1
        ? '${first.order.deviceType} ${first.order.brandModel} (${first.countdownText}) • ${first.title}.'
        : 'Paling mendesak: ${first.order.customerName} - ${first.order.brandModel} (${first.countdownText}). Buka tab Jadwal untuk tindak lanjut.';

    final details = NotificationDetails(
      android: _buildHeadsUpDetails(
        channelId: _channelAlertSummaryId,
        channelName: 'Peringatan Servis Lewat Batas',
        channelDescription: 'Peringatan servis lewat batas waktu.',
        title: title,
        body: body,
        subText: AppConstants.appName,
        ledColor: const Color(0xFFB91C1C),
      ),
    );

    await _showImmediate(
      id: _overdueSummaryId,
      title: title,
      body: body,
      details: details,
    );
  }

  Future<void> _cancelLegacyScheduledNotifications() async {
    if (!_isAndroidSupported) return;
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_prefLegacyScheduledIds) ?? const [];
    for (final raw in ids) {
      final id = int.tryParse(raw);
      if (id != null) {
        await _plugin.cancel(id);
      }
    }
    await prefs.remove(_prefLegacyScheduledIds);
  }
}
