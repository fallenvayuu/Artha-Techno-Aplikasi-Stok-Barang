import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/database/database_provider.dart';
import 'core/services/background_monitor_service.dart';
import 'core/services/cloud_sync_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_scaffold.dart';
import 'features/auth/presentation/login_pin_page.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/dashboard/providers/dashboard_provider.dart';
import 'features/reports/providers/reports_provider.dart';
import 'features/splash/presentation/splash_screen.dart';

class ArthaTechnoApp extends ConsumerStatefulWidget {
  const ArthaTechnoApp({super.key});

  @override
  ConsumerState<ArthaTechnoApp> createState() => _ArthaTechnoAppState();
}

class _ArthaTechnoAppState extends ConsumerState<ArthaTechnoApp>
    with WidgetsBindingObserver {
  bool _splashFadingOut = false;
  bool _splashRemoved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pastikan pemantau latar belakang tetap menyala setiap kali app kembali aktif.
    if (state == AppLifecycleState.resumed) {
      unawaited(_ensureMonitorRunning());
    }
  }

  /// Menyalakan izin, layanan latar belakang, pengingat garansi, dan listener Firebase
  /// SEGERA saat aplikasi dibuka (bahkan SEBELUM pengguna memasukkan PIN).
  Future<void> _bootstrapRealtimeAlerts(
    SplashProgressCallback onProgress,
  ) async {
    onProgress(0.15, 'Menyiapkan aplikasi...');
    try {
      await NotificationService.instance.requestPermission();
      await _ensureMonitorRunning();

      onProgress(0.45, 'Memuat data stok...');
      final items = await ref.read(itemDaoProvider).getAllItems();
      await NotificationService.instance.syncWarrantyReminders(
        items,
        showImmediateSummary: true,
      );
      onProgress(0.72, 'Memuat data stok...');
    } catch (_) {}

    onProgress(0.84, 'Hampir selesai...');
    await ref.read(cloudSyncServiceProvider).start(
          getCurrentUser: () => ref.read(currentUserProvider),
          onDataChanged: () {
            ref.invalidate(dashboardSummaryProvider);
            ref.invalidate(reportSummaryProvider);
          },
        );
  }

  void _handleSplashCompleted() {
    if (!mounted || _splashFadingOut) return;
    setState(() => _splashFadingOut = true);
  }

  Future<void> _ensureMonitorRunning() async {
    final enabled = await NotificationService.instance.isEnabled();
    if (enabled) {
      await BackgroundMonitorService.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final destination =
        currentUser == null ? const LoginPinPage() : const AppScaffold();

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      locale: const Locale('id', 'ID'),
      supportedLocales: const [
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeFocus(
            excluding: !_splashRemoved && !_splashFadingOut,
            child: destination,
          ),
          if (!_splashRemoved)
            IgnorePointer(
              ignoring: _splashFadingOut,
              child: AnimatedOpacity(
                opacity: _splashFadingOut ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOut,
                onEnd: () {
                  if (_splashFadingOut && mounted && !_splashRemoved) {
                    setState(() => _splashRemoved = true);
                  }
                },
                child: SplashScreen(
                  onLoad: _bootstrapRealtimeAlerts,
                  onCompleted: _handleSplashCompleted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
