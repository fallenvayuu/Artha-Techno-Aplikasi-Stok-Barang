import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/service_alarm_helper.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/services_provider.dart';
import 'service_form_page.dart';

/// Halaman detail proses servis dengan aksi transisi status, alarm, WA, & riwayat.
class ServiceDetailPage extends ConsumerWidget {
  const ServiceDetailPage({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(serviceOrderByIdProvider(orderId));
    final isAdmin = ref.watch(isAdminProvider);

    return orderAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: const Text('Detail Servis')),
        body: Center(child: Text('Gagal memuat data: $err')),
      ),
      data: (order) {
        if (order == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Servis')),
            body: const Center(
              child: Text('Data servis sudah dihapus.'),
            ),
          );
        }

        return _ServiceDetailBody(order: order, isAdmin: isAdmin);
      },
    );
  }
}

class _ServiceDetailBody extends ConsumerWidget {
  const _ServiceDetailBody({required this.order, required this.isAdmin});

  final ServiceOrder order;
  final bool isAdmin;

  Future<void> _deleteOrder(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus Servis?',
      message:
          'Data servis ${order.serviceCode} (${order.customerName}) akan dihapus di ke-2 HP.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!ok) return;

    await ServiceSyncHelper.deleteOrder(ref: ref, order: order);
    if (context.mounted) {
      showAppSnackBar(context, 'Data servis berhasil dihapus.');
      Navigator.of(context).pop();
    }
  }

  Future<void> _editAlarm(BuildContext context, WidgetRef ref) async {
    final alarm = ServiceAlarmHelper.activeAlarmFor(order);
    if (alarm == null) return;
    final actor = ref.read(currentUserProvider);
    if (actor == null) return;

    final picked = await pickDateTime(context, initial: alarm.dueAt);
    if (picked == null) return;

    final result = await ref.read(serviceDaoProvider).updateAlarmSchedule(
          existing: order,
          newAlarmAt: picked,
          actor: actor,
        );
    await ServiceSyncHelper.afterOrderMutated(
      ref: ref,
      order: result.order,
      log: result.log,
      eventTitle: 'Jadwal Alarm Diubah',
      actor: actor,
    );
    if (context.mounted) {
      showAppSnackBar(
        context,
        'Alarm diperbarui ke ${AppFormatters.dateTime(picked)}.',
      );
    }
  }

  Future<void> _startChecking(BuildContext context, WidgetRef ref) async {
    final actor = ref.read(currentUserProvider);
    if (actor == null) return;

    final defaultAlarm =
        DateTime.now().add(const Duration(days: AppConstants.checkAlarmDays));
    final result = await ref.read(serviceDaoProvider).transitionStatus(
          existing: order,
          nextStatus: ServiceStatus.prosesCek,
          actor: actor,
          customAlarmAt: defaultAlarm,
          customFollowupAt: DateTime.now()
              .add(const Duration(days: AppConstants.checkFollowupDays)),
        );
    await ServiceSyncHelper.afterOrderMutated(
      ref: ref,
      order: result.order,
      log: result.log,
      eventTitle: 'Masuk Proses Cek (Alarm 2 Hari)',
      actor: actor,
    );
    if (context.mounted) {
      showAppSnackBar(
        context,
        'Status diubah ke Proses Cek. Alarm 2 hari disetel otomatis.',
      );
    }
  }

