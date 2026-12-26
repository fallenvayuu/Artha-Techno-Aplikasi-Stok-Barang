import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart' hide ServiceStatus;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../database/app_database.dart';
import '../utils/service_alarm_helper.dart';

/// Informasi merk & tipe perangkat Android (Vivo, Oppo, Xiaomi, Tecno, Infinix, dll.).
class DeviceBrandInfo {
  const DeviceBrandInfo({
    required this.brand,
    required this.manufacturer,
    required this.model,
  });

  final String brand;
  final String manufacturer;
  final String model;

  String get displayLabel =>
      model.isNotEmpty ? '$brand ($model)' : brand;
}

/// Pilihan nada dering / alarm bawaan perangkat atau file audio dari penyimpanan.
class AlarmToneOption {
  const AlarmToneOption({
    required this.uri,
    required this.title,
    this.category = 'Alarm',
  });

  final String uri;
  final String title;
  final String category; // Alarm | Dering | Notif | Penyimpanan | Sistem

  bool get isDefault => uri.isEmpty;
}

/// Model Alarm Lanjutan buatan pengguna (hari, tanggal, bulan, jam, pengulangan, nada dering).
class CustomAlarm {
  const CustomAlarm({
    required this.id,
    required this.title,
    this.note = '',
    required this.dateTime,
    this.repeatDays = const [],
    this.toneUri = '',
    this.toneTitle = '',
    this.vibrate = true,
    this.enabled = true,
    this.serviceCode = '',
  });

  final int id;
  final String title;
  final String note;
  final DateTime dateTime;
  final List<int> repeatDays; // 1=Senin .. 7=Minggu; kosong = sekali saja
  final String toneUri; // kosong = pakai nada default alarm
  final String toneTitle;
  final bool vibrate;
  final bool enabled;
  final String serviceCode;

  CustomAlarm copyWith({
    int? id,
    String? title,
    String? note,
    DateTime? dateTime,
    List<int>? repeatDays,
    String? toneUri,
    String? toneTitle,
    bool? vibrate,
    bool? enabled,
    String? serviceCode,
  }) {
    return CustomAlarm(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      dateTime: dateTime ?? this.dateTime,
      repeatDays: repeatDays ?? this.repeatDays,
      toneUri: toneUri ?? this.toneUri,
      toneTitle: toneTitle ?? this.toneTitle,
      vibrate: vibrate ?? this.vibrate,
      enabled: enabled ?? this.enabled,
      serviceCode: serviceCode ?? this.serviceCode,
    );
  }

  /// Menghitung waktu berbunyi berikutnya (jika berulang otomatis maju ke hari berikutnya).
  DateTime get nextTriggerAt {
    final now = DateTime.now();
    if (repeatDays.isEmpty) return dateTime;

    final allowed = repeatDays.toSet();
    for (var offset = 0; offset <= 7; offset++) {
      final candidate = DateTime(
        now.year,
        now.month,
        now.day + offset,
        dateTime.hour,
        dateTime.minute,
      );
      if (allowed.contains(candidate.weekday) && candidate.isAfter(now)) {
        return candidate;
      }
    }
    return dateTime;
  }

  String get repeatLabel {
    if (repeatDays.isEmpty) return 'Sekali';
    if (repeatDays.length == 7) return 'Setiap hari';
    const names = {
      1: 'Sen',
      2: 'Sel',
      3: 'Rab',
      4: 'Kam',
      5: 'Jum',
      6: 'Sab',
      7: 'Min',
    };
    final sorted = [...repeatDays]..sort();
    return sorted.map((d) => names[d] ?? '').join(', ');
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'dateTimeMs': dateTime.millisecondsSinceEpoch,
        'repeatDays': repeatDays,
        'toneUri': toneUri,
        'toneTitle': toneTitle,
        'vibrate': vibrate,
        'enabled': enabled,
        'serviceCode': serviceCode,
      };

