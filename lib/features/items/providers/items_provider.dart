import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../models/item_filter.dart';

/// Stream seluruh barang dari SQLite.
final allItemsStreamProvider = StreamProvider<List<Item>>((ref) {
  return ref.watch(itemDaoProvider).watchAllItems();
});

/// Stream peta itemId -> daftar nomor seri (untuk pencarian cepat).
final serialNumbersMapProvider =
    StreamProvider<Map<int, List<String>>>((ref) {
  return ref.watch(itemDaoProvider).watchAllSerialNumbersMap();
});

/// State filter daftar barang.
final itemFilterProvider = StateProvider<ItemFilter>((ref) {
  return const ItemFilter();
});

/// Hasil daftar barang setelah disaring pencarian, kategori, kondisi, dan stok menipis.
final filteredItemsProvider = Provider<AsyncValue<List<Item>>>((ref) {
  final itemsAsync = ref.watch(allItemsStreamProvider);
  final filter = ref.watch(itemFilterProvider);
  final snMap = ref.watch(serialNumbersMapProvider).valueOrNull ?? const {};

  return itemsAsync.whenData((items) {
    final q = filter.query.trim().toLowerCase();
    return items.where((item) {
      if (filter.category != null && item.category != filter.category!.code) {
        return false;
      }
      if (filter.condition != null &&
          item.condition != filter.condition!.code) {
        return false;
      }
      if (filter.lowStockOnly && item.stock > item.minStock) {
        return false;
      }
      if (q.isNotEmpty) {
        final serials = snMap[item.id] ?? const [];
        final matchesSerial =
            serials.any((sn) => sn.toLowerCase().contains(q));
        final matchesText = item.name.toLowerCase().contains(q) ||
            item.barcode.toLowerCase().contains(q) ||
            item.brand.toLowerCase().contains(q) ||
            item.modelType.toLowerCase().contains(q) ||
            item.rackLocation.toLowerCase().contains(q) ||
            item.supplier.toLowerCase().contains(q) ||
            matchesSerial;
        if (!matchesText) return false;
      }
      return true;
    }).toList();
  });
});

/// Stream satu barang berdasarkan ID.
final itemDetailProvider = StreamProvider.family<Item?, int>((ref, itemId) {
  return ref.watch(itemDaoProvider).watchItemById(itemId);
});

/// Stream daftar nomor seri untuk satu barang.
final itemSerialNumbersProvider =
    StreamProvider.family<List<SerialNumber>, int>((ref, itemId) {
  return ref.watch(itemDaoProvider).watchSerialNumbersForItem(itemId);
});
