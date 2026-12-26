import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/service_alarm_helper.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/services_provider.dart';
import 'service_detail_page.dart';
import 'service_form_page.dart';
import 'widgets/service_card.dart';

/// Daftar seluruh servis barang diterima dengan pencarian & filter status.
class ServiceListPage extends ConsumerStatefulWidget {
  const ServiceListPage({super.key});

  @override
  ConsumerState<ServiceListPage> createState() => _ServiceListPageState();
}

class _ServiceListPageState extends ConsumerState<ServiceListPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(allServiceOrdersProvider);
    final query = ref.watch(serviceSearchQueryProvider).trim().toLowerCase();
    final filter = ref.watch(serviceListFilterProvider);
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Servis'),
        actions: [
          IconButton(
            tooltip: 'Terima Servis Baru',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ServiceFormPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Cari nama, kode servis, HP, merek, keluhan...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref.read(serviceSearchQueryProvider.notifier).state =
                              '';
                        },
                      ),
              ),
              onChanged: (v) {
                ref.read(serviceSearchQueryProvider.notifier).state = v;
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: ServiceListFilter.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final f = ServiceListFilter.values[i];
                final selected = filter == f;
                return ChoiceChip(
                  label: Text(f.label),
                  selected: selected,
                  onSelected: (_) {
                    ref.read(serviceListFilterProvider.notifier).state = f;
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ordersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Gagal memuat servis: $err')),
              data: (orders) {
                final now = DateTime.now();
                final filtered = orders.where((o) {
                  final status = ServiceStatus.fromCode(o.status);
                  final alarm = ServiceAlarmHelper.activeAlarmFor(o, now: now);

                  final matchesFilter = switch (filter) {
                    ServiceListFilter.semua => true,
                    ServiceListFilter.lewatBatas =>
                      alarm != null && alarm.isOverdue,
                    ServiceListFilter.diterima =>
                      status == ServiceStatus.diterima,
                    ServiceListFilter.prosesCek =>
                      status == ServiceStatus.prosesCek,
                    ServiceListFilter.pengerjaan =>
                      status == ServiceStatus.pengerjaan,
                    ServiceListFilter.selesai =>
                      status == ServiceStatus.selesai,
                    ServiceListFilter.sudahDiambil =>
                      status == ServiceStatus.sudahDiambil,
                    ServiceListFilter.dibatalkan =>
                      status == ServiceStatus.dibatalkan,
                  };
                  if (!matchesFilter) return false;

                  if (query.isEmpty) return true;
                  final haystack = [
                    o.serviceCode,
                    o.customerName,
                    o.customerPhone,
                    o.deviceType,
                    o.brandModel,
                    o.complaint,
                    o.cancelReason,
                    o.technicianName,
                  ].join(' ').toLowerCase();
                  return haystack.contains(query);
                }).toList();

                if (filtered.isEmpty) {
                  return EmptyState(
                    icon: Icons.build_circle_outlined,
                    title: orders.isEmpty
                        ? 'Belum ada data servis'
                        : 'Tidak ada servis sesuai filter',
                    subtitle: orders.isEmpty
                        ? 'Ketuk tombol "+ Servis Baru" untuk mencatat unit yang diterima.'
                        : 'Coba ubah kata kunci atau filter status di atas.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final order = filtered[idx];
                    return ServiceCard(
                      order: order,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ServiceDetailPage(orderId: order.id),
                          ),
                        );
                      },
                      onWhatsApp: () =>
                          contactCustomerViaWhatsApp(context, order),
                      onDelete: isAdmin
                          ? () async {
                              final ok = await showConfirmDialog(
                                context,
                                title: 'Hapus Servis?',
                                message:
                                    'Hapus ${order.serviceCode} (${order.customerName}) dari ke-2 HP?',
                                confirmLabel: 'Hapus',
                                destructive: true,
                              );
                              if (!ok) return;
                              await ServiceSyncHelper.deleteOrder(
                                ref: ref,
                                order: order,
                              );
                              if (context.mounted) {
                                showAppSnackBar(
                                  context,
                                  'Data servis berhasil dihapus.',
                                );
                              }
                            }
                          : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
