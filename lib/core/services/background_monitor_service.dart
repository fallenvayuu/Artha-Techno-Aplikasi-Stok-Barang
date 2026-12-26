import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../utils/formatters.dart';

/// Bridge MethodChannel ke `SyncForegroundService` & intent WhatsApp native Android.
class BackgroundMonitorService {
  BackgroundMonitorService._();

  static const MethodChannel _channel =
      MethodChannel('com.cvartatechno/bg_service');

  static bool get _supported => !kIsWeb && Platform.isAndroid;

  static Future<void> start() async {
    if (!_supported) return;
    try {
      await _channel.invokeMethod('startService');
    } catch (e) {
      debugPrint('BackgroundMonitorService.start error: $e');
    }
  }

  static Future<void> stop() async {
    if (!_supported) return;
    try {
      await _channel.invokeMethod('stopService');
    } catch (e) {
      debugPrint('BackgroundMonitorService.stop error: $e');
    }
  }

  static Future<void> wakeScreen() async {
    if (!_supported) return;
    try {
      await _channel.invokeMethod('wakeScreen');
    } catch (_) {}
  }

  static Future<bool> isIgnoringBatteryOptimizations() async {
    if (!_supported) return true;
    try {
      final result =
          await _channel.invokeMethod<bool>('isIgnoringBatteryOptimizations');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestIgnoreBatteryOptimizations() async {
    if (!_supported) return;
    try {
      await _channel.invokeMethod('requestIgnoreBatteryOptimizations');
    } catch (e) {
      debugPrint('requestIgnoreBatteryOptimizations error: $e');
    }
  }

  /// Membuka WhatsApp langsung ke nomor customer dengan draf pesan otomatis.
  /// Mengembalikan `false` jika nomor kosong atau WhatsApp gagal dibuka.
  static Future<bool> openWhatsApp({
    required String phone,
    required String message,
  }) async {
    final normalized = AppFormatters.normalizeWhatsAppNumber(phone);
    if (normalized.isEmpty) return false;
    if (!_supported) return false;
    try {
      final ok = await _channel.invokeMethod<bool>(
        'openWhatsApp',
        {'phone': normalized, 'message': message},
      );
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }
}