  factory CustomAlarm.fromJson(Map<String, dynamic> json) {
    final rawDays = json['repeatDays'];
    final days = rawDays is List
        ? rawDays.map((e) => (e as num).toInt()).toList()
        : <int>[];
    return CustomAlarm(
      id: (json['id'] as num).toInt(),
      title: (json['title'] ?? 'Alarm Servis').toString(),
      note: (json['note'] ?? '').toString(),
      dateTime: DateTime.fromMillisecondsSinceEpoch(
        (json['dateTimeMs'] as num).toInt(),
      ),
      repeatDays: days,
      toneUri: (json['toneUri'] ?? '').toString(),
      toneTitle: (json['toneTitle'] ?? '').toString(),
      vibrate: json['vibrate'] is bool ? json['vibrate'] as bool : true,
      enabled: json['enabled'] is bool ? json['enabled'] as bool : true,
      serviceCode: (json['serviceCode'] ?? '').toString(),
    );
  }
}

/// Bridge Flutter <-> Kotlin untuk AlarmManager.setAlarmClock,
/// deteksi merk HP, daftar audio bawaan perangkat, & picker audio penyimpanan.
class NativeAlarmService {
  NativeAlarmService._();

  static final NativeAlarmService instance = NativeAlarmService._();

  static const MethodChannel _channel =
      MethodChannel('com.cvartatechno/bg_service');

  static const String _prefCustomAlarms = 'custom_advanced_alarms_v1';
  static const String _prefDefaultToneUri = 'alarm_default_tone_uri_v1';
  static const String _prefDefaultToneTitle = 'alarm_default_tone_title_v1';

  bool get _supported =>
      !kIsWeb &&
      !Platform.environment.containsKey('FLUTTER_TEST') &&
      Platform.isAndroid;

  Future<DeviceBrandInfo> getDeviceInfo() async {
    if (!_supported) {
      return const DeviceBrandInfo(
        brand: 'Android',
        manufacturer: 'Android',
        model: '',
      );
    }
    try {
      final raw = await _channel.invokeMapMethod<String, String>('getDeviceInfo');
      return DeviceBrandInfo(
        brand: raw?['brand'] ?? 'Android',
        manufacturer: raw?['manufacturer'] ?? '',
        model: raw?['model'] ?? '',
      );
    } catch (_) {
      return const DeviceBrandInfo(
        brand: 'Android',
        manufacturer: '',
        model: '',
      );
    }
  }

