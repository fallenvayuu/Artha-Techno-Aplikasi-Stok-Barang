import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/services/cloud_sync_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';

/// Form transaksi koreksi stok (menjaga riwayat lama tetap utuh tanpa hapus data).
class StockCorrectionFormPage extends ConsumerStatefulWidget {
  const StockCorrectionFormPage({
    super.key,
    required this.item,
    this.referenceTransaction,
  });

  final Item item;
  final StockTransaction? referenceTransaction;

  @override
  ConsumerState<StockCorrectionFormPage> createState() =>
      _StockCorrectionFormPageState();
}

class _StockCorrectionFormPageState
    extends ConsumerState<StockCorrectionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _qtyCtrl = TextEditingController(text: '1');
  final _reasonCtrl = TextEditingController();
  final _serialCtrl = TextEditingController();

  bool _isIncoming = true;
  DateTime _txDate = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final refTx = widget.referenceTransaction;
    if (refTx != null) {
      final refType = TransactionType.fromCode(refTx.type);
      // Secara default arah koreksi berlawanan dengan transaksi yang dirujuk.
      _isIncoming = !refType.isIncoming;
      _qtyCtrl.text = refTx.quantity.toString();
    }
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _reasonCtrl.dispose();
    _serialCtrl.dispose();
    super.dispose();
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
    final serials = AppFormatters.parseSerialNumbers(_serialCtrl.text);

    setState(() => _saving = true);
    try {
      final txId = await ref.read(transactionDaoProvider).recordCorrection(
            itemId: widget.item.id,
            userId: user.id,
            isIncoming: _isIncoming,
            quantity: qty,
            transactionDate: _txDate,
            referenceTransactionId: widget.referenceTransaction?.id,
            serialNumbers: serials,
            reasonNote: _reasonCtrl.text,
          );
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
      ref.invalidate(dashboardSummaryProvider);
      if (mounted) {
        showAppSnackBar(context, 'Transaksi koreksi berhasil disimpan.');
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
    final refTx = widget.referenceTransaction;

    return Scaffold(
      appBar: AppBar(title: const Text('Koreksi Stok')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
          children: [
            Card(
              color: AppTheme.warningColor.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppTheme.warningColor,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.item.name,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Riwayat lama tidak dihapus. Koreksi dicatat sebagai transaksi baru agar jejak audit stok tetap rapi.'
                      '${refTx != null ? '\nMerujuk transaksi #${refTx.id} (${TransactionType.fromCode(refTx.type).label}, ${refTx.quantity} unit).' : ''}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Stok saat ini: ${widget.item.stock} unit',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'Arah Koreksi',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.add_rounded),
                  label: Text('Tambah Stok (+)'),
                ),
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.remove_rounded),
                  label: Text('Kurangi Stok (-)'),
                ),
              ],
              selected: {_isIncoming},
              onSelectionChanged: (set) {
                setState(() => _isIncoming = set.first);
              },
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Jumlah Koreksi *',
                prefixIcon: Icon(Icons.exposure_rounded),
              ),
              validator: (v) {
                final err =
                    AppValidators.positiveInt(v, label: 'Jumlah koreksi');
                if (err != null) return err;
                final parsed = int.tryParse(v!.trim()) ?? 0;
                if (!_isIncoming && parsed > widget.item.stock) {
                  return 'Stok tidak boleh minus (maks ${widget.item.stock})';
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
                  labelText: 'Tanggal Koreksi *',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(AppFormatters.date(_txDate)),
              ),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _serialCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Nomor Seri Terkait (Opsional)',
                hintText: _isIncoming
                    ? 'SN yang dipulihkan/ditambahkan (pisah koma)'
                    : 'SN yang dikoreksi keluar (pisah koma)',
              ),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _reasonCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Alasan / Catatan Koreksi *',
                hintText: 'Contoh: Salah input jumlah keluar pada nota #123',
              ),
              validator: (v) =>
                  AppValidators.requiredText(v, label: 'Alasan koreksi'),
            ),
            const SizedBox(height: 22),

            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.warningColor,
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
                  : const Icon(Icons.tune_rounded),
              label: const Text('Simpan Koreksi Stok'),
            ),
          ],
        ),
      ),
    );
  }
}
