import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Bridge MethodChannel ke `SyncForegroundService` native Android.
/// Menjaga koneksi Firebase Firestore tetap hidup di latar belakang dan
/// menyalakan layar sebentar saat notifikasi penting masuk.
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
}
