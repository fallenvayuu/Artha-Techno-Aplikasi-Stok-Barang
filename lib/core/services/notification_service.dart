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
      await BackgroundMonitorService.start();
    } else {
      await BackgroundMonitorService.stop();
    }
    await NotificationService.instance.setEnabled(value);
    if (mounted) state = value;
  }
}

/// Layanan notifikasi pop-up instan & alarm jadwal servis tepat waktu
/// (tetap muncul sebelum login PIN, di latar belakang, dan saat layar terkunci/mati).
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _prefEnabled = 'notif_enabled';
  static const String _prefLastOverdueSummaryDate =
      'notif_last_service_overdue_date_v3';
  static const String _prefScheduledIds = 'notif_scheduled_service_ids_v3';

  static const String _channelUpdateId = 'artha_service_update_v3';
  static const String _channelCheckId = 'artha_service_check_v3';
  static const String _channelWorkId = 'artha_service_work_v3';
  static const String _channelPickupId = 'artha_service_pickup_v3';

  static const int _overdueSummaryId = 29001;
  static const int _testNotificationId = 29999;

  static final Int64List _vibrationPattern =
      Int64List.fromList([0, 350, 120, 350]);

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get _isAndroidSupported =>
      !Platform.environment.containsKey('FLUTTER_TEST') && Platform.isAndroid;

  /// Inisialisasi plugin notifikasi, timezone Jakarta, dan seluruh channel alarm v3.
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
              'Pop-up instan saat ada servisan baru, pindah status, selesai, diambil, atau cancel.',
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
          _channelCheckId,
          'Alarm Pengecekan Servis (2-3 Hari)',
          description:
              'Pengingat otomatis 2 hari & 3 hari agar segera memberi info ke customer.',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          vibrationPattern: _vibrationPattern,
          enableLights: true,
          ledColor: const Color(0xFF0369A1),
          showBadge: true,
        ),
      );
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          _channelWorkId,
          'Alarm Pengerjaan Servis (7 Hari)',
          description:
              'Peringatan tahap pengerjaan maksimal 1 minggu harus selesai.',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          vibrationPattern: _vibrationPattern,
          enableLights: true,
          ledColor: const Color(0xFFB45309),
          showBadge: true,
        ),
      );
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          _channelPickupId,
          'Alarm Pengambilan Servis (1 Bulan)',
          description:
              'Peringatan pengambilan unit servisan maksimal 1 bulan (30 hari).',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          vibrationPattern: _vibrationPattern,
          enableLights: true,
          ledColor: const Color(0xFF15803D),
          showBadge: true,
        ),
      );
    }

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
      await _cancelScheduledServiceAlarms();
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

  /// Pop-up instan ketika servis baru diterima atau status berubah (lokal maupun dari HP lain).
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

  /// Menjadwalkan ulang seluruh alarm exact sesuai status tiap unit servis aktif:
  /// - Diterima / Proses Cek: alarm 2 hari (`checkAlarmAt`) + batas 3 hari (`checkFollowupAt`)
  /// - Pengerjaan: pengingat H-1 (hari ke-6) + alarm batas selesai 7 hari (`workDeadlineAt`)
  /// - Selesai: pengingat H-3 (hari ke-27) + alarm batas ambil 1 bulan (`pickupDeadlineAt`)
  Future<void> syncServiceAlarms(
    List<ServiceOrder> orders, {
    bool showOverdueSummary = false,
    bool forceOverdueSummary = false,
  }) async {
    if (!_isAndroidSupported || !await isEnabled()) return;
    await initialize();

    await _cancelScheduledServiceAlarms();

    final now = DateTime.now();
    final overdueList = <ActiveServiceAlarm>[];
    final scheduledIds = <String>[];
    final prefs = await SharedPreferences.getInstance();

    for (final order in orders) {
      final alarm = ServiceAlarmHelper.activeAlarmFor(order, now: now);
      if (alarm == null) continue;

      if (alarm.isOverdue) {
        overdueList.add(alarm);
      }

      final baseHash = order.syncUuid.hashCode.abs() % 18000;
      final unitLabel = '${order.deviceType} ${order.brandModel}';

      if (alarm.kind == ServiceAlarmKind.check) {
        await _scheduleOne(
          id: 30000 + baseHash * 2,
          when: alarm.dueAt,
          now: now,
          channelId: _channelCheckId,
          channelName: 'Alarm Pengecekan Servis (2-3 Hari)',
          title: 'Alarm Cek 2 Hari: ${order.customerName}',
          body:
              '$unitLabel (${order.serviceCode}) sudah masuk proses cek 2 hari. Segera beri info hasil pengecekan ke customer!',
          ledColor: const Color(0xFF0369A1),
          scheduledIds: scheduledIds,
        );
        if (alarm.secondaryDueAt != null) {
          await _scheduleOne(
            id: 30001 + baseHash * 2,
            when: alarm.secondaryDueAt!,
            now: now,
            channelId: _channelCheckId,
            channelName: 'Alarm Pengecekan Servis (2-3 Hari)',
            title: 'Batas Cek 3 Hari: ${order.customerName}',
            body:
                '$unitLabel (${order.serviceCode}) mencapai batas 3 hari pengecekan. Pastikan customer sudah menerima informasi!',
            ledColor: const Color(0xFFB91C1C),
            scheduledIds: scheduledIds,
          );
        }
      } else if (alarm.kind == ServiceAlarmKind.work) {
        final hMinus1 = alarm.dueAt.subtract(const Duration(days: 1));
        await _scheduleOne(
          id: 30000 + baseHash * 2,
          when: hMinus1,
          now: now,
          channelId: _channelWorkId,
          channelName: 'Alarm Pengerjaan Servis (7 Hari)',
          title: 'Besok Batas Selesai: ${order.customerName}',
          body:
              '$unitLabel (${order.serviceCode}) tinggal 1 hari lagi menuju batas 1 minggu pengerjaan.',
          ledColor: const Color(0xFFB45309),
          scheduledIds: scheduledIds,
        );
        await _scheduleOne(
          id: 30001 + baseHash * 2,
          when: alarm.dueAt,
          now: now,
          channelId: _channelWorkId,
          channelName: 'Alarm Pengerjaan Servis (7 Hari)',
          title: 'Deadline Pengerjaan 7 Hari: ${order.customerName}',
          body:
              '$unitLabel (${order.serviceCode}) sudah 1 minggu dikerjakan. Harus segera selesai & update customer!',
          ledColor: const Color(0xFFB91C1C),
          scheduledIds: scheduledIds,
        );
      } else if (alarm.kind == ServiceAlarmKind.pickup) {
        final hMinus3 = alarm.dueAt.subtract(const Duration(days: 3));
        await _scheduleOne(
          id: 30000 + baseHash * 2,
          when: hMinus3,
          now: now,
          channelId: _channelPickupId,
          channelName: 'Alarm Pengambilan Servis (1 Bulan)',
          title: 'H-3 Batas Ambil: ${order.customerName}',
          body:
              '$unitLabel (${order.serviceCode}) selesai & belum diambil. 3 hari lagi mencapai batas 1 bulan.',
          ledColor: const Color(0xFFD97706),
          scheduledIds: scheduledIds,
        );
        await _scheduleOne(
          id: 30001 + baseHash * 2,
          when: alarm.dueAt,
          now: now,
          channelId: _channelPickupId,
          channelName: 'Alarm Pengambilan Servis (1 Bulan)',
          title: 'Batas Ambil 1 Bulan: ${order.customerName}',
          body:
              '$unitLabel (${order.serviceCode}) sudah 1 bulan selesai namun belum diambil. Segera hubungi customer!',
          ledColor: const Color(0xFFB91C1C),
          scheduledIds: scheduledIds,
        );
      }
    }

    await prefs.setStringList(_prefScheduledIds, scheduledIds);

    if (showOverdueSummary && overdueList.isNotEmpty) {
      final todayKey = '${now.year}-${now.month}-${now.day}';
      final lastShown = prefs.getString(_prefLastOverdueSummaryDate);
      if (forceOverdueSummary || lastShown != todayKey) {
        await showOverdueSummaryNow(overdueList);
        await prefs.setString(_prefLastOverdueSummaryDate, todayKey);
      }
    }
  }

  Future<void> _scheduleOne({
    required int id,
    required DateTime when,
    required DateTime now,
    required String channelId,
    required String channelName,
    required String title,
    required String body,
    required Color ledColor,
    required List<String> scheduledIds,
  }) async {
    if (!when.isAfter(now)) return;

    final details = NotificationDetails(
      android: _buildHeadsUpDetails(
        channelId: channelId,
        channelName: channelName,
        channelDescription: title,
        title: title,
        body: body,
        subText: AppConstants.appName,
        ledColor: ledColor,
      ),
    );

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(when, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      scheduledIds.add(id.toString());
    } catch (_) {
      try {
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          tz.TZDateTime.from(when, tz.local),
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
        scheduledIds.add(id.toString());
      } catch (e) {
        debugPrint('Gagal menjadwalkan alarm servis: $e');
      }
    }
  }

  /// Menampilkan ringkasan instan untuk servisan yang sudah melewati jadwal alarm.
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
        channelId: _channelWorkId,
        channelName: 'Alarm Pengerjaan Servis (7 Hari)',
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

  Future<void> sendTestNotification({required UserRole role}) async {
    if (!_isAndroidSupported) return;
    await requestPermission();

    final title = 'Tes Alarm Servis (${role.label})';
    const body =
        'Notifikasi pop-up & alarm jadwal servis CV Artha Techno aktif tanpa delay (termasuk latar belakang & layar terkunci)!';

    final details = NotificationDetails(
      android: _buildHeadsUpDetails(
        channelId: _channelUpdateId,
        channelName: 'Update Servis Masuk & Status (Instan)',
        channelDescription: 'Tes notifikasi pop-up servis CV Artha Techno.',
        title: title,
        body: body,
        subText: AppConstants.appName,
        ledColor: const Color(0xFF1098DB),
      ),
    );

    await _showImmediate(
      id: _testNotificationId,
      title: title,
      body: body,
      details: details,
    );
  }

  Future<void> _cancelScheduledServiceAlarms() async {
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
