import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/services/presentation/schedule_alarms_page.dart';
import '../../features/services/presentation/service_form_page.dart';
import '../../features/services/presentation/service_list_page.dart';
import '../../features/settings/presentation/settings_page.dart';

/// Indeks tab navigasi bawah yang dapat dikontrol dari halaman lain.
final navIndexProvider = StateProvider<int>((ref) => 0);

/// Shell navigasi utama aplikasi proses servis CV Artha Techno (4 tab bersih).
class AppScaffold extends ConsumerWidget {
  const AppScaffold({super.key});

  static const _pages = [
    DashboardPage(),
    ServiceListPage(),
    ScheduleAlarmsPage(),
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
        heroTag: 'global_new_service_fab',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ServiceFormPage()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Servis Baru'),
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
            icon: Icon(Icons.build_circle_outlined),
            selectedIcon: Icon(Icons.build_circle_rounded),
            label: 'Servis',
          ),
          NavigationDestination(
            icon: Icon(Icons.alarm_outlined),
            selectedIcon: Icon(Icons.alarm_rounded),
            label: 'Jadwal',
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
