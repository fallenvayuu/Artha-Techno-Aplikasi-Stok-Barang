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

class StockInFormPage extends ConsumerStatefulWidget {
  const StockInFormPage({super.key, required this.item});

  final Item item;

  @override
  ConsumerState<StockInFormPage> createState() => _StockInFormPageState();
}

class _StockInFormPageState extends ConsumerState<StockInFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _supplierCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _snInputCtrl;

  DateTime _txDate = DateTime.now();
  final List<String> _serialNumbers = [];
  bool _saving = false;

  ItemCategory get _category => ItemCategory.fromCode(widget.item.category);

  @override
  void initState() {
    super.initState();
    _qtyCtrl = TextEditingController(
      text: _category.requiresSerialNumber ? '0' : '1',
    );
    _supplierCtrl = TextEditingController(text: widget.item.supplier);
    _priceCtrl = TextEditingController(
      text: widget.item.purchasePrice > 0
          ? AppFormatters.number(widget.item.purchasePrice)
          : '',
    );
    _notesCtrl = TextEditingController();
    _snInputCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _supplierCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
    _snInputCtrl.dispose();
    super.dispose();
  }

  void _addSerialNumbers() {
    final parsed = AppFormatters.parseSerialNumbers(_snInputCtrl.text);
    if (parsed.isEmpty) return;
    setState(() {
      for (final sn in parsed) {
        if (!_serialNumbers.contains(sn)) {
          _serialNumbers.add(sn);
        }
      }
      _snInputCtrl.clear();
      if (_category.requiresSerialNumber) {
        _qtyCtrl.text = _serialNumbers.length.toString();
      }
    });
  }

  Future<void> _scanSerial() async {
    final code = await scanSingleCode(
      context,
      title: 'Scan Nomor Seri Masuk',
      subtitle: 'Scan barcode nomor seri unit yang masuk',
    );
    if (code == null || code.trim().isEmpty) return;
    final sn = code.trim();
    if (_serialNumbers.contains(sn)) {
      if (mounted) {
        showAppSnackBar(context, 'Nomor seri "$sn" sudah ada di daftar.');
      }
      return;
    }
    setState(() {
      _serialNumbers.add(sn);
      if (_category.requiresSerialNumber) {
        _qtyCtrl.text = _serialNumbers.length.toString();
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
    final isAdmin = ref.read(isAdminProvider);
    if (user == null) return;

    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (_category.requiresSerialNumber && _serialNumbers.length != qty) {
      showAppSnackBar(
        context,
        'Tambahkan tepat $qty nomor seri untuk ${_category.label}.',
        isError: true,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final purchasePrice =
          isAdmin ? AppFormatters.parseInt(_priceCtrl.text) : null;
      final txId = await ref.read(transactionDaoProvider).recordStockIn(
            itemId: widget.item.id,
            userId: user.id,
            quantity: qty,
            transactionDate: _txDate,
            supplier: _supplierCtrl.text,
            purchasePrice: purchasePrice,
            serialNumbers: _serialNumbers,
            notes: _notesCtrl.text,
          );
      // Tampilkan pop-up notifikasi SEKETIKA (tanpa menunggu jaringan Firestore!).
      unawaited(
        NotificationService.instance.showStockInNotification(
          itemName: widget.item.name,
          quantity: qty,
          newStock: widget.item.stock + qty,
          actorName: user.name,
          actorRole: UserRole.fromCode(user.role),
          supplier: _supplierCtrl.text,
          unitPurchasePrice: purchasePrice ?? widget.item.purchasePrice,
          showPurchasePrice: isAdmin,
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
          'Berhasil mencatat $qty unit barang masuk.',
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
    final isAdmin = ref.watch(isAdminProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Barang Masuk')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
          children: [
            // Info barang ringkas
            Card(
              color: AppTheme.successColor.withValues(alpha: 0.08),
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
                      '${widget.item.category} • Stok saat ini: ${widget.item.stock} unit',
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

            TextFormField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Jumlah Masuk *',
                prefixIcon: const Icon(Icons.add_circle_outline_rounded),
                helperText: _category.requiresSerialNumber
                    ? 'Otomatis mengikuti jumlah nomor seri yang dimasukkan'
                    : null,
              ),
              validator: (v) =>
                  AppValidators.positiveInt(v, label: 'Jumlah masuk'),
            ),
            const SizedBox(height: 12),

            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Masuk *',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(AppFormatters.date(_txDate)),
              ),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _supplierCtrl,
              decoration: const InputDecoration(
                labelText: 'Supplier',
                prefixIcon: Icon(Icons.local_shipping_outlined),
              ),
            ),
            const SizedBox(height: 12),

            if (isAdmin) ...[
              TextFormField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandsSeparatorFormatter()],
                decoration: const InputDecoration(
                  labelText: 'Harga Beli per Unit (Rp) *',
                  prefixText: 'Rp ',
                ),
                validator: (v) => AppValidators.rupiah(v, label: 'Harga beli'),
              ),
              const SizedBox(height: 12),
            ],

            // Nomor seri (wajib untuk Laptop, PC, Printer; opsional lainnya)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _category.requiresSerialNumber
                          ? 'Nomor Seri (${_serialNumbers.length} unit) *'
                          : 'Nomor Seri (Opsional)',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _snInputCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Tambah No. Seri',
                              hintText: 'Pisahkan koma/baris',
                            ),
                            onSubmitted: (_) => _addSerialNumbers(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip: 'Scan SN',
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                          onPressed: _scanSerial,
                        ),
                        const SizedBox(width: 4),
                        IconButton.filled(
                          tooltip: 'Tambah SN',
                          icon: const Icon(Icons.add_rounded),
                          onPressed: _addSerialNumbers,
                        ),
                      ],
                    ),
                    if (_serialNumbers.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: _serialNumbers
                            .map(
                              (sn) => InputChip(
                                label: Text(
                                  sn,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12,
                                  ),
                                ),
                                onDeleted: () {
                                  setState(() {
                                    _serialNumbers.remove(sn);
                                    if (_category.requiresSerialNumber) {
                                      _qtyCtrl.text =
                                          _serialNumbers.length.toString();
                                    }
                                  });
                                },
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan',
                hintText: 'Nomor nota, kondisi kardus, dll.',
              ),
            ),
            const SizedBox(height: 22),

            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.successColor,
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
              label: const Text('Simpan Barang Masuk'),
            ),
          ],
        ),
      ),
    );
  }
}