  Future<List<AlarmToneOption>> listDeviceAlarmTones() async {
    if (!_supported) return const [];
    try {
      final rawList =
          await _channel.invokeListMethod<dynamic>('listDeviceAlarmTones');
      if (rawList == null) return const [];
      return rawList
          .whereType<Map>()
          .map(
            (m) => AlarmToneOption(
              uri: (m['uri'] ?? '').toString(),
              title: (m['title'] ?? 'Nada Bawaan').toString(),
              category: (m['category'] ?? 'Alarm').toString(),
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('listDeviceAlarmTones error: $e');
      return const [];
    }
  }

  /// Meminta izin akses audio perangkat (Android 13+ READ_MEDIA_AUDIO / <=12 READ_EXTERNAL_STORAGE)
  /// lalu membuka file picker audio penyimpanan dengan izin persisten.
  Future<AlarmToneOption?> pickAudioFromStorage() async {
    if (!_supported) return null;
    try {
      // Minta izin baca audio (aman jika sistem memilih ACTION_OPEN_DOCUMENT scoped storage).
      try {
        final audioStatus = await Permission.audio.status;
        if (!audioStatus.isGranted) {
          await Permission.audio.request();
        }
      } catch (_) {}

      final raw =
          await _channel.invokeMapMethod<String, String>('pickAudioFromStorage');
      if (raw == null || (raw['uri'] ?? '').isEmpty) return null;
      return AlarmToneOption(
        uri: raw['uri']!,
        title: raw['title'] ?? 'Audio Penyimpanan',
        category: 'Penyimpanan',
      );
    } catch (e) {
      debugPrint('pickAudioFromStorage error: $e');
      return null;
    }
  }

  /// Membuka pemilih nada dering bawaan sistem (Vivo, Oppo, Xiaomi, Tecno, Infinix, Samsung, dll.).
  Future<AlarmToneOption?> openSystemRingtonePicker({
    String currentUri = '',
  }) async {
    if (!_supported) return null;
    try {
      final raw = await _channel.invokeMapMethod<String, String>(
        'openSystemRingtonePicker',
        {'currentUri': currentUri},
      );
      if (raw == null || (raw['uri'] ?? '').isEmpty) return null;
      return AlarmToneOption(
        uri: raw['uri']!,
        title: raw['title'] ?? 'Nada Sistem HP',
        category: 'Sistem',
      );
    } catch (e) {
      debugPrint('openSystemRingtonePicker error: $e');
      return null;
    }
  }

  Future<bool> previewTone(String uri) async {
    if (!_supported) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('previewTone', {'uri': uri});
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> stopPreview() async {
    if (!_supported) return;
    try {
      await _channel.invokeMethod('stopPreview');
    } catch (_) {}
  }

  Future<AlarmToneOption> getDefaultTone() async {
    final prefs = await SharedPreferences.getInstance();
    final uri = prefs.getString(_prefDefaultToneUri) ?? '';
    final title = prefs.getString(_prefDefaultToneTitle) ?? 'Alarm Default HP';
    return AlarmToneOption(
      uri: uri,
      title: title,
      category: uri.isEmpty ? 'Default' : 'Tersimpan',
    );
  }

  Future<void> setDefaultTone(AlarmToneOption tone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefDefaultToneUri, tone.uri);
    await prefs.setString(_prefDefaultToneTitle, tone.title);
    if (_supported) {
      try {
        await _channel.invokeMethod('setDefaultAlarmTone', {
          'uri': tone.uri,
          'title': tone.title,
        });
      } catch (_) {}
    }
  }

  Future<List<CustomAlarm>> loadCustomAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefCustomAlarms) ?? '[]';
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final list = decoded
          .whereType<Map<String, dynamic>>()
          .map(CustomAlarm.fromJson)
          .toList();
      list.sort((a, b) => a.nextTriggerAt.compareTo(b.nextTriggerAt));
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveCustomAlarms(List<CustomAlarm> alarms) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(alarms.map((a) => a.toJson()).toList());
    await prefs.setString(_prefCustomAlarms, encoded);
  }

  Future<void> upsertCustomAlarm(CustomAlarm alarm) async {
    final all = await loadCustomAlarms();
    final idx = all.indexWhere((a) => a.id == alarm.id);
    if (idx >= 0) {
      all[idx] = alarm;
    } else {
      all.add(alarm);
    }
    await _saveCustomAlarms(all);

    if (!_supported) return;
    if (alarm.enabled) {
      final trigger = alarm.nextTriggerAt;
      if (trigger.isAfter(DateTime.now())) {
        final effectiveTone = alarm.toneUri.isNotEmpty
            ? AlarmToneOption(uri: alarm.toneUri, title: alarm.toneTitle)
            : await getDefaultTone();
        await _scheduleNative(
          id: alarm.id,
          title: alarm.title,
          body: alarm.note.isNotEmpty
              ? alarm.note
              : (alarm.serviceCode.isNotEmpty
                  ? 'Jadwal alarm untuk servis ${alarm.serviceCode}'
                  : 'Pengingat jadwal CV Artha Techno'),
          triggerAtMs: trigger.millisecondsSinceEpoch,
          toneUri: effectiveTone.uri,
          toneTitle: effectiveTone.title,
          vibrate: alarm.vibrate,
          repeatDays: alarm.repeatDays,
          isServiceAlarm: false,
        );
      } else {
        await _cancelNative(alarm.id);
      }
    } else {
      await _cancelNative(alarm.id);
    }
  }

  Future<void> deleteCustomAlarm(int id) async {
    final all = await loadCustomAlarms();
    all.removeWhere((a) => a.id == id);
    await _saveCustomAlarms(all);
    if (_supported) await _cancelNative(id);
  }

