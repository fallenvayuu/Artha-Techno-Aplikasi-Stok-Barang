import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/database/database_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../items/presentation/item_detail_page.dart';
import '../../items/presentation/item_form_page.dart';
import 'widgets/manual_barcode_dialog.dart';

/// Membuka halaman scanner utama dari Dashboard / FAB Scan.
Future<void> openMainBarcodeScanner(BuildContext context, WidgetRef ref) async {
  final code = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => const BarcodeScannerPage(
        title: 'Scan Barcode Barang',
        subtitle: 'Arahkan kamera ke barcode / QR barang',
      ),
    ),
  );

  if (code != null && code.trim().isNotEmpty && context.mounted) {
    await handleScannedBarcode(context, ref, code.trim());
  }
}

/// Menangani hasil scan: jika terdaftar -> buka Detail Barang,
/// jika belum terdaftar -> buka Form Barang Baru dengan barcode terisi otomatis.
Future<void> handleScannedBarcode(
  BuildContext context,
  WidgetRef ref,
  String rawCode,
) async {
  final code = rawCode.trim();
  if (code.isEmpty) return;

  final itemDao = ref.read(itemDaoProvider);
  var item = await itemDao.getItemByBarcode(code);

  // Jika barcode tidak cocok, coba cek apakah yang discan adalah nomor seri unit.
  item ??= await itemDao.findItemBySerialNumber(code);

  if (!context.mounted) return;

  if (item != null) {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemDetailPage(itemId: item!.id),
      ),
    );
  } else {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemFormPage(
          initialBarcode: code,
          openDetailAfterCreate: true,
        ),
      ),
    );
  }

  ref.invalidate(dashboardSummaryProvider);
}

/// Membuka scanner untuk mengembalikan 1 kode (misal untuk input barcode atau serial number).
Future<String?> scanSingleCode(
  BuildContext context, {
  String title = 'Scan Barcode',
  String subtitle = 'Arahkan kamera ke barcode atau nomor seri',
}) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => BarcodeScannerPage(
        title: title,
        subtitle: subtitle,
      ),
    ),
  );
}

class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({
    super.key,
    required this.title,
    this.subtitle = 'Arahkan kamera ke barcode',
  });

  final String title;
  final String subtitle;

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage>
    with WidgetsBindingObserver {
  MobileScannerController? _controller;
  PermissionStatus _permissionStatus = PermissionStatus.denied;
  bool _checkingPermission = true;
  bool _hasPopped = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAndRequestPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Segarkan status izin saat pengguna kembali dari Pengaturan Android.
    if (state == AppLifecycleState.resumed && !_permissionStatus.isGranted) {
      _refreshPermissionOnly();
    }
  }

  Future<void> _refreshPermissionOnly() async {
    final status = await Permission.camera.status;
    if (!mounted) return;
    if (status.isGranted && _controller == null) {
      _initController();
    }
    setState(() {
      _permissionStatus = status;
    });
  }

  Future<void> _checkAndRequestPermission() async {
    setState(() => _checkingPermission = true);
    var status = await Permission.camera.status;
    if (!status.isGranted) {
      status = await Permission.camera.request();
    }
    if (!mounted) return;

    if (status.isGranted) {
      _initController();
    }
    setState(() {
      _permissionStatus = status;
      _checkingPermission = false;
    });
  }

  void _initController() {
    _controller?.dispose();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      returnImage: false,
    );
  }

  void _onBarcodeDetected(BarcodeCapture capture) {
    if (_hasPopped) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw != null && raw.isNotEmpty) {
        _hasPopped = true;
        HapticFeedback.mediumImpact();
        Navigator.of(context).pop(raw);
        return;
      }
    }
  }

  Future<void> _openManualInput() async {
    final code = await showManualBarcodeDialog(context);
    if (code != null && mounted && !_hasPopped) {
      _hasPopped = true;
      Navigator.of(context).pop(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          widget.title,
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          if (_controller != null && _permissionStatus.isGranted) ...[
            ValueListenableBuilder<MobileScannerState>(
              valueListenable: _controller!,
              builder: (_, state, __) {
                final torchOn = state.torchState == TorchState.on;
                return IconButton(
                  tooltip: 'Lampu Flash',
                  icon: Icon(
                    torchOn
                        ? Icons.flash_on_rounded
                        : Icons.flash_off_rounded,
                    color: torchOn ? Colors.amber : Colors.white,
                  ),
                  onPressed: () => _controller?.toggleTorch(),
                );
              },
            ),
            IconButton(
              tooltip: 'Ganti Kamera',
              icon: const Icon(
                Icons.cameraswitch_rounded,
                color: Colors.white,
              ),
              onPressed: () => _controller?.switchCamera(),
            ),
          ],
        ],
      ),
      body: _checkingPermission
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : !_permissionStatus.isGranted
              ? _buildPermissionDeniedView(cs)
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(
                      controller: _controller!,
                      onDetect: _onBarcodeDetected,
                      errorBuilder: (context, error) {
                        return _buildCameraErrorView(
                          cs,
                          error.errorDetails?.message ??
                              'Kamera tidak dapat digunakan.',
                        );
                      },
                    ),
                    // Bingkai panduan scan & panel bawah hanya tampil saat tidak error
                    ValueListenableBuilder<MobileScannerState>(
                      valueListenable: _controller!,
                      builder: (_, state, __) {
                        if (state.error != null) {
                          return const SizedBox.shrink();
                        }
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            IgnorePointer(
                              child: Center(
                                child: Container(
                                  width: 260,
                                  height: 190,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.9),
                                      width: 2.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: SafeArea(
                                child: Container(
                                  width: double.infinity,
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 18, 20, 20),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        Colors.black.withValues(alpha: 0.88),
                                        Colors.black.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        widget.subtitle,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      SizedBox(
                                        width: double.infinity,
                                        child: FilledButton.icon(
                                          style: FilledButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor: Colors.black87,
                                          ),
                                          onPressed: _openManualInput,
                                          icon: const Icon(
                                            Icons.keyboard_alt_outlined,
                                          ),
                                          label: const Text(
                                            'Input Barcode Manual',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
    );
  }

  Widget _buildPermissionDeniedView(ColorScheme cs) {
    final permanentlyDenied = _permissionStatus.isPermanentlyDenied;
    return Container(
      color: cs.surface,
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cs.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.no_photography_outlined,
                size: 44,
                color: cs.onErrorContainer,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Izin Kamera Diperlukan',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              permanentlyDenied
                  ? 'Izin kamera ditolak permanen. Buka Pengaturan aplikasi untuk mengaktifkan kamera, atau gunakan input barcode manual.'
                  : 'Aplikasi memerlukan akses kamera untuk memindai barcode barang. Anda tetap dapat mengetik barcode secara manual.',
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: permanentlyDenied
                    ? openAppSettings
                    : _checkAndRequestPermission,
                icon: Icon(
                  permanentlyDenied
                      ? Icons.settings_outlined
                      : Icons.camera_alt_outlined,
                ),
                label: Text(
                  permanentlyDenied ? 'Buka Pengaturan' : 'Izinkan Kamera',
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _openManualInput,
                icon: const Icon(Icons.keyboard_alt_outlined),
                label: const Text('Input Barcode Manual'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraErrorView(ColorScheme cs, String message) {
    return Container(
      color: cs.surface,
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 48, color: cs.error),
            const SizedBox(height: 12),
            const Text(
              'Kamera Gagal Dibuka',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _openManualInput,
                icon: const Icon(Icons.keyboard_alt_outlined),
                label: const Text('Input Barcode Manual'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() => _initController());
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Buka Kamera Lagi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
