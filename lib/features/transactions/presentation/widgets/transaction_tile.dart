import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/daos/transaction_dao.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';

/// Tile riwayat transaksi yang bersih dan informatif (tanpa tombol hapus).
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.detail,
    required this.showPurchasePrice,
    this.showItemName = false,
    this.onCorrect,
  });

  final StockTransactionDetail detail;
  final bool showPurchasePrice;
  final bool showItemName;
  final VoidCallback? onCorrect;

  @override
  Widget build(BuildContext context) {
    final tx = detail.transaction;
    final type = detail.typeEnum;
    final isIncoming = type.isIncoming;
    final isCorrection = type.isCorrection;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final Color accent;
    final IconData icon;
    if (isCorrection) {
      accent = AppTheme.warningColor;
      icon = Icons.tune_rounded;
    } else if (isIncoming) {
      accent = AppTheme.successColor;
      icon = Icons.arrow_downward_rounded;
    } else {
      accent = AppTheme.dangerColor;
      icon = Icons.arrow_upward_rounded;
    }

    final shouldShowPrice =
        type == TransactionType.keluar || showPurchasePrice;
    final serials = detail.serialNumbers;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          showItemName ? detail.itemName : type.label,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${isIncoming ? '+' : '-'}${tx.quantity}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (showItemName) type.label,
                      if (type == TransactionType.keluar &&
                          tx.outReason != null)
                        detail.outReasonEnum.label,
                      AppFormatters.date(tx.transactionDate),
                      'oleh ${detail.userName}',
                    ].join(' • '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Stok: ${tx.stockBefore} → ${tx.stockAfter}'
                    '${tx.partyName.isNotEmpty ? ' • ${tx.partyName}' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (shouldShowPrice && tx.unitPrice > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '${AppFormatters.rupiah(tx.unitPrice)} / unit '
                        '(Total: ${AppFormatters.rupiah(tx.unitPrice * tx.quantity)})',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (tx.referenceTransactionId != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        'Koreksi untuk transaksi #${tx.referenceTransactionId}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppTheme.warningColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (serials.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'SN: ${serials.join(', ')}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontFamily: 'monospace',
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  if (tx.notes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        tx.notes,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  if (onCorrect != null && !isCorrection)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: onCorrect,
                        icon: const Icon(Icons.tune_rounded, size: 15),
                        label: const Text(
                          'Koreksi',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