  Future<void> _showStartWorkSheet(BuildContext context, WidgetRef ref) async {
    final actor = ref.read(currentUserProvider);
    if (actor == null) return;

    final diagCtrl = TextEditingController(text: order.diagnosis);
    final estCtrl = TextEditingController(
      text: order.estimatedCost > 0
          ? AppFormatters.number(order.estimatedCost)
          : '',
    );
    final techCtrl = TextEditingController(text: order.technicianName);
    var deadline =
        DateTime.now().add(const Duration(days: AppConstants.workDeadlineDays));

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            4,
            18,
            MediaQuery.viewInsetsOf(ctx).bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Mulai Pengerjaan (Target 7 Hari)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: diagCtrl,
                  minLines: 2,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Hasil Cek / Diagnosa',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: estCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsSeparatorFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Estimasi Biaya Disetujui (Rp)',
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: techCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama Teknisi',
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.alarm_rounded,
                    color: AppTheme.warningColor,
                  ),
                  title: const Text('Alarm Batas Selesai (Maks. 1 Minggu)'),
                  subtitle: Text(AppFormatters.dateTime(deadline)),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () async {
                    final picked = await pickDateTime(ctx, initial: deadline);
                    if (picked != null) setState(() => deadline = picked);
                  },
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  icon: const Icon(Icons.build_rounded),
                  label: const Text('Konfirmasi & Mulai Pengerjaan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true) {
      final result = await ref.read(serviceDaoProvider).transitionStatus(
            existing: order,
            nextStatus: ServiceStatus.pengerjaan,
            actor: actor,
            diagnosis: diagCtrl.text,
            estimatedCost: AppFormatters.parseInt(estCtrl.text),
            technicianName: techCtrl.text,
            customAlarmAt: deadline,
          );
      await ServiceSyncHelper.afterOrderMutated(
        ref: ref,
        order: result.order,
        log: result.log,
        eventTitle: 'Mulai Pengerjaan Servis',
        actor: actor,
        extraNote:
            'Alarm selesai: ${AppFormatters.dateTime(deadline)}',
      );
      if (context.mounted) {
        showAppSnackBar(
          context,
          'Masuk tahap Pengerjaan. Alarm 7 hari disetel otomatis.',
        );
      }
    }

