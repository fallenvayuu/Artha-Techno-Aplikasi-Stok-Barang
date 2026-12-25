import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Informasi pembaruan aplikasi dari GitHub Releases.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.tagName,
    required this.releaseNotes,
    required this.apkUrl,
    required this.apkSizeBytes,
  });

  final String currentVersion;
  final String latestVersion;
  final String tagName;
  final String releaseNotes;
  final String apkUrl;
  final int apkSizeBytes;

  String get formattedSize {
    if (apkSizeBytes <= 0) return '';
    final mb = apkSizeBytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  /// Catatan perubahan yang sudah dibersihkan dari teks Markdown GitHub otomatis.
  String get cleanReleaseNotes {
    final lines = releaseNotes
        .split('\n')
        .map((line) => line.trim())
        .where(
          (line) =>
              line.isNotEmpty &&
              !line.toLowerCase().startsWith('**full changelog**'),
        )
        .map((line) => line.replaceAll('**', ''))
        .toList();
    return lines.join('\n');
  }
}

/// Provider pengecekan pembaruan otomatis dari GitHub Releases.
final appUpdateProvider = FutureProvider<AppUpdateInfo?>((ref) {
  return AppUpdateService.instance.checkForUpdate();
});

/// Provider versi aplikasi yang sedang terpasang.
final installedVersionProvider = FutureProvider<String>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  } catch (_) {
    return '1.0.0';
  }
});

/// Layanan cek & unduh pembaruan APK otomatis langsung dari GitHub Releases.
class AppUpdateService {
  AppUpdateService._();
  static final AppUpdateService instance = AppUpdateService._();

  static const String githubOwner = 'fallenvayuu';
  static const String githubRepo = 'Artha-Techno-Aplikasi-Stok-Barang';

  static Uri get _latestReleaseUri => Uri.parse(
        'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest',
      );

  http.Client? _activeClient;
  bool _cancelled = false;

  /// Membatalkan unduhan APK yang sedang berlangsung.
  void cancelDownload() {
    _cancelled = true;
    _activeClient?.close();
    _activeClient = null;
  }