  /// Sinkronkan seluruh alarm otomatis servis (cek 2-3 hari, kerja 7 hari, ambil 1 bulan)
  /// langsung ke native Android `AlarmManager.setAlarmClock` agar bersuara keras & muncul
  /// pop-up di layar terkunci/mati menggunakan nada dering pilihan pengguna.
  Future<void> syncServiceAlarmsToNative(List<ServiceOrder> orders) async {
    if (!_supported) return;
    try {
      await _channel.invokeMethod('cancelAllServiceNativeAlarms');
    } catch (_) {}

    final defaultTone = await getDefaultTone();
    final now = DateTime.now();

    for (final order in orders) {
      final alarm = ServiceAlarmHelper.activeAlarmFor(order, now: now);
      if (alarm == null) continue;

      final baseHash = order.syncUuid.hashCode.abs() % 18000;
      final unitLabel = '${order.deviceType} ${order.brandModel}';

      if (alarm.kind == ServiceAlarmKind.check) {
        if (alarm.dueAt.isAfter(now)) {
          await _scheduleNative(
            id: 30000 + baseHash * 2,
            title: 'Alarm Cek 2 Hari: ${order.customerName}',
            body:
                '$unitLabel (${order.serviceCode}) • Segera beri info hasil pengecekan ke customer!',
            triggerAtMs: alarm.dueAt.millisecondsSinceEpoch,
            toneUri: defaultTone.uri,
            toneTitle: defaultTone.title,
            vibrate: true,
            repeatDays: const [],
            isServiceAlarm: true,
          );
        }
        if (alarm.secondaryDueAt != null && alarm.secondaryDueAt!.isAfter(now)) {
          await _scheduleNative(
            id: 30001 + baseHash * 2,
            title: 'Batas Cek 3 Hari: ${order.customerName}',
            body:
                '$unitLabel (${order.serviceCode}) mencapai batas 3 hari pengecekan. Pastikan customer sudah dihubungi!',
            triggerAtMs: alarm.secondaryDueAt!.millisecondsSinceEpoch,
            toneUri: defaultTone.uri,
            toneTitle: defaultTone.title,
            vibrate: true,
            repeatDays: const [],
            isServiceAlarm: true,
          );
        }
      } else if (alarm.kind == ServiceAlarmKind.work) {
        final hMinus1 = alarm.dueAt.subtract(const Duration(days: 1));
        if (hMinus1.isAfter(now)) {
          await _scheduleNative(
            id: 30000 + baseHash * 2,
            title: 'Besok Deadline Servis: ${order.customerName}',
            body:
                '$unitLabel (${order.serviceCode}) tinggal 1 hari menuju batas pengerjaan 7 hari.',
            triggerAtMs: hMinus1.millisecondsSinceEpoch,
            toneUri: defaultTone.uri,
            toneTitle: defaultTone.title,
            vibrate: true,
            repeatDays: const [],
            isServiceAlarm: true,
          );
        }
        if (alarm.dueAt.isAfter(now)) {
          await _scheduleNative(
            id: 30001 + baseHash * 2,
            title: 'Deadline Pengerjaan 7 Hari: ${order.customerName}',
            body:
                '$unitLabel (${order.serviceCode}) sudah 1 minggu dikerjakan. Harus segera selesai & kabari customer!',
            triggerAtMs: alarm.dueAt.millisecondsSinceEpoch,
            toneUri: defaultTone.uri,
            toneTitle: defaultTone.title,
            vibrate: true,
            repeatDays: const [],
            isServiceAlarm: true,
          );
        }
      } else if (alarm.kind == ServiceAlarmKind.pickup) {
        final hMinus3 = alarm.dueAt.subtract(const Duration(days: 3));
        if (hMinus3.isAfter(now)) {
          await _scheduleNative(
            id: 30000 + baseHash * 2,
            title: 'H-3 Batas Ambil: ${order.customerName}',
            body:
                '$unitLabel (${order.serviceCode}) selesai & belum diambil. 3 hari lagi batas 1 bulan.',
            triggerAtMs: hMinus3.millisecondsSinceEpoch,
            toneUri: defaultTone.uri,
            toneTitle: defaultTone.title,
            vibrate: true,
            repeatDays: const [],
            isServiceAlarm: true,
          );
        }
        if (alarm.dueAt.isAfter(now)) {
          await _scheduleNative(
            id: 30001 + baseHash * 2,
            title: 'Batas Ambil 1 Bulan: ${order.customerName}',
            body:
                '$unitLabel (${order.serviceCode}) sudah 1 bulan selesai namun belum diambil. Segera hubungi customer!',
            triggerAtMs: alarm.dueAt.millisecondsSinceEpoch,
            toneUri: defaultTone.uri,
            toneTitle: defaultTone.title,
            vibrate: true,
            repeatDays: const [],
            isServiceAlarm: true,
          );
        }
      }
    }
  }

