import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/daos/item_dao.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/services/cloud_sync_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/file_storage.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../scanner/presentation/barcode_scanner_page.dart';
import 'item_detail_page.dart';

class ItemFormPage extends ConsumerStatefulWidget {
  const ItemFormPage({
    super.key,
    this.existingItem,
    this.initialBarcode,
    this.openDetailAfterCreate = true,
  });

  final Item? existingItem;
  final String? initialBarcode;
  final bool openDetailAfterCreate;

  bool get isEdit => existingItem != null;

  @override
  ConsumerState<ItemFormPage> createState() => _ItemFormPageState();
}

class _ItemFormPageState extends ConsumerState<ItemFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _barcodeCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _brandCtrl;
  late final TextEditingController _typeCtrl;
  late final TextEditingController _procCtrl;
  late final TextEditingController _ramCtrl;
  late final TextEditingController _storageCtrl;
  late final TextEditingController _otherSpecCtrl;
  late final TextEditingController _purchasePriceCtrl;
  late final TextEditingController _salePriceCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _minStockCtrl;
  late final TextEditingController _supplierCtrl;
  late final TextEditingController _rackCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _serialInputCtrl;

  late ItemCategory _category;
  late ItemCondition _condition;
  late DateTime _entryDate;
  DateTime? _expiryDate;
  String? _photoPath;
  bool _clearPhoto = false;
  bool _saving = false;
  final List<String> _serialNumbers = [];

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _barcodeCtrl = TextEditingController(
      text: item?.barcode ?? widget.initialBarcode ?? '',
    );
    _nameCtrl = TextEditingController(text: item?.name ?? '');
    _brandCtrl = TextEditingController(text: item?.brand ?? '');
    _typeCtrl = TextEditingController(text: item?.modelType ?? '');
    _procCtrl = TextEditingController(text: item?.specProcessor ?? '');
    _ramCtrl = TextEditingController(text: item?.specRam ?? '');
    _storageCtrl = TextEditingController(text: item?.specStorage ?? '');
    _otherSpecCtrl = TextEditingController(text: item?.specOther ?? '');
    _purchasePriceCtrl = TextEditingController(
      text: item != null && item.purchasePrice > 0
          ? AppFormatters.number(item.purchasePrice)
          : '',
    );
    _salePriceCtrl = TextEditingController(
      text: item != null && item.salePrice > 0
          ? AppFormatters.number(item.salePrice)
          : '',
    );
    _stockCtrl = TextEditingController(
      text: item != null ? item.stock.toString() : '0',
    );
    _minStockCtrl = TextEditingController(
      text: item != null ? item.minStock.toString() : '1',
    );
    _supplierCtrl = TextEditingController(text: item?.supplier ?? '');
    _rackCtrl = TextEditingController(text: item?.rackLocation ?? '');
    _notesCtrl = TextEditingController(text: item?.notes ?? '');
    _serialInputCtrl = TextEditingController();

    _category =
        item != null ? ItemCategory.fromCode(item.category) : ItemCategory.laptop;
    _condition =
        item != null ? ItemCondition.fromCode(item.condition) : ItemCondition.baru;
    _entryDate = item?.entryDate ?? DateTime.now();
    _expiryDate = item?.expiryDate;
    _photoPath = item?.photoPath;
  }

  @override
  void dispose() {
    _barcodeCtrl.dispose();
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _typeCtrl.dispose();
    _procCtrl.dispose();
    _ramCtrl.dispose();
    _storageCtrl.dispose();
    _otherSpecCtrl.dispose();
    _purchasePriceCtrl.dispose();
    _salePriceCtrl.dispose();
    _stockCtrl.dispose();
    _minStockCtrl.dispose();
    _supplierCtrl.dispose();
    _rackCtrl.dispose();
    _notesCtrl.dispose();
    _serialInputCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 70,
      );
      if (picked == null) return;
      final savedPath = await FileStorage.saveItemPhoto(
        picked.path,
        _barcodeCtrl.text.isNotEmpty ? _barcodeCtrl.text : 'item',
      );
      setState(() {
        _photoPath = savedPath;
        _clearPhoto = false;
      });
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Gagal mengambil foto: $e', isError: true);
      }
    }
  }

  Future<void> _pickDate({required bool isExpiry}) async {
    final initial = isExpiry ? (_expiryDate ?? DateTime.now()) : _entryDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2015),
      lastDate: DateTime(2040),
      locale: const Locale('id', 'ID'),
    );
    if (picked == null) return;
    setState(() {
      if (isExpiry) {
        _expiryDate = picked;
      } else {
        _entryDate = picked;
      }
    });
  }

  void _addSerialFromInput() {
    final parsed = AppFormatters.parseSerialNumbers(_serialInputCtrl.text);
    if (parsed.isEmpty) return;
    setState(() {
      for (final sn in parsed) {
        if (!_serialNumbers.contains(sn)) {
          _serialNumbers.add(sn);
        }
      }
      _serialInputCtrl.clear();
      if (_category.requiresSerialNumber && !widget.isEdit) {
        _stockCtrl.text = _serialNumbers.length.toString();
      }
    });
  }

  Future<void> _scanSerialNumber() async {
    final code = await scanSingleCode(
      context,
      title: 'Scan Nomor Seri',
      subtitle: 'Arahkan kamera ke barcode nomor seri unit',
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
      if (_category.requiresSerialNumber && !widget.isEdit) {
        _stockCtrl.text = _serialNumbers.length.toString();
      }
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final user = ref.read(currentUserProvider);
    final isAdmin = ref.read(isAdminProvider);
    if (user == null) return;

    final initialStock = int.tryParse(_stockCtrl.text.trim()) ?? 0;
    if (!widget.isEdit &&
        initialStock > 0 &&
        _category.requiresSerialNumber &&
        _serialNumbers.length != initialStock) {
      showAppSnackBar(
        context,
        'Kategori ${_category.label} dengan stok awal $initialStock wajib memiliki tepat $initialStock nomor seri.',
        isError: true,
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final dao = ref.read(itemDaoProvider);
      if (widget.isEdit) {
        final updated = await dao.updateItem(
          UpdateItemInput(
            id: widget.existingItem!.id,
            barcode: _barcodeCtrl.text,
            name: _nameCtrl.text,
            category: _category,
            brand: _brandCtrl.text,
            modelType: _typeCtrl.text,
            specProcessor: _procCtrl.text,
            specRam: _ramCtrl.text,
            specStorage: _storageCtrl.text,
            specOther: _otherSpecCtrl.text,
            condition: _condition,
            entryDate: _entryDate,
            expiryDate: _expiryDate,
            purchasePrice: isAdmin
                ? AppFormatters.parseInt(_purchasePriceCtrl.text)
                : null,
            salePrice: AppFormatters.parseInt(_salePriceCtrl.text),
            minStock: int.tryParse(_minStockCtrl.text.trim()) ?? 0,
            supplier: _supplierCtrl.text,
            rackLocation: _rackCtrl.text,
            photoPath: _photoPath,
            clearPhoto: _clearPhoto,
            notes: _notesCtrl.text,
          ),
        );
        await ref
            .read(cloudSyncServiceProvider)
            .pushItem(updated, allowClearPhoto: _clearPhoto);
        final allItems = await dao.getAllItems();
        await NotificationService.instance.syncWarrantyReminders(allItems);
        ref.invalidate(dashboardSummaryProvider);
        if (mounted) {
          showAppSnackBar(context, 'Data barang berhasil diperbarui.');
          Navigator.of(context).pop(true);
        }
      } else {
        final created = await dao.createItem(
          NewItemInput(
            barcode: _barcodeCtrl.text,
            name: _nameCtrl.text,
            category: _category,
            brand: _brandCtrl.text,
            modelType: _typeCtrl.text,
            specProcessor: _procCtrl.text,
            specRam: _ramCtrl.text,
            specStorage: _storageCtrl.text,
            specOther: _otherSpecCtrl.text,
            condition: _condition,
            entryDate: _entryDate,
            expiryDate: _expiryDate,
            purchasePrice: isAdmin
                ? AppFormatters.parseInt(_purchasePriceCtrl.text)
                : 0,
            salePrice: AppFormatters.parseInt(_salePriceCtrl.text),
            initialStock: initialStock,
            minStock: int.tryParse(_minStockCtrl.text.trim()) ?? 0,
            supplier: _supplierCtrl.text,
            rackLocation: _rackCtrl.text,
            photoPath: _clearPhoto ? null : _photoPath,
            notes: _notesCtrl.text,
            initialSerialNumbers: _serialNumbers,
            createdByUserId: user.id,
          ),
        );
        final sync = ref.read(cloudSyncServiceProvider);
        await sync.pushItem(created);
        await sync.pushSerialNumbersForItem(created.id);
        if (initialStock > 0) {
          final db = ref.read(appDatabaseProvider);
          final lastTx = await (db.select(db.stockTransactions)
                ..where((t) => t.itemId.equals(created.id)))
              .get();
          if (lastTx.isNotEmpty) {
            await sync.pushTransaction(
              tx: lastTx.last,
              item: created,
              user: user,
            );
          }
          await NotificationService.instance.showStockInNotification(
            itemName: created.name,
            quantity: initialStock,
            newStock: created.stock,
            actorName: user.name,
            actorRole: UserRole.fromCode(user.role),
            supplier: created.supplier,
            unitPurchasePrice: isAdmin ? created.purchasePrice : null,
            showPurchasePrice: isAdmin,
            isNewItem: true,
          );
        }
        final allItems = await dao.getAllItems();
        await NotificationService.instance.syncWarrantyReminders(allItems);
        ref.invalidate(dashboardSummaryProvider);
        if (mounted) {
          showAppSnackBar(context, 'Barang baru berhasil disimpan.');
          if (widget.openDetailAfterCreate) {
            await Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ItemDetailPage(itemId: created.id),
              ),
            );
          } else {
            Navigator.of(context).pop(true);
          }
        }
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
    final hasPhoto = !_clearPhoto &&
        _photoPath != null &&
        _photoPath!.isNotEmpty &&
        File(_photoPath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Barang' : 'Tambah Barang Baru'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
          children: [
            if (!widget.isEdit && widget.initialBarcode != null)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: cs.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Barcode "${widget.initialBarcode}" belum terdaftar. Lengkapi data barang baru.',
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onPrimaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Foto barang
            _SectionCard(
              title: 'Foto Barang',
              children: [
                if (hasPhoto)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Image.file(
                              File(_photoPath!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 8,
                          top: 8,
                          child: IconButton.filled(
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black54,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () {
                              setState(() => _clearPhoto = true);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Kamera'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Galeri'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Identitas barang
            _SectionCard(
              title: 'Identitas Barang',
              children: [
                TextFormField(
                  controller: _barcodeCtrl,
                  decoration: InputDecoration(
                    labelText: 'Barcode / SKU *',
                    prefixIcon: const Icon(Icons.qr_code_2_rounded),
                    suffixIcon: IconButton(
                      tooltip: 'Scan Barcode',
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      onPressed: () async {
                        final code = await scanSingleCode(context);
                        if (code != null) {
                          setState(() => _barcodeCtrl.text = code);
                        }
                      },
                    ),
                  ),
                  validator: (v) =>
                      AppValidators.requiredText(v, label: 'Barcode / SKU'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama Barang *',
                    hintText: 'Contoh: Laptop ASUS VivoBook 14',
                  ),
                  validator: (v) =>
                      AppValidators.requiredText(v, label: 'Nama barang'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ItemCategory>(
                  key: ValueKey('cat_$_category'),
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Kategori *'),
                  items: ItemCategory.values
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(e.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _brandCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Merek',
                          hintText: 'ASUS, Epson...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _typeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tipe / Model',
                          hintText: 'A1404ZA / L3210',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ItemCondition>(
                  key: ValueKey('cond_$_condition'),
                  initialValue: _condition,
                  decoration: const InputDecoration(labelText: 'Kondisi *'),
                  items: ItemCondition.values
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(e.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _condition = value);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Spesifikasi
            _SectionCard(
              title: 'Spesifikasi (Opsional)',
              children: [
                TextFormField(
                  controller: _procCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Prosesor',
                    hintText: 'Contoh: Intel Core i5-1235U',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _ramCtrl,
                        decoration: const InputDecoration(
                          labelText: 'RAM',
                          hintText: '8 GB DDR4',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _storageCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Penyimpanan',
                          hintText: '512 GB SSD NVMe',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _otherSpecCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Spesifikasi Lainnya',
                    hintText: 'Layar, baterai, tinta, ukuran, dll.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Harga & Stok
            _SectionCard(
              title: 'Harga & Stok',
              children: [
                if (isAdmin) ...[
                  TextFormField(
                    controller: _purchasePriceCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsSeparatorFormatter()],
                    decoration: const InputDecoration(
                      labelText: 'Harga Beli (Rp) *',
                      prefixText: 'Rp ',
                    ),
                    validator: (v) =>
                        AppValidators.rupiah(v, label: 'Harga beli'),
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _salePriceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsSeparatorFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Harga Jual (Rp) *',
                    prefixText: 'Rp ',
                  ),
                  validator: (v) => AppValidators.rupiah(v, label: 'Harga jual'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (!widget.isEdit) ...[
                      Expanded(
                        child: TextFormField(
                          controller: _stockCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Stok Awal *',
                          ),
                          validator: (v) =>
                              AppValidators.nonNegativeInt(v, label: 'Stok'),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: TextFormField(
                        controller: _minStockCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Stok Minimum *',
                        ),
                        validator: (v) => AppValidators.nonNegativeInt(
                          v,
                          label: 'Stok minimum',
                        ),
                      ),
                    ),
                  ],
                ),
                if (widget.isEdit)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Stok saat ini: ${widget.existingItem!.stock} unit. Perubahan jumlah stok dilakukan melalui transaksi Masuk, Keluar, atau Koreksi.',
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),

            // Input nomor seri awal untuk barang baru kategori Laptop/PC/Printer
            if (!widget.isEdit && _category.requiresSerialNumber) ...[
              const SizedBox(height: 12),
              _SectionCard(
                title: 'Nomor Seri Awal (${_serialNumbers.length} unit)',
                children: [
                  Text(
                    'Wajib diisi sesuai jumlah stok awal untuk kategori ${_category.label}.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _serialInputCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nomor Seri',
                            hintText: 'Pisahkan koma atau baris',
                          ),
                          onSubmitted: (_) => _addSerialFromInput(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Scan Nomor Seri',
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                        onPressed: _scanSerialNumber,
                      ),
                      const SizedBox(width: 4),
                      IconButton.filled(
                        tooltip: 'Tambah SN',
                        icon: const Icon(Icons.add_rounded),
                        onPressed: _addSerialFromInput,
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
                                  _stockCtrl.text =
                                      _serialNumbers.length.toString();
                                });
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ],

            const SizedBox(height: 12),

            // Tanggal, Supplier, Lokasi & Catatan
            _SectionCard(
              title: 'Tanggal & Penyimpanan',
              children: [
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _pickDate(isExpiry: false),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Tanggal Masuk',
                            prefixIcon: Icon(Icons.calendar_today_outlined),
                          ),
                          child: Text(AppFormatters.date(_entryDate)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _pickDate(isExpiry: true),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Expired / Akhir Garansi (Opsional)',
                            prefixIcon: Icon(Icons.event_available_outlined),
                          ),
                          child: Text(
                            _expiryDate != null
                                ? AppFormatters.date(_expiryDate!)
                                : 'Tidak ada',
                          ),
                        ),
                      ),
                    ),
                    if (_expiryDate != null) ...[
                      const SizedBox(width: 6),
                      IconButton(
                        tooltip: 'Hapus Tanggal',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() => _expiryDate = null),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _supplierCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Supplier',
                    hintText: 'Nama distributor / supplier',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _rackCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Lokasi Rak',
                    hintText: 'Contoh: A-01 / Etalase 2',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Catatan',
                    hintText: 'Keterangan tambahan...',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            FilledButton.icon(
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
                  : const Icon(Icons.save_rounded),
              label: Text(
                widget.isEdit ? 'Simpan Perubahan' : 'Simpan Barang Baru',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
