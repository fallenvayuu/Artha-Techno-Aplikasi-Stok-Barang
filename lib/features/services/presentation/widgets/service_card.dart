import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/service_alarm_helper.dart';

/// Kartu ringkas satu unit servis untuk Beranda dan Daftar Servis.
class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.order,
    required this.onTap,
    this.onWhatsApp,
    this.onDelete,
  });

  final ServiceOrder order;
  final VoidCallback onTap;
  final VoidCallback? onWhatsApp;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final status = ServiceStatus.fromCode(order.status);
    final statusColor = ServiceAlarmHelper.statusColor(status);
    final alarm = ServiceAlarmHelper.activeAlarmFor(order);
    final displayCost = order.finalCost > 0 ? order.finalCost : order.estimatedCost;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: ikon perangkat + nama customer + status badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      ServiceAlarmHelper.deviceIcon(order.deviceType),
                      color: statusColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.customerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${order.deviceType} • ${order.brandModel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      status.label,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Keluhan / alasan cancel
              Text(
                status == ServiceStatus.dibatalkan && order.cancelReason.isNotEmpty
                    ? 'Alasan cancel: ${order.cancelReason}'
                    : 'Keluhan: ${order.complaint}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.8,
                  color: status == ServiceStatus.dibatalkan
                      ? statusColor
                      : cs.onSurface,
                ),
              ),

              const SizedBox(height: 10),

              // Baris alarm countdown atau tanggal tutup
              if (alarm != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: alarm.accentColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: alarm.accentColor.withValues(alpha: 0.32),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        alarm.isOverdue
                            ? Icons.warning_amber_rounded
                            : Icons.alarm_rounded,
                        size: 16,
                        color: alarm.accentColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${alarm.shortLabel}: ${AppFormatters.dateTime(alarm.dueAt)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.8,
                            fontWeight: FontWeight.w600,
                            color: alarm.accentColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        alarm.countdownText,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: alarm.accentColor,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 10),

              // Footer: kode servis, biaya, tombol WA & hapus (Admin)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${order.serviceCode} • ${AppFormatters.date(order.receivedAt)}',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        if (displayCost > 0)
                          Text(
                            order.finalCost > 0
                                ? AppFormatters.rupiah(order.finalCost)
                                : 'Est. ${AppFormatters.rupiah(order.estimatedCost)}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: cs.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onWhatsApp != null)
                    IconButton(
                      tooltip: 'Info Customer (WhatsApp)',
                      onPressed: onWhatsApp,
                      icon: const Icon(
                        Icons.chat_outlined,
                        color: Color(0xFF15803D),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  if (onDelete != null)
                    IconButton(
                      tooltip: 'Hapus Servis (Admin)',
                      onPressed: onDelete,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: cs.error,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
