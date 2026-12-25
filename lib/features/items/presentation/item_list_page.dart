import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/services/cloud_sync_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../reports/providers/reports_provider.dart';
import '../providers/items_provider.dart';
import 'item_detail_page.dart';
import 'item_form_page.dart';
import 'widgets/item_card.dart';

class ItemListPage extends ConsumerStatefulWidget {
  const ItemListPage({super.key});

  @override
  ConsumerState<ItemListPage> createState() => _ItemListPageState();
}

class _ItemListPageState extends ConsumerState<ItemListPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(itemFilterProvider);
    final itemsAsync = ref.watch(filteredItemsProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Barang'),
        actions: [
          IconButton(
            tooltip: 'Tambah Barang Baru',
            icon: const Icon(Icons.add_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ItemFormPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Kolom pencarian
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                ref.read(itemFilterProvider.notifier).state =
                    filter.copyWith(query: value);
              },
              decoration: InputDecoration(
                hintText: 'Cari nama, barcode, merek, rak, atau no. seri...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: filter.query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(itemFilterProvider.notifier).state =
                              filter.copyWith(query: '');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Filter kategori
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: const Text('Semua'),
                  selected: filter.category == null,
                  onSelected: (_) {
                    ref.read(itemFilterProvider.notifier).state =
                        filter.copyWith(clearCategory: true);
                  },
                ),
                const SizedBox(width: 8),
                ...ItemCategory.values.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(cat.label),
                      selected: filter.category == cat,
                      onSelected: (selected) {
                        ref.read(itemFilterProvider.notifier).state =
                            selected
                                ? filter.copyWith(category: cat)
                                : filter.copyWith(clearCategory: true);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Filter kondisi & stok menipis
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  avatar: Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: filter.lowStockOnly ? cs.primary : null,
                  ),
                  label: const Text('Stok Menipis'),
                  selected: filter.lowStockOnly,
                  onSelected: (selected) {
                    ref.read(itemFilterProvider.notifier).state =
                        filter.copyWith(lowStockOnly: selected);
                  },
                ),
                const SizedBox(width: 8),
                ...ItemCondition.values.map(
                  (cond) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cond.label),
                      selected: filter.condition == cond,
                      onSelected: (selected) {
                        ref.read(itemFilterProvider.notifier).state =
                            selected
                                ? filter.copyWith(condition: cond)
                                : filter.copyWith(clearCondition: true);
                      },
                    ),
                  ),
                ),
                if (filter.hasActiveFilter) ...[
                  const SizedBox(width: 4),
                  ActionChip(
                    label: const Text('Reset'),
                    onPressed: () {
                      ref.read(itemFilterProvider.notifier).state =
                          filter.copyWith(
                        clearCategory: true,
                        clearCondition: true,
                        lowStockOnly: false,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 6),

          // Daftar barang
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Gagal memuat data: $err')),
              data: (items) {
                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: filter.query.isNotEmpty || filter.hasActiveFilter
                        ? 'Tidak ada barang yang cocok'
                        : 'Belum ada data barang',
                    subtitle: filter.query.isNotEmpty || filter.hasActiveFilter
                        ? 'Coba ubah kata kunci pencarian atau filter.'
                        : 'Scan barcode atau ketuk tombol Tambah untuk memasukkan barang pertama.',
                    action: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ItemFormPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Tambah Barang'),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final item = items[idx];
                    return ItemCard(
                      item: item,
                      showPurchasePrice: isAdmin,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ItemDetailPage(itemId: item.id),
                          ),
                        );
                      },
                      onDelete: isAdmin
                          ? () async {
                              final confirmed = await showConfirmDialog(
                                context,
                                title: 'Hapus Barang?',
                                message:
                                    'Hapus "${item.name}" (${item.barcode}, stok ${item.stock} unit)?\n\nFoto, nomor seri, dan riwayat transaksi barang ini juga akan terhapus di semua HP.',
                                confirmLabel: 'Hapus',
                                destructive: true,
                              );
                              if (!confirmed) return;

                              final dao = ref.read(itemDaoProvider);
                              final deletedBarcode =
                                  await dao.deleteItemById(item.id);
                              if (deletedBarcode != null) {
                                unawaited(
                                  ref
                                      .read(cloudSyncServiceProvider)
                                      .deleteItemRemote(deletedBarcode),
                                );
                                final remaining = await dao.getAllItems();
                                unawaited(
                                  NotificationService.instance
                                      .syncWarrantyReminders(remaining),
                                );
                              }
                              ref.invalidate(dashboardSummaryProvider);
                              ref.invalidate(reportSummaryProvider);
                              if (context.mounted) {
                                showAppSnackBar(
                                  context,
                                  'Barang "${item.name}" berhasil dihapus.',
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
