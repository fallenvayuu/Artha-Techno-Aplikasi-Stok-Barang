import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';

/// Bottom sheet untuk melihat seluruh nomor seri per unit suatu barang.
Future<void> showSerialNumberSheet(
  BuildContext context, {
  required String itemName,
  required List<SerialNumber> serialNumbers,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final availableCount = serialNumbers
          .where((e) => e.status == SerialStatus.tersedia.code)
          .length;

      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.92,
        minChildSize: 0.35,
        builder: (_, scrollController) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Daftar Nomor Seri',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$itemName • $availableCount tersedia dari ${serialNumbers.length}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              Expanded(
                child: serialNumbers.isEmpty
                    ? const Center(
                        child: Text('Belum ada nomor seri tercatat.'),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: serialNumbers.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final sn = serialNumbers[idx];
                          final status = SerialStatus.fromCode(sn.status);
                          final color = status.isAvailable
                              ? AppTheme.successColor
                              : AppTheme.dangerColor;
                          return Card(
                            child: ListTile(
                              dense: true,
                              leading: Icon(
                                status.isAvailable
                                    ? Icons.check_circle_rounded
                                    : Icons.block_rounded,
                                color: color,
                              ),
                              title: Text(
                                sn.serialNumber,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                sn.dateOut != null
                                    ? 'Masuk ${AppFormatters.date(sn.dateIn)} • Keluar ${AppFormatters.date(sn.dateOut!)}'
                                    : 'Masuk ${AppFormatters.date(sn.dateIn)}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  status.label,
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      );
    },
  );
}
