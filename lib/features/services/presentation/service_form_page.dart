import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/services_provider.dart';
import 'service_detail_page.dart';

/// Form Terima Servis Baru atau Edit Data Servis.
class ServiceFormPage extends ConsumerStatefulWidget {
  const ServiceFormPage({super.key, this.existing});

  final ServiceOrder? existing;

  @override
  ConsumerState<ServiceFormPage> createState() => _ServiceFormPageState();
}

class _ServiceFormPageState extends ConsumerState<ServiceFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _customerNameCtrl;
  late final TextEditingController _customerPhoneCtrl;
  late final TextEditingController _brandModelCtrl;
  late final TextEditingController _serialCtrl;
  late final TextEditingController _accessoriesCtrl;
  late final TextEditingController _physicalCtrl;
  late final TextEditingController _complaintCtrl;
  late final TextEditingController _diagnosisCtrl;
  late final TextEditingController _repairCtrl;
  late final TextEditingController _estimatedCostCtrl;
  late final TextEditingController _finalCostCtrl;
  late final TextEditingController _internalCostCtrl;
  late final TextEditingController _technicianCtrl;
  late final TextEditingController _notesCtrl;

  late ServiceDeviceType _deviceType;
  late DateTime _receivedAt;
  late DateTime _checkAlarmAt;
  late DateTime _checkFollowupAt;
  bool _startCheckingImmediately = true;
  bool _saving = false;
  final Set<String> _selectedAccessories = {};

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final now = DateTime.now();

    _customerNameCtrl = TextEditingController(text: e?.customerName ?? '');
    _customerPhoneCtrl = TextEditingController(text: e?.customerPhone ?? '');
    _brandModelCtrl = TextEditingController(text: e?.brandModel ?? '');
    _serialCtrl = TextEditingController(text: e?.serialNumber ?? '');
    _accessoriesCtrl = TextEditingController(text: e?.accessories ?? '');
    _physicalCtrl = TextEditingController(text: e?.physicalCondition ?? '');
    _complaintCtrl = TextEditingController(text: e?.complaint ?? '');
    _diagnosisCtrl = TextEditingController(text: e?.diagnosis ?? '');
    _repairCtrl = TextEditingController(text: e?.repairAction ?? '');
    _estimatedCostCtrl = TextEditingController(
      text: (e?.estimatedCost ?? 0) > 0
          ? AppFormatters.number(e!.estimatedCost)
          : '',
    );
    _finalCostCtrl = TextEditingController(
      text: (e?.finalCost ?? 0) > 0 ? AppFormatters.number(e!.finalCost) : '',
    );
    _internalCostCtrl = TextEditingController(
      text: (e?.internalCost ?? 0) > 0
          ? AppFormatters.number(e!.internalCost)
          : '',
    );
    _technicianCtrl = TextEditingController(text: e?.technicianName ?? '');
    _notesCtrl = TextEditingController(text: e?.notes ?? '');

    _deviceType = e != null
        ? ServiceDeviceType.fromCode(e.deviceType)
        : ServiceDeviceType.laptop;
    _receivedAt = e?.receivedAt ?? now;
    _checkAlarmAt = e?.checkAlarmAt ??
        _receivedAt.add(const Duration(days: AppConstants.checkAlarmDays));
    _checkFollowupAt = e?.checkFollowupAt ??
        _receivedAt.add(const Duration(days: AppConstants.checkFollowupDays));

    if (e != null && e.accessories.trim().isNotEmpty) {
      for (final part in e.accessories.split(',')) {
        final trimmed = part.trim();
        if (AppConstants.accessoryPresets.contains(trimmed)) {
          _selectedAccessories.add(trimmed);
        }
      }
    }
  }

  @override
  void dispose() {
    _customerNameCtrl.dispose();
    _customerPhoneCtrl.dispose();
    _brandModelCtrl.dispose();
    _serialCtrl.dispose();
    _accessoriesCtrl.dispose();
    _physicalCtrl.dispose();
    _complaintCtrl.dispose();
    _diagnosisCtrl.dispose();
    _repairCtrl.dispose();
    _estimatedCostCtrl.dispose();
    _finalCostCtrl.dispose();
    _internalCostCtrl.dispose();
    _technicianCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _syncAccessoriesText() {
    final customParts = _accessoriesCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && !AppConstants.accessoryPresets.contains(e))
        .toList();
    final combined = [..._selectedAccessories, ...customParts];
    _accessoriesCtrl.text = combined.join(', ');
  }

  Future<void> _pickReceivedAt() async {
    final picked = await pickDateTime(context, initial: _receivedAt);
    if (picked == null) return;
    setState(() {
      _receivedAt = picked;
      if (!_isEdit) {
        _checkAlarmAt =
            picked.add(const Duration(days: AppConstants.checkAlarmDays));
        _checkFollowupAt =
            picked.add(const Duration(days: AppConstants.checkFollowupDays));
      }
    });
  }

  Future<void> _pickCheckAlarm() async {
    final picked = await pickDateTime(context, initial: _checkAlarmAt);
    if (picked == null) return;
    setState(() {
      _checkAlarmAt = picked;
      if (!_checkFollowupAt.isAfter(picked)) {
        _checkFollowupAt = picked.add(const Duration(days: 1));
      }
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final actor = ref.read(currentUserProvider);
    if (actor == null) {
      showAppSnackBar(context, 'Sesi login tidak aktif.', isError: true);
      return;
    }

    setState(() => _saving = true);
    try {
      final dao = ref.read(serviceDaoProvider);
      if (_isEdit) {
        final result = await dao.updateServiceDetails(
          existing: widget.existing!,
          customerName: _customerNameCtrl.text,
          customerPhone: _customerPhoneCtrl.text,
          deviceType: _deviceType,
          brandModel: _brandModelCtrl.text,
          serialNumber: _serialCtrl.text,
          accessories: _accessoriesCtrl.text,
          physicalCondition: _physicalCtrl.text,
          complaint: _complaintCtrl.text,
          diagnosis: _diagnosisCtrl.text,
          repairAction: _repairCtrl.text,
          estimatedCost: AppFormatters.parseInt(_estimatedCostCtrl.text),
          finalCost: AppFormatters.parseInt(_finalCostCtrl.text),
          internalCost: AppFormatters.parseInt(_internalCostCtrl.text),
          technicianName: _technicianCtrl.text,
          notes: _notesCtrl.text,
          receivedAt: _receivedAt,
          actor: actor,
        );

        await ServiceSyncHelper.afterOrderMutated(
          ref: ref,
          order: result.order,
          log: result.log,
          eventTitle: 'Data Servis Diperbarui',
          actor: actor,
        );

        if (mounted) {
          showAppSnackBar(context, 'Data servis berhasil diperbarui.');
          Navigator.of(context).pop(result.order.id);
        }
      } else {
        final result = await dao.createServiceOrder(
          customerName: _customerNameCtrl.text,
          customerPhone: _customerPhoneCtrl.text,
          deviceType: _deviceType,
          brandModel: _brandModelCtrl.text,
          serialNumber: _serialCtrl.text,
          accessories: _accessoriesCtrl.text,
          physicalCondition: _physicalCtrl.text,
          complaint: _complaintCtrl.text,
          estimatedCost: AppFormatters.parseInt(_estimatedCostCtrl.text),
          internalCost: AppFormatters.parseInt(_internalCostCtrl.text),
          technicianName: _technicianCtrl.text,
          notes: _notesCtrl.text,
          receivedAt: _receivedAt,
          checkAlarmAt: _checkAlarmAt,
          checkFollowupAt: _checkFollowupAt,
          startCheckingImmediately: _startCheckingImmediately,
          actor: actor,
        );

        await ServiceSyncHelper.afterOrderMutated(
          ref: ref,
          order: result.order,
          log: result.log,
          eventTitle: 'Servis Baru Diterima!',
          actor: actor,
          extraNote: 'Keluhan: ${result.order.complaint}',
        );

        if (mounted) {
          showAppSnackBar(
            context,
            'Servis ${result.order.serviceCode} tersimpan & disinkronkan ke ke-2 HP!',
          );
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => ServiceDetailPage(orderId: result.order.id),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          'Gagal menyimpan servis: $e',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(isAdminProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Data Servis' : 'Terima Servis Baru'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
            // Data Customer
            const _SectionTitle(label: 'Data Customer'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _customerNameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama Customer *',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) =>
                          AppValidators.requiredText(v, label: 'Nama customer'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _customerPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'No. HP / WhatsApp (opsional)',
                        hintText: '0812xxxxxxxx',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Data Unit
            const _SectionTitle(label: 'Unit Barang Diterima'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jenis Perangkat',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ServiceDeviceType.values.map((t) {
                        final selected = _deviceType == t;
                        return ChoiceChip(
                          label: Text(t.label),
                          selected: selected,
                          onSelected: (_) => setState(() => _deviceType = t),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _brandModelCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Merek / Tipe Unit *',
                        hintText: 'Contoh: Asus VivoBook A416 / Epson L3210',
                        prefixIcon: Icon(Icons.laptop_mac_rounded),
                      ),
                      validator: (v) =>
                          AppValidators.requiredText(v, label: 'Merek / tipe unit'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _serialCtrl,
                      decoration: const InputDecoration(
                        labelText: 'No. Seri / SN (opsional)',
                        prefixIcon: Icon(Icons.tag_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Kelengkapan (ketuk cepat)',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: AppConstants.accessoryPresets.map((item) {
                        final selected = _selectedAccessories.contains(item);
                        return FilterChip(
                          label: Text(item),
                          selected: selected,
                          onSelected: (v) {
                            setState(() {
                              if (v) {
                                _selectedAccessories.add(item);
                              } else {
                                _selectedAccessories.remove(item);
                              }
                              _syncAccessoriesText();
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _accessoriesCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Detail Kelengkapan',
                        hintText: 'Charger, tas, kabel power, dll.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _physicalCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Kondisi Fisik Saat Diterima',
                        hintText: 'Mulus / lecet pemakaian / engsel retak',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Keluhan & Diagnosa
            const _SectionTitle(label: 'Keluhan & Penanganan'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _complaintCtrl,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Keluhan / Kerusakan *',
                        hintText: 'Contoh: Mati total, keyboard error, tinta macet',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) =>
                          AppValidators.requiredText(v, label: 'Keluhan'),
                    ),
                    if (_isEdit) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _diagnosisCtrl,
                        minLines: 2,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Hasil Pengecekan / Diagnosa',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _repairCtrl,
                        minLines: 2,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Tindakan Perbaikan',
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _technicianCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Teknisi Penanggung Jawab (opsional)',
                        prefixIcon: Icon(Icons.engineering_outlined),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Jadwal Alarm Otomatis (khusus tambah baru)
            if (!_isEdit) ...[
              const _SectionTitle(label: 'Jadwal Alarm Pengecekan'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Langsung Masuk Proses Cek',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Jika dimatikan, status awal disimpan sebagai "Diterima"',
                        ),
                        value: _startCheckingImmediately,
                        onChanged: (v) =>
                            setState(() => _startCheckingImmediately = v),
                      ),
                      const Divider(),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.event_available_rounded),
                        title: const Text('Tanggal & Jam Diterima'),
                        subtitle: Text(AppFormatters.dateTime(_receivedAt)),
                        trailing: const Icon(Icons.edit_calendar_outlined),
                        onTap: _pickReceivedAt,
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.alarm_rounded,
                          color: Color(0xFF0369A1),
                        ),
                        title: const Text('Alarm Info Hasil Cek (2 Hari)'),
                        subtitle: Text(
                          '${AppFormatters.dateTime(_checkAlarmAt)}\n'
                          'Batas akhir 3 hari: ${AppFormatters.dateTime(_checkFollowupAt)}',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.edit_outlined),
                        onTap: _pickCheckAlarm,
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Aturan alarm otomatis:\n'
                          '• Proses Cek: alarm 2 hari & batas info customer 3 hari.\n'
                          '• Pengerjaan: alarm maksimal 7 hari (1 minggu).\n'
                          '• Selesai: alarm batas pengambilan maksimal 1 bulan (30 hari).',
                          style: TextStyle(fontSize: 12, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Biaya & Catatan
            const _SectionTitle(label: 'Estimasi Biaya & Catatan'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _estimatedCostCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [ThousandsSeparatorFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'Estimasi Biaya Servis (Rp)',
                        prefixText: 'Rp ',
                      ),
                    ),
                    if (_isEdit) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _finalCostCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [ThousandsSeparatorFormatter()],
                        decoration: const InputDecoration(
                          labelText: 'Biaya Akhir (Rp)',
                          prefixText: 'Rp ',
                        ),
                      ),
                    ],
                    if (isAdmin) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _internalCostCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [ThousandsSeparatorFormatter()],
                        decoration: const InputDecoration(
                          labelText: 'Biaya Modal Sparepart (khusus Admin)',
                          prefixText: 'Rp ',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _notesCtrl,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Tambahan (opsional)',
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.save_rounded),
          label: Text(
            _isEdit ? 'Simpan Perubahan' : 'Simpan & Sinkronkan ke 2 HP',
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}
