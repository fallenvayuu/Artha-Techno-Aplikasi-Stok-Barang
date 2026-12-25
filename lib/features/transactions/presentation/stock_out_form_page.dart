import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/services/cloud_sync_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../scanner/presentation/barcode_scanner_page.dart';

class StockOutFormPage extends ConsumerStatefulWidget {
  const StockOutFormPage({super.key, required this.item});

  final Item item;

  @override
  ConsumerState<StockOutFormPage> createState() => _StockOutFormPageState();
}

class _StockOutFormPageState extends ConsumerState<StockOutFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _buyerCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _notesCtrl;

  DateTime _txDate = DateTime.now();
  OutReason _reason = OutReason.terjual;
  bool _saving = false;
  bool _loadingSerials = true;
  List<SerialNumber> _availableSerials = [];
  final Set<String> _selectedSerials = {};

  ItemCategory get _category => ItemCategory.fromCode(widget.item.category);

  @override
  void initState() {
    super.initState();
    _qtyCtrl = TextEditingController(
      text: _category.requiresSerialNumber ? '0' : '1',
    );
    _buyerCtrl = TextEditingController();
    _priceCtrl = TextEditingController(
      text: widget.item.salePrice > 0
          ? AppFormatters.number(widget.item.salePrice)
          : '',
    );
    _notesCtrl = TextEditingController();
    _loadAvailableSerials();
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _buyerCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAvailableSerials() async {
    final list = await ref
        .read(itemDaoProvider)
        .getAvailableSerialNumbers(widget.item.id);
    if (!mounted) return;
    setState(() {
      _availableSerials = list;
      _loadingSerials = false;
    });
  }

  Future<void> _scanAndSelectSerial() async {
    final code = await scanSingleCode(
      context,
      title: 'Scan Nomor Seri Keluar',
      subtitle: 'Arahkan kamera ke nomor seri unit yang akan keluar',
    );
    if (code == null || code.trim().isEmpty) return;
    final sn = code.trim();
    final found = _availableSerials.any((e) => e.serialNumber == sn);
    if (!found) {
      if (mounted) {
        showAppSnackBar(
          context,
          'Nomor seri "$sn" tidak tersedia (belum terdaftar atau sudah keluar).',
          isError: true,
        );
      }
      return;
    }
    setState(() {
      _selectedSerials.add(sn);
      if (_category.requiresSerialNumber) {
        _qtyCtrl.text = _selectedSerials.length.toString();
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _txDate,
      firstDate: DateTime(2015),
      lastDate: DateTime(2040),
      locale: const Locale('id', 'ID'),
    );
    if (picked != null) setState(() => _txDate = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (qty > widget.item.stock) {
      showAppSnackBar(
        context,
        'Stok tidak mencukupi. Tersedia hanya ${widget.item.stock} unit.',
        isError: true,
      );
      return;
    }

    if (_category.requiresSerialNumber && _selectedSerials.length != qty) {
      showAppSnackBar(
        context,
        'Pilih tepat $qty nomor seri yang tersedia untuk ${_category.label}.',
        isError: true,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final salePrice = AppFormatters.parseInt(_priceCtrl.text);
      final txId = await ref.read(transactionDaoProvider).recordStockOut(
            itemId: widget.item.id,
            userId: user.id,
            quantity: qty,
            transactionDate: _txDate,
            buyerOrDestination: _buyerCtrl.text,
            salePrice: salePrice,
            reason: _reason,
            serialNumbers: _selectedSerials.toList(),
            notes: _notesCtrl.text,
          );
      // Tampilkan pop-up notifikasi SEKETIKA (tanpa menunggu jaringan Firestore!).
      unawaited(
        NotificationService.instance.showStockOutNotification(
          itemName: widget.item.name,
          quantity: qty,
          remainingStock: widget.item.stock - qty,
          reason: _reason,
          actorName: user.name,
          actorRole: UserRole.fromCode(user.role),
          buyerOrDestination: _buyerCtrl.text,
          salePricePerUnit: salePrice,
        ),
      );
      unawaited(() async {
        final updatedItem =
            await ref.read(itemDaoProvider).getItemById(widget.item.id);
        if (updatedItem != null) {
          final db = ref.read(appDatabaseProvider);
          final tx = await (db.select(db.stockTransactions)
                ..where((t) => t.id.equals(txId)))
              .getSingleOrNull();
          final sync = ref.read(cloudSyncServiceProvider);
          await sync.pushItem(updatedItem);
          await sync.pushSerialNumbersForItem(updatedItem.id);
          if (tx != null) {
            await sync.pushTransaction(tx: tx, item: updatedItem, user: user);
          }
        }
      }());
      ref.invalidate(dashboardSummaryProvider);
      if (mounted) {
        showAppSnackBar(
          context,
          'Berhasil mencatat $qty unit barang keluar (${_reason.label}).',
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          e.toString().replaceFirst('Bad state: ', ''),
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Barang Keluar')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
          children: [
            Card(
              color: AppTheme.dangerColor.withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${widget.item.category} • Stok tersedia: ${widget.item.stock} unit',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            DropdownButtonFormField<OutReason>(
              key: ValueKey('reason_$_reason'),
              initialValue: _reason,
              decoration: const InputDecoration(
                labelText: 'Alasan Barang Keluar *',
                prefixIcon: Icon(Icons.assignment_return_outlined),
              ),
              items: OutReason.values
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text(e.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _reason = value);
              },
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Jumlah Keluar *',
                prefixIcon: const Icon(Icons.remove_circle_outline_rounded),
                helperText: 'Maksimal ${widget.item.stock} unit',
              ),
              validator: (v) {
                final err = AppValidators.positiveInt(v, label: 'Jumlah keluar');
                if (err != null) return err;
                final parsed = int.tryParse(v!.trim()) ?? 0;
                if (parsed > widget.item.stock) {
                  return 'Tidak boleh melebihi stok (${widget.item.stock})';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Keluar *',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(AppFormatters.date(_txDate)),
              ),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _buyerCtrl,
              decoration: const InputDecoration(
                labelText: 'Pembeli / Tujuan',
                hintText: 'Nama pelanggan, teknisi, atau supplier retur',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsSeparatorFormatter()],
              decoration: const InputDecoration(
                labelText: 'Harga Jual per Unit (Rp) *',
                prefixText: 'Rp ',
              ),
              validator: (v) => AppValidators.rupiah(v, label: 'Harga jual'),
            ),
            const SizedBox(height: 12),

            // Pilihan nomor seri tersedia
            if (_category.requiresSerialNumber ||
                _availableSerials.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Pilih Nomor Seri Tersedia (${_selectedSerials.length})',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Scan SN Keluar',
                            icon: const Icon(Icons.qr_code_scanner_rounded),
                            onPressed: _availableSerials.isEmpty
                                ? null
                                : _scanAndSelectSerial,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_loadingSerials)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (_availableSerials.isEmpty)
                        Text(
                          'Tidak ada nomor seri berstatus Tersedia.',
                          style: TextStyle(
                            color: cs.error,
                            fontSize: 13,
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _availableSerials.map((sn) {
                            final selected =
                                _selectedSerials.contains(sn.serialNumber);
                            return FilterChip(
                              label: Text(
                                sn.serialNumber,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                ),
                              ),
                              selected: selected,
                              onSelected: (value) {
                                setState(() {
                                  if (value) {
                                    _selectedSerials.add(sn.serialNumber);
                                  } else {
                                    _selectedSerials.remove(sn.serialNumber);
                                  }
                                  if (_category.requiresSerialNumber) {
                                    _qtyCtrl.text =
                                        _selectedSerials.length.toString();
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan',
                hintText: 'Nomor invoice, keterangan garansi, dll.',
              ),
            ),
            const SizedBox(height: 22),

            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.dangerColor,
                foregroundColor: Colors.white,
              ),
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_rounded),
              label: const Text('Simpan Barang Keluar'),
            ),
          ],
        ),
      ),
    );
  }
}
