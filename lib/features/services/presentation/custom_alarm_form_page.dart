import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/native_alarm_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../providers/services_provider.dart';
import 'widgets/tone_picker_sheet.dart';

/// Form Alarm Lanjutan:
/// - Pilih hari, tanggal, bulan, tahun
/// - Pilih jam & menit (24 jam)
/// - Pengulangan (sekali / setiap hari / pilih hari)
/// - Nada dering: audio bawaan HP (Vivo/Oppo/Xiaomi/Tecno/Infinix/dll.) atau file audio penyimpanan
/// - Getar ON/OFF & opsional tautkan dengan kode servis aktif.
class CustomAlarmFormPage extends ConsumerStatefulWidget {
  const CustomAlarmFormPage({super.key, this.existing});

  final CustomAlarm? existing;

  @override
  ConsumerState<CustomAlarmFormPage> createState() =>
      _CustomAlarmFormPageState();
}

class _CustomAlarmFormPageState extends ConsumerState<CustomAlarmFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _noteCtrl;

  late DateTime _selectedDateTime;
  late Set<int> _repeatDays;
  late String _toneUri;
  late String _toneTitle;
  late bool _vibrate;
  late String _serviceCode;
  bool _saving = false;

  static const _dayLabels = <int, String>{
    1: 'Sen',
    2: 'Sel',
    3: 'Rab',
    4: 'Kam',
    5: 'Jum',
    6: 'Sab',
    7: 'Min',
  };

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final defaultDate = DateTime.now().add(const Duration(hours: 1));
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    _selectedDateTime = e?.dateTime ??
        DateTime(
          defaultDate.year,
          defaultDate.month,
          defaultDate.day,
          defaultDate.hour,
          defaultDate.minute,
        );
    _repeatDays = {...?e?.repeatDays};
    _toneUri = e?.toneUri ?? '';
    _toneTitle = e?.toneTitle ?? '';
    _vibrate = e?.vibrate ?? true;
    _serviceCode = e?.serviceCode ?? '';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime.isBefore(now) ? now : _selectedDateTime,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
      locale: const Locale('id', 'ID'),
    );
    if (picked == null) return;
    setState(() {
      _selectedDateTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDateTime.hour,
        _selectedDateTime.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked == null) return;
    setState(() {
      _selectedDateTime = DateTime(
        _selectedDateTime.year,
        _selectedDateTime.month,
        _selectedDateTime.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _pickTone() async {
    final picked = await showAlarmTonePickerSheet(
      context,
      currentUri: _toneUri,
      includeUseDefaultOption: true,
    );
    if (picked == null) return;
    setState(() {
      _toneUri = picked.uri;
      _toneTitle = picked.title;
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final alarmId = widget.existing?.id ??
        (700000 + DateTime.now().millisecondsSinceEpoch.remainder(250000));
    final alarm = CustomAlarm(
      id: alarmId,
      title: _titleCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
      dateTime: _selectedDateTime,
      repeatDays: _repeatDays.toList()..sort(),
      toneUri: _toneUri,
      toneTitle: _toneTitle,
      vibrate: _vibrate,
      enabled: true,
      serviceCode: _serviceCode,
    );

    if (alarm.repeatDays.isEmpty && !alarm.dateTime.isAfter(DateTime.now())) {
      showAppSnackBar(
        context,
        'Pilih tanggal & jam di masa depan (atau aktifkan pengulangan harian).',
        isError: true,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(customAlarmsProvider.notifier).save(alarm);
      if (mounted) {
        showAppSnackBar(
          context,
          'Alarm dijadwalkan untuk ${DateFormat('EEEE, dd MMM yyyy • HH:mm', 'id_ID').format(alarm.nextTriggerAt)}',
        );
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(allServiceOrdersProvider);
    final defaultTone = ref.watch(defaultAlarmToneProvider);
    final cs = Theme.of(context).colorScheme;
    final dateFmt = DateFormat('EEEE, dd MMMM yyyy', 'id_ID');
    final timeFmt = DateFormat('HH:mm', 'id_ID');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? 'Alarm Lanjutan Baru' : 'Edit Alarm',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
            // Jam besar interaktif
            Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _pickTime,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 22,
                    horizontal: 16,
                  ),
                  child: Column(
                    children: [
                      Text(
                        timeFmt.format(_selectedDateTime),
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          color: cs.primary,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ketuk untuk ubah jam & menit (24 jam)',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Hari, Tanggal, Bulan, Tahun
            Card(
              child: ListTile(
                leading: Icon(Icons.calendar_month_rounded, color: cs.primary),
                title: const Text(
                  'Hari, Tanggal, Bulan & Tahun',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  dateFmt.format(_selectedDateTime),
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: _pickDate,
              ),
            ),

            const SizedBox(height: 12),

            // Judul & Catatan + Tautan Servis (opsional)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Judul Alarm *',
                        hintText: 'Contoh: Kabari Pak Budi / Beli LCD Laptop',
                        prefixIcon: Icon(Icons.alarm_add_rounded),
                      ),
                      validator: (v) =>
                          AppValidators.requiredText(v, label: 'Judul alarm'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _noteCtrl,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Catatan / Pesan Alarm (opsional)',
                        alignLabelWithHint: true,
                      ),
                    ),
                    ordersAsync.maybeWhen(
                      data: (orders) {
                        if (orders.isEmpty) return const SizedBox.shrink();
                        final codes = orders.map((e) => e.serviceCode).toSet();
                        final currentVal =
                            codes.contains(_serviceCode) ? _serviceCode : '';
                        return Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: DropdownButtonFormField<String>(
                            key: ValueKey('srv_$currentVal'),
                            initialValue: currentVal,
                            decoration: const InputDecoration(
                              labelText: 'Kaitkan Unit Servis (opsional)',
                              prefixIcon: Icon(Icons.build_circle_outlined),
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: '',
                                child: Text('Tidak dikaitkan'),
                              ),
                              ...orders.take(30).map(
                                    (o) => DropdownMenuItem(
                                      value: o.serviceCode,
                                      child: Text(
                                        '${o.serviceCode} • ${o.customerName}',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                            ],
                            onChanged: (v) =>
                                setState(() => _serviceCode = v ?? ''),
                          ),
                        );
                      },
                      orElse: () => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Pengulangan Hari
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Ulangi Hari',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              if (_repeatDays.length == 7) {
                                _repeatDays.clear();
                              } else {
                                _repeatDays = {1, 2, 3, 4, 5, 6, 7};
                              }
                            });
                          },
                          child: Text(
                            _repeatDays.length == 7
                                ? 'Sekali Saja'
                                : 'Setiap Hari',
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _dayLabels.entries.map((entry) {
                        final selected = _repeatDays.contains(entry.key);
                        return FilterChip(
                          label: Text(entry.value),
                          selected: selected,
                          onSelected: (v) {
                            setState(() {
                              if (v) {
                                _repeatDays.add(entry.key);
                              } else {
                                _repeatDays.remove(entry.key);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _repeatDays.isEmpty
                          ? 'Berbunyi sekali sesuai hari, tanggal & jam di atas.'
                          : 'Berulang otomatis setiap hari terpilih.',
                      style: TextStyle(
                        fontSize: 11.8,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Nada Dering & Getar
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.music_note_rounded, color: cs.primary),
                    title: const Text(
                      'Nada Dering Alarm',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      _toneUri.isEmpty
                          ? 'Default aplikasi (${defaultTone.title})'
                          : _toneTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _pickTone,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.vibration_rounded),
                    title: const Text('Getarkan Perangkat'),
                    value: _vibrate,
                    onChanged: (v) => setState(() => _vibrate = v),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: const Icon(Icons.alarm_on_rounded),
          label: Text(
            widget.existing == null ? 'Simpan & Aktifkan Alarm' : 'Simpan Alarm',
          ),
        ),
      ),
    );
  }
}