  /// Mengecek apakah ada versi APK baru di GitHub Releases.
  Future<AppUpdateInfo?> checkForUpdate() async {
    if (kIsWeb || !Platform.isAndroid) return null;

    final client = http.Client();
    try {
      final pkg = await PackageInfo.fromPlatform();
      final currentVersion = _normalizeVersion(pkg.version);

      final response = await client.get(
        _latestReleaseUri,
        headers: const {'Accept': 'application/vnd.github+json'},
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final tagName = (data['tag_name'] ?? '').toString().trim();
      final latestVersion = _normalizeVersion(tagName);
      if (latestVersion.isEmpty) return null;

      if (!_isNewerVersion(latestVersion, currentVersion)) {
        return null;
      }

      final assets = (data['assets'] as List<dynamic>? ?? const []);
      String? apkUrl;
      int apkSize = 0;

      for (final rawAsset in assets) {
        final asset = rawAsset as Map<String, dynamic>;
        final name = (asset['name'] ?? '').toString().toLowerCase();
        if (name.endsWith('.apk')) {
          apkUrl = (asset['browser_download_url'] ?? '').toString();
          apkSize = (asset['size'] as num?)?.toInt() ?? 0;
          break;
        }
      }

      if (apkUrl == null || apkUrl.isEmpty) return null;

      return AppUpdateInfo(
        currentVersion: currentVersion,
        latestVersion: latestVersion,
        tagName: tagName,
        releaseNotes: (data['body'] ?? '').toString().trim(),
        apkUrl: apkUrl,
        apkSizeBytes: apkSize,
      );
    } catch (e) {
      debugPrint('Cek update gagal: $e');
      return null;
    } finally {
      client.close();
    }
  }

  /// Mengunduh file APK dengan progres ter-throttle (agar UI tidak freeze),
  /// deteksi macet (timeout), dukungan batal, lalu membuka installer Android.
  Future<void> downloadAndInstall(
    AppUpdateInfo info, {
    required void Function(double progress, int received, int total) onProgress,
  }) async {
    cancelDownload();
    _cancelled = false;

    final client = http.Client();
    _activeClient = client;

    IOSink? sink;
    File? apkFile;

    try {
      final request = http.Request('GET', Uri.parse(info.apkUrl))
        ..followRedirects = true
        ..maxRedirects = 6
        ..headers['Accept'] = 'application/octet-stream'
        ..headers['User-Agent'] = 'ArthaTechnoStokUpdater/1.0';

      final streamed = await client.send(request).timeout(
            const Duration(seconds: 25),
            onTimeout: () => throw TimeoutException(
              'Koneksi ke server GitHub habis waktu. Coba lagi.',
            ),
          );

      if (streamed.statusCode != 200) {
        throw StateError('Gagal mengunduh APK (HTTP ${streamed.statusCode}).');
      }

      final total = (streamed.contentLength != null && streamed.contentLength! > 0)
          ? streamed.contentLength!
          : info.apkSizeBytes;

      final dir = await getTemporaryDirectory();
      apkFile = File(p.join(dir.path, 'artha_techno_update_${info.latestVersion}.apk'));
      if (await apkFile.exists()) {
        await apkFile.delete();
      }

      sink = apkFile.openWrite();
      int received = 0;
      var lastEmit = DateTime.fromMillisecondsSinceEpoch(0);

      final stream = streamed.stream.timeout(
        const Duration(seconds: 25),
        onTimeout: (eventSink) {
          eventSink.addError(
            TimeoutException(
              'Unduhan terhenti (koneksi lambat/putus). Ketuk Coba Lagi.',
            ),
          );
        },
      );

      await for (final chunk in stream) {
        if (_cancelled) {
          throw StateError('Unduhan dibatalkan.');
        }
        sink.add(chunk);
        received += chunk.length;

        final now = DateTime.now();
        final shouldEmit =
            now.difference(lastEmit).inMilliseconds >= 120 ||
                (total > 0 && received >= total);
        if (shouldEmit) {
          lastEmit = now;
          final progress = total > 0 ? (received / total).clamp(0.0, 1.0) : 0.0;
          onProgress(progress, received, total);
        }
      }

      await sink.flush();
      await sink.close();
      sink = null;

      if (_cancelled) {
        throw StateError('Unduhan dibatalkan.');
      }

      final fileSize = await apkFile.length();
      if (fileSize < 1024 * 1024) {
        throw StateError('File APK tidak lengkap atau rusak. Silakan coba lagi.');
      }
      if (total > 0 && fileSize < (total * 0.98)) {
        throw StateError('Unduhan APK belum selesai penuh. Silakan coba lagi.');
      }

      onProgress(1.0, fileSize, total > 0 ? total : fileSize);

      final result = await OpenFilex.open(
        apkFile.path,
        type: 'application/vnd.android.package-archive',
      );
      if (result.type != ResultType.done) {
        throw StateError(
          'Gagal membuka installer APK: ${result.message}. Pastikan izin "Instal aplikasi tak dikenal" aktif.',
        );
      }
    } catch (e) {
      if (sink != null) {
        try {
          await sink.close();
        } catch (_) {}
      }
      if (apkFile != null && await apkFile.exists()) {
        try {
          await apkFile.delete();
        } catch (_) {}
      }
      rethrow;
    } finally {
      if (identical(_activeClient, client)) {
        _activeClient = null;
      }
      client.close();
    }
  }

  String _normalizeVersion(String raw) {
    return raw.trim().replaceFirst(RegExp(r'^[vV]'), '').split('+').first;
  }

  bool _isNewerVersion(String latest, String current) {
    final latestParts = _parseParts(latest);
    final currentParts = _parseParts(current);
    final maxLen = latestParts.length > currentParts.length
        ? latestParts.length
        : currentParts.length;

    for (int i = 0; i < maxLen; i++) {
      final l = i < latestParts.length ? latestParts[i] : 0;
      final c = i < currentParts.length ? currentParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
    }
    return false;
  }

  List<int> _parseParts(String version) {
    final mainPart = version.split('-').first;
    return mainPart
        .split('.')
        .map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
  }
}
