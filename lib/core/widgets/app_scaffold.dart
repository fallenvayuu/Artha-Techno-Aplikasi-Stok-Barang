import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/items/presentation/item_list_page.dart';
import '../../features/reports/presentation/reports_page.dart';
import '../../features/scanner/presentation/barcode_scanner_page.dart';
import '../../features/settings/presentation/settings_page.dart';

/// Indeks tab navigasi bawah yang dapat dikontrol dari halaman lain.
final navIndexProvider = StateProvider<int>((ref) => 0);

/// Shell navigasi utama aplikasi ramah satu tangan.
class AppScaffold extends ConsumerWidget {
  const AppScaffold({super.key});

  static const _pages = [
    DashboardPage(),
    ItemListPage(),
    ReportsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(navIndexProvider);

    return Scaffold(
      body: IndexedStack(
        index: index,
        children: _pages,
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'global_scan_fab',
        onPressed: () => openMainBarcodeScanner(context, ref),
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: const Text('Scan'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (next) {
          ref.read(navIndexProvider.notifier).state = next;
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2_rounded),
            label: 'Barang',
          ),
          NavigationDestination(
            icon: Icon(Icons.assessment_outlined),
            selectedIcon: Icon(Icons.assessment_rounded),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
