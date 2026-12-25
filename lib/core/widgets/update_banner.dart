import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/app_update_service.dart';
import 'confirm_dialog.dart';

/// Banner biru "Pembaruan tersedia" di dalam aplikasi (terinspirasi dari Wa Enhancer).
class UpdateBannerCard extends ConsumerWidget {
  const UpdateBannerCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateAsync = ref.watch(appUpdateProvider);

    return updateAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (info) {
        if (info == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: const Color(0xFF2196F3),
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => showUpdateDialog(context, info),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.update_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pembaruan tersedia',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Versi baru ${info.latestVersion} tersedia!'
                            '${info.formattedSize.isNotEmpty ? ' (${info.formattedSize})' : ''}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.download_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Dialog detail versi baru + progres unduhan APK otomatis (dengan tombol Batal & retry).
Future<void> showUpdateDialog(BuildContext context, AppUpdateInfo info) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => _UpdateDownloadDialog(info: info),
  );
}

class _UpdateDownloadDialog extends StatefulWidget {
  const _UpdateDownloadDialog({required this.info});
  final AppUpdateInfo info;

  @override
  State<_UpdateDownloadDialog> createState() => _UpdateDownloadDialogState();
}

class _UpdateDownloadDialogState extends State<_UpdateDownloadDialog> {
  bool _downloading = false;
  double _progress = 0;
  int _receivedBytes = 0;
  int _totalBytes = 0;
  String? _error;

  String _formatMb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);

  Future<void> _startDownload() async {
    setState(() {
      _downloading = true;
      _progress = 0;
      _receivedBytes = 0;
      _totalBytes = widget.info.apkSizeBytes;
      _error = null;
    });

    try {
      await AppUpdateService.instance.downloadAndInstall(
        widget.info,
        onProgress: (progress, received, total) {
          if (mounted) {
            setState(() {
              _progress = progress;
              _receivedBytes = received;
              _totalBytes = total;
            });
          }
        },
      );
      if (mounted) {
        Navigator.of(context).pop();
        showAppSnackBar(
          context,
          'Installer dibuka. Ketuk "Update / Instal" untuk memperbarui aplikasi.',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _error = e
              .toString()
              .replaceFirst('Bad state: ', '')
              .replaceFirst('TimeoutException: ', '');
        });
      }
    }
  }

  void _cancel() {
    AppUpdateService.instance.cancelDownload();
    setState(() {
      _downloading = false;
      _error = 'Unduhan dibatalkan.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final info = widget.info;
    final notes = info.cleanReleaseNotes;

    final progressLabel = _totalBytes > 0
        ? 'Mengunduh... ${_formatMb(_receivedBytes)} / ${_formatMb(_totalBytes)} MB (${(_progress * 100).toStringAsFixed(0)}%)'
        : (_receivedBytes > 0
            ? 'Mengunduh... ${_formatMb(_receivedBytes)} MB'
            : 'Menghubungkan ke server GitHub...');

    return PopScope(
      canPop: !_downloading,
      child: AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.system_update_rounded, color: Color(0xFF2196F3)),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Update ${info.tagName}'),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Versi saat ini: v${info.currentVersion}\n'
                'Versi terbaru: v${info.latestVersion}'
                '${info.formattedSize.isNotEmpty ? ' • ${info.formattedSize}' : ''}',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
              ),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Perubahan:',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  notes,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Tips: Jika muncul "paket bentrok", hapus versi lama sekali saja (data di cloud tetap aman), lalu pasang APK ini.',
                  style: TextStyle(fontSize: 11.5),
                ),
              ),
              if (_downloading) ...[
                const SizedBox(height: 16),
                LinearProgressIndicator(value: _progress > 0 ? _progress : null),
                const SizedBox(height: 6),
                Text(
                  progressLabel,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: cs.error, fontSize: 12.5),
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (_downloading)
            TextButton(
              onPressed: _cancel,
              child: const Text('Batal'),
            )
          else ...[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Nanti'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
              ),
              onPressed: _startDownload,
              icon: const Icon(Icons.download_rounded),
              label: Text(_error != null ? 'Coba Lagi' : 'Unduh & Pasang'),
            ),
          ],
        ],
      ),
    );
  }
}