  Future<void> cancelAllServiceAlarms() async {
    if (!_supported) return;
    try {
      await _channel.invokeMethod('cancelAllServiceNativeAlarms');
    } catch (_) {}
  }

  Future<void> _scheduleNative({
    required int id,
    required String title,
    required String body,
    required int triggerAtMs,
    required String toneUri,
    required String toneTitle,
    required bool vibrate,
    required List<int> repeatDays,
    required bool isServiceAlarm,
  }) async {
    try {
      await _channel.invokeMethod('scheduleNativeAlarm', {
        'id': id,
        'title': title,
        'body': body,
        'triggerAtMs': triggerAtMs,
        'toneUri': toneUri,
        'toneTitle': toneTitle,
        'vibrate': vibrate,
        'repeatDays': repeatDays,
        'isServiceAlarm': isServiceAlarm,
      });
    } catch (e) {
      debugPrint('scheduleNativeAlarm error: $e');
    }
  }

  Future<void> _cancelNative(int id) async {
    try {
      await _channel.invokeMethod('cancelNativeAlarm', {'id': id});
    } catch (_) {}
  }
}

/// Provider nada dering default alarm yang dipilih pengguna.
final defaultAlarmToneProvider =
    StateNotifierProvider<DefaultAlarmToneNotifier, AlarmToneOption>((ref) {
  return DefaultAlarmToneNotifier();
});

class DefaultAlarmToneNotifier extends StateNotifier<AlarmToneOption> {
  DefaultAlarmToneNotifier()
      : super(
          const AlarmToneOption(
            uri: '',
            title: 'Alarm Default HP',
            category: 'Default',
          ),
        ) {
    _load();
  }

  Future<void> _load() async {
    final saved = await NativeAlarmService.instance.getDefaultTone();
    if (mounted) state = saved;
  }

  Future<void> setTone(AlarmToneOption tone) async {
    await NativeAlarmService.instance.setDefaultTone(tone);
    if (mounted) state = tone;
  }
}

/// Provider daftar Alarm Lanjutan pengguna.
final customAlarmsProvider =
    StateNotifierProvider<CustomAlarmsNotifier, List<CustomAlarm>>((ref) {
  return CustomAlarmsNotifier();
});

class CustomAlarmsNotifier extends StateNotifier<List<CustomAlarm>> {
  CustomAlarmsNotifier() : super(const []) {
    reload();
  }

  Future<void> reload() async {
    final list = await NativeAlarmService.instance.loadCustomAlarms();
    if (mounted) state = list;
  }

  Future<void> save(CustomAlarm alarm) async {
    await NativeAlarmService.instance.upsertCustomAlarm(alarm);
    await reload();
  }

  Future<void> toggle(CustomAlarm alarm, bool enabled) async {
    await save(alarm.copyWith(enabled: enabled));
  }

  Future<void> remove(int id) async {
    await NativeAlarmService.instance.deleteCustomAlarm(id);
    await reload();
  }
}

/// Provider informasi merk HP pengguna (Vivo, Oppo, Xiaomi, Tecno, Infinix, dll.).
final deviceBrandInfoProvider = FutureProvider<DeviceBrandInfo>((ref) {
  return NativeAlarmService.instance.getDeviceInfo();
});
