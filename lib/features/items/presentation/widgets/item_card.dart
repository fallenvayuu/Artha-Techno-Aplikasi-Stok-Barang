import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';

/// Kartu ringkas barang pada daftar barang.
class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.showPurchasePrice,
    required this.onTap,
    this.onDelete,
  });

  final Item item;
  final bool showPurchasePrice;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isLowStock = item.stock <= item.minStock;
    final stockColor = item.stock == 0
        ? AppTheme.dangerColor
        : (isLowStock ? AppTheme.warningColor : AppTheme.successColor);

    final hasPhoto = item.photoPath != null &&
        item.photoPath!.isNotEmpty &&
        File(item.photoPath!).existsSync();

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail foto barang
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 62,
                  height: 62,
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.7),
                  child: hasPhoto
                      ? Image.file(
                          File(item.photoPath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            _categoryIcon(item.category),
                            color: cs.primary,
                            size: 28,
                          ),
                        )
                      : Icon(
                          _categoryIcon(item.category),
                          color: cs.primary,
                          size: 28,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              // Informasi barang
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (onDelete != null)
                          SizedBox(
                            width: 30,
                            height: 26,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Hapus Barang',
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: cs.error,
                              ),
                              onPressed: onDelete,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        item.category,
                        if (item.modelType.trim().isNotEmpty &&
                            item.modelType.trim() != '-')
                          item.modelType.trim(),
                        if (item.brand.isNotEmpty) item.brand,
                        item.condition,
                      ].join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.qr_code_2_rounded,
                          size: 14,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.barcode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                        if (item.rackLocation.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            'Rak ${item.rackLocation}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppFormatters.rupiah(item.salePrice),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: cs.primary,
                              ),
                            ),
                            if (showPurchasePrice)
                              Text(
                                'Beli: ${AppFormatters.rupiah(item.purchasePrice)}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: stockColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Stok: ${item.stock}',
                            style: TextStyle(
                              color: stockColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'laptop':
        return Icons.laptop_mac_rounded;
      case 'pc':
      case 'komputer':
        return Icons.desktop_windows_rounded;
      case 'printer':
        return Icons.print_rounded;
      case 'aksesori':
        return Icons.headphones_rounded;
      case 'sparepart':
        return Icons.memory_rounded;
      default:
        return Icons.inventory_2_rounded;
    }
  }
}
