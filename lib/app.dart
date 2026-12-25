import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/services/cloud_sync_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_scaffold.dart';
import 'features/auth/presentation/login_pin_page.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/dashboard/providers/dashboard_provider.dart';
import 'features/reports/providers/reports_provider.dart';

class ArthaTechnoApp extends ConsumerStatefulWidget {
  const ArthaTechnoApp({super.key});

  @override
  ConsumerState<ArthaTechnoApp> createState() => _ArthaTechnoAppState();
}

class _ArthaTechnoAppState extends ConsumerState<ArthaTechnoApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(cloudSyncServiceProvider).start(
            getCurrentUser: () => ref.read(currentUserProvider),
            onDataChanged: () {
              ref.invalidate(dashboardSummaryProvider);
              ref.invalidate(reportSummaryProvider);
            },
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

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
      home: currentUser == null ? const LoginPinPage() : const AppScaffold(),
    );
  }
}
