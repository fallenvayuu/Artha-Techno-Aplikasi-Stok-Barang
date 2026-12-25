import '../../../core/constants/app_constants.dart';

/// Filter pencarian dan kategori/kondisi untuk daftar barang.
class ItemFilter {
  const ItemFilter({
    this.query = '',
    this.category,
    this.condition,
    this.lowStockOnly = false,
  });

  final String query;
  final ItemCategory? category;
  final ItemCondition? condition;
  final bool lowStockOnly;

  bool get hasActiveFilter =>
      category != null || condition != null || lowStockOnly;

  ItemFilter copyWith({
    String? query,
    ItemCategory? category,
    bool clearCategory = false,
    ItemCondition? condition,
    bool clearCondition = false,
    bool? lowStockOnly,
  }) {
    return ItemFilter(
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
      condition: clearCondition ? null : (condition ?? this.condition),
      lowStockOnly: lowStockOnly ?? this.lowStockOnly,
    );
  }
}