    diagCtrl.dispose();
    estCtrl.dispose();
    techCtrl.dispose();
  }

  Future<void> _showCompleteSheet(BuildContext context, WidgetRef ref) async {
    final actor = ref.read(currentUserProvider);
    if (actor == null) return;

    final actionCtrl = TextEditingController(text: order.repairAction);
    final baseCost =
        order.finalCost > 0 ? order.finalCost : order.estimatedCost;
    final finalCostCtrl = TextEditingController(
      text: baseCost > 0 ? AppFormatters.number(baseCost) : '',
    );
    var pickupDeadline = DateTime.now()
        .add(const Duration(days: AppConstants.pickupDeadlineDays));

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            4,
            18,
            MediaQuery.viewInsetsOf(ctx).bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Tandai Servis Selesai',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: actionCtrl,
                  minLines: 2,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Tindakan Perbaikan / Sparepart Diganti',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: finalCostCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsSeparatorFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Biaya Akhir Servis (Rp)',
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.event_rounded,
                    color: AppTheme.successColor,
                  ),
                  title: const Text('Batas Pengambilan (Maks. 1 Bulan)'),
                  subtitle: Text(AppFormatters.dateTime(pickupDeadline)),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () async {
                    final picked =
                        await pickDateTime(ctx, initial: pickupDeadline);
                    if (picked != null) setState(() => pickupDeadline = picked);
                  },
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.successColor,
                  ),
                  onPressed: () => Navigator.of(ctx).pop(true),
                  icon: const Icon(Icons.task_alt_rounded),
                  label: const Text('Tandai Selesai & Siap Diambil'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true) {
      final result = await ref.read(serviceDaoProvider).transitionStatus(
            existing: order,
            nextStatus: ServiceStatus.selesai,
            actor: actor,
            repairAction: actionCtrl.text,
            finalCost: AppFormatters.parseInt(finalCostCtrl.text),
            customAlarmAt: pickupDeadline,
          );
      await ServiceSyncHelper.afterOrderMutated(
        ref: ref,
        order: result.order,
        log: result.log,
        eventTitle: 'Servis Selesai & Siap Diambil!',
        actor: actor,
        extraNote:
            'Batas pengambilan: ${AppFormatters.date(pickupDeadline)}',
      );
      if (context.mounted) {
        showAppSnackBar(
          context,
          'Servis ditandai Selesai! Alarm ambil 1 bulan disetel otomatis.',
        );
      }
    }

    actionCtrl.dispose();
    finalCostCtrl.dispose();
  }

  Future<void> _showPickupSheet(BuildContext context, WidgetRef ref) async {
    final actor = ref.read(currentUserProvider);
    if (actor == null) return;

    final whoCtrl = TextEditingController(text: order.customerName);
    final baseCost =
        order.finalCost > 0 ? order.finalCost : order.estimatedCost;
    final costCtrl = TextEditingController(
      text: baseCost > 0 ? AppFormatters.number(baseCost) : '',
    );
    var payment = order.paymentMethod.isNotEmpty
        ? order.paymentMethod
        : AppConstants.paymentMethods.first;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            4,
            18,
            MediaQuery.viewInsetsOf(ctx).bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Serah Terima / Sudah Diambil',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: whoCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama Pengambil',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: costCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsSeparatorFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Total Pembayaran (Rp)',
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppConstants.paymentMethods.map((m) {
                    return ChoiceChip(
                      label: Text(m),
                      selected: payment == m,
                      onSelected: (_) => setState(() => payment = m),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(true),
                  icon: const Icon(Icons.handshake_rounded),
                  label: const Text('Konfirmasi Sudah Diambil'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true) {
      final result = await ref.read(serviceDaoProvider).transitionStatus(
            existing: order,
            nextStatus: ServiceStatus.sudahDiambil,
            actor: actor,
            pickedUpBy: whoCtrl.text,
            finalCost: AppFormatters.parseInt(costCtrl.text),
            paymentMethod: payment,
          );
      await ServiceSyncHelper.afterOrderMutated(
        ref: ref,
        order: result.order,
        log: result.log,
        eventTitle: 'Unit Sudah Diambil Customer',
        actor: actor,
      );
      if (context.mounted) {
        showAppSnackBar(
          context,
          'Servis selesai & sudah diambil. Semua alarm dinonaktifkan.',
        );
      }
    }

    whoCtrl.dispose();
    costCtrl.dispose();
  }

  Future<void> _showCancelSheet(BuildContext context, WidgetRef ref) async {
    final actor = ref.read(currentUserProvider);
    if (actor == null) return;

    var selectedReason = AppConstants.cancelReasonPresets.first;
    final noteCtrl = TextEditingController();

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            4,
            18,
            MediaQuery.viewInsetsOf(ctx).bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Cancel / Batalkan Servis',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.dangerColor,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Pilih alasan pembatalan (wajib diisi):',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppConstants.cancelReasonPresets.map((reason) {
                    return ChoiceChip(
                      label: Text(reason),
                      selected: selectedReason == reason,
                      onSelected: (_) =>
                          setState(() => selectedReason = reason),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  minLines: 2,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Detail Alasan / Catatan Tambahan',
                    hintText: 'Contoh: Customer merasa biaya LCD terlalu tinggi',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.dangerColor,
                  ),
                  onPressed: () {
                    if (selectedReason == 'Lainnya' &&
                        noteCtrl.text.trim().isEmpty) {
                      showAppSnackBar(
                        ctx,
                        'Tulis detail alasan jika memilih "Lainnya".',
                        isError: true,
                      );
                      return;
                    }
                    Navigator.of(ctx).pop(true);
                  },
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Konfirmasi Cancel Servis'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true) {
      final result = await ref.read(serviceDaoProvider).transitionStatus(
            existing: order,
            nextStatus: ServiceStatus.dibatalkan,
            actor: actor,
            cancelReason: selectedReason,
            cancelNote: noteCtrl.text,
          );
      await ServiceSyncHelper.afterOrderMutated(
        ref: ref,
        order: result.order,
        log: result.log,
        eventTitle: 'Servis Dibatalkan (Cancel)',
        actor: actor,
        extraNote: 'Alasan: $selectedReason',
      );
      if (context.mounted) {
        showAppSnackBar(context, 'Servis ditandai Cancel.');
      }
    }

    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final status = ServiceStatus.fromCode(order.status);
    final statusColor = ServiceAlarmHelper.statusColor(status);
    final alarm = ServiceAlarmHelper.activeAlarmFor(order);
    final logsAsync = ref.watch(serviceLogsByUuidProvider(order.syncUuid));

    return Scaffold(
      appBar: AppBar(
        title: Text(order.serviceCode),
        actions: [
          IconButton(
            tooltip: 'Edit Data Servis',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ServiceFormPage(existing: order),
                ),
              );
            },
          ),
          if (isAdmin)
            IconButton(
              tooltip: 'Hapus Servis (Admin)',
              icon: Icon(Icons.delete_outline_rounded, color: cs.error),
              onPressed: () => _deleteOrder(context, ref),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        children: [
          // Header status & pipeline
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: statusColor.withValues(alpha: 0.14),
                        child: Icon(
                          ServiceAlarmHelper.statusIcon(status),
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              status.label,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              'Masuk: ${AppFormatters.dateTime(order.receivedAt)}',
                              style: TextStyle(
                                color: cs.onSurfaceVariant,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (status == ServiceStatus.dibatalkan) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.dangerColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.dangerColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Alasan Cancel: ${order.cancelReason}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.dangerColor,
                            ),
                          ),
                          if (order.cancelNote.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(order.cancelNote),
                          ],
                        ],
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 14),
                    _StatusPipelineRow(current: status),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Kartu Alarm Aktif
          if (alarm != null)
            Card(
              color: alarm.accentColor.withValues(alpha: 0.07),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: alarm.accentColor.withValues(alpha: 0.4),
                  width: 1.3,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          alarm.isOverdue
                              ? Icons.warning_amber_rounded
                              : Icons.alarm_on_rounded,
                          color: alarm.accentColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            alarm.kind.label,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: alarm.accentColor,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _editAlarm(context, ref),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Ubah'),
                        ),
                      ],
                    ),
                    Text(
                      alarm.title,
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${AppFormatters.dateTime(alarm.dueAt)} • ${alarm.countdownText}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        color: alarm.accentColor,
                      ),
                    ),
                    if (alarm.secondaryDueAt != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Batas akhir 3 hari: ${AppFormatters.dateTime(alarm.secondaryDueAt!)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

          if (alarm != null) const SizedBox(height: 12),

          // Kartu Customer + tombol WhatsApp 1-ketuk
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Customer & Kontak',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(label: 'Nama', value: order.customerName),
                  _InfoRow(
                    label: 'No. HP / WA',
                    value: order.customerPhone.isEmpty
                        ? '-'
                        : order.customerPhone,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF15803D),
                            minimumSize: const Size(0, 44),
                          ),
                          onPressed: () =>
                              contactCustomerViaWhatsApp(context, order),
                          icon: const Icon(Icons.chat_rounded, size: 18),
                          label: const Text('Info via WhatsApp'),
                        ),
                      ),
                      if (order.customerPhone.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        IconButton.outlined(
                          tooltip: 'Salin Nomor HP',
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: order.customerPhone),
                            );
                            if (context.mounted) {
                              showAppSnackBar(context, 'Nomor HP disalin.');
                            }
                          },
                          icon: const Icon(Icons.copy_rounded),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Data Unit & Kerusakan
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail Unit & Proses',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(label: 'Jenis', value: order.deviceType),
                  _InfoRow(label: 'Merek / Tipe', value: order.brandModel),
                  if (order.serialNumber.isNotEmpty)
                    _InfoRow(label: 'No. Seri', value: order.serialNumber),
                  if (order.accessories.isNotEmpty)
                    _InfoRow(label: 'Kelengkapan', value: order.accessories),
                  if (order.physicalCondition.isNotEmpty)
                    _InfoRow(
                        label: 'Kondisi Fisik', value: order.physicalCondition),
                  _InfoRow(label: 'Keluhan', value: order.complaint),
                  if (order.diagnosis.isNotEmpty)
                    _InfoRow(label: 'Hasil Cek', value: order.diagnosis),
                  if (order.repairAction.isNotEmpty)
                    _InfoRow(label: 'Tindakan', value: order.repairAction),
                  if (order.technicianName.isNotEmpty)
                    _InfoRow(label: 'Teknisi', value: order.technicianName),
                  if (order.receivedByName.isNotEmpty)
                    _InfoRow(label: 'Diterima Oleh', value: order.receivedByName),
                  if (order.pickedUpBy.isNotEmpty)
                    _InfoRow(label: 'Diambil Oleh', value: order.pickedUpBy),
                  if (order.notes.isNotEmpty)
                    _InfoRow(label: 'Catatan', value: order.notes),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Biaya
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Biaya Servis',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    label: 'Estimasi',
                    value: AppFormatters.rupiah(order.estimatedCost),
                  ),
                  _InfoRow(
                    label: 'Biaya Akhir',
                    value: AppFormatters.rupiah(order.finalCost),
                    boldValue: true,
                  ),
                  if (order.paymentMethod.isNotEmpty)
                    _InfoRow(label: 'Pembayaran', value: order.paymentMethod),
                  if (isAdmin)
                    _InfoRow(
                      label: 'Modal (Admin)',
                      value: AppFormatters.rupiah(order.internalCost),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Riwayat perubahan status
          const Padding(
            padding: EdgeInsets.only(left: 2, bottom: 8),
            child: Text(
              'Riwayat Proses Servis',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
          logsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Gagal memuat riwayat: $e'),
            data: (logs) {
              if (logs.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text('Belum ada riwayat perubahan.'),
                  ),
                );
              }
              return Card(
                child: Column(
                  children: [
                    for (var i = 0; i < logs.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      ListTile(
                        dense: true,
                        leading: Icon(
                          ServiceAlarmHelper.statusIcon(
                            ServiceStatus.fromCode(logs[i].toStatus),
                          ),
                          color: ServiceAlarmHelper.statusColor(
                            ServiceStatus.fromCode(logs[i].toStatus),
                          ),
                          size: 20,
                        ),
                        title: Text(
                          logs[i].note,
                          style: const TextStyle(fontSize: 13),
                        ),
                        subtitle: Text(
                          '${AppFormatters.dateTime(logs[i].createdAt)} • ${logs[i].actorName} (${logs[i].actorRole})',
                          style: const TextStyle(fontSize: 11.5),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: status.isActive
          ? SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Row(
                children: [
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.dangerColor,
                      side: const BorderSide(color: AppTheme.dangerColor),
                    ),
                    onPressed: () => _showCancelSheet(context, ref),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildPrimaryAction(context, ref, status),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  Widget _buildPrimaryAction(
    BuildContext context,
    WidgetRef ref,
    ServiceStatus status,
  ) {
    switch (status) {
      case ServiceStatus.diterima:
        return FilledButton.icon(
          onPressed: () => _startChecking(context, ref),
          icon: const Icon(Icons.troubleshoot_rounded),
          label: const Text('Mulai Proses Cek'),
        );
      case ServiceStatus.prosesCek:
        return FilledButton.icon(
          onPressed: () => _showStartWorkSheet(context, ref),
          icon: const Icon(Icons.build_rounded),
          label: const Text('Mulai Pengerjaan'),
        );
      case ServiceStatus.pengerjaan:
        return FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.successColor,
          ),
          onPressed: () => _showCompleteSheet(context, ref),
          icon: const Icon(Icons.task_alt_rounded),
          label: const Text('Tandai Selesai'),
        );
      case ServiceStatus.selesai:
        return FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0F766E),
          ),
          onPressed: () => _showPickupSheet(context, ref),
          icon: const Icon(Icons.handshake_rounded),
          label: const Text('Sudah Diambil'),
        );
      case ServiceStatus.sudahDiambil:
      case ServiceStatus.dibatalkan:
        return const SizedBox.shrink();
    }
  }
}

class _StatusPipelineRow extends StatelessWidget {
  const _StatusPipelineRow({required this.current});
  final ServiceStatus current;

  static const _steps = [
    ServiceStatus.diterima,
    ServiceStatus.prosesCek,
    ServiceStatus.pengerjaan,
    ServiceStatus.selesai,
    ServiceStatus.sudahDiambil,
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = _steps.indexOf(current);
    final cs = Theme.of(context).colorScheme;

    return Row(
      children: List.generate(_steps.length, (i) {
        final done = i <= currentIndex;
        final color = done
            ? ServiceAlarmHelper.statusColor(_steps[i])
            : cs.outlineVariant;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 3,
                      color: i == 0 ? Colors.transparent : color,
                    ),
                  ),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? color : cs.surface,
                      border: Border.all(color: color, width: 2),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 3,
                      color: i == _steps.length - 1
                          ? Colors.transparent
                          : (i < currentIndex ? color : cs.outlineVariant),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _steps[i] == ServiceStatus.sudahDiambil
                    ? 'Diambil'
                    : _steps[i] == ServiceStatus.prosesCek
                        ? 'Cek'
                        : _steps[i] == ServiceStatus.pengerjaan
                            ? 'Kerja'
                            : _steps[i].label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: i == currentIndex ? FontWeight.w800 : FontWeight.w500,
                  color: done ? color : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.boldValue = false,
  });

  final String label;
  final String value;
  final bool boldValue;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: TextStyle(fontSize: 12.8, color: cs.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.2,
                fontWeight: boldValue ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
