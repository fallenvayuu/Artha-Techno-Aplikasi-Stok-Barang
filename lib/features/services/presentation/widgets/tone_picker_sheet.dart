import 'package:flutter/material.dart';

import '../../../../core/services/native_alarm_service.dart';
import '../../../../core/widgets/confirm_dialog.dart';

/// Bottom sheet pemilih nada dering alarm:
/// 1) Ambil file audio dari penyimpanan perangkat (MP3/WAV/M4A/OGG)
/// 2) Pilih lewat system ringtone picker bawaan HP (Vivo/Oppo/Xiaomi/Tecno/Infinix/dll.)
/// 3) Daftar lengkap audio bawaan HP yang terdeteksi otomatis + tombol ▶ Preview suara.
Future<AlarmToneOption?> showAlarmTonePickerSheet(
  BuildContext context, {
  String currentUri = '',
  bool includeUseDefaultOption = false,
}) {
  return showModalBottomSheet<AlarmToneOption>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _TonePickerSheetBody(
      currentUri: currentUri,
      includeUseDefaultOption: includeUseDefaultOption,
    ),
  );
}

class _TonePickerSheetBody extends StatefulWidget {
  const _TonePickerSheetBody({
    required this.currentUri,
    required this.includeUseDefaultOption,
  });

  final String currentUri;
  final bool includeUseDefaultOption;

  @override
  State<_TonePickerSheetBody> createState() => _TonePickerSheetBodyState();
}

class _TonePickerSheetBodyState extends State<_TonePickerSheetBody> {
  DeviceBrandInfo _brand = const DeviceBrandInfo(
    brand: 'Android',
    manufacturer: '',
    model: '',
  );
  List<AlarmToneOption> _tones = const [];
  bool _loading = true;
  String _categoryFilter = 'Semua';
  String _search = '';
  String? _playingUri;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    NativeAlarmService.instance.stopPreview();
    super.dispose();
  }

  Future<void> _loadData() async {
    final brand = await NativeAlarmService.instance.getDeviceInfo();
    final tones = await NativeAlarmService.instance.listDeviceAlarmTones();
    if (!mounted) return;
    setState(() {
      _brand = brand;
      _tones = tones;
      _loading = false;
    });
  }

  Future<void> _togglePreview(String uri) async {
    if (_playingUri == uri) {
      await NativeAlarmService.instance.stopPreview();
      if (mounted) setState(() => _playingUri = null);
      return;
    }
    setState(() => _playingUri = uri);
    final ok = await NativeAlarmService.instance.previewTone(uri);
    if (!ok && mounted) {
      setState(() => _playingUri = null);
      showAppSnackBar(
        context,
        'Tidak bisa memutar nada ini di perangkat.',
        isError: true,
      );
    }
  }

  Future<void> _pickFromStorage() async {
    await NativeAlarmService.instance.stopPreview();
    final picked = await NativeAlarmService.instance.pickAudioFromStorage();
    if (picked != null && mounted) {
      Navigator.of(context).pop(picked);
    }
  }

  Future<void> _openSystemPicker() async {
    await NativeAlarmService.instance.stopPreview();
    final picked = await NativeAlarmService.instance
        .openSystemRingtonePicker(currentUri: widget.currentUri);
    if (picked != null && mounted) {
      Navigator.of(context).pop(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final maxH = MediaQuery.sizeOf(context).height * 0.85;

    final filtered = _tones.where((t) {
      if (_categoryFilter != 'Semua' && t.category != _categoryFilter) {
        return false;
      }
      if (_search.trim().isNotEmpty &&
          !t.title.toLowerCase().contains(_search.trim().toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    return SizedBox(
      height: maxH,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih Nada Dering Alarm',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  'Perangkat terdeteksi: ${_brand.displayLabel} '
                  '• Mendukung Vivo, Oppo, Xiaomi, Tecno, Infinix & merk lainnya',
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),

                // Ambil dari penyimpanan HP + Pemilih nada bawaan sistem
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: _pickFromStorage,
                        icon: const Icon(Icons.audio_file_outlined, size: 18),
                        label: const Text(
                          'Audio Penyimpanan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: _openSystemPicker,
                        icon: const Icon(Icons.music_note_outlined, size: 18),
                        label: const Text(
                          'Sistem HP',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Cari nada alarm / dering bawaan HP...',
                    prefixIcon: Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Semua', 'Alarm', 'Dering', 'Notif'].map((cat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: _categoryFilter == cat,
                          onSelected: (_) =>
                              setState(() => _categoryFilter = cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                    children: [
                      if (widget.includeUseDefaultOption)
                        ListTile(
                          leading: Icon(
                            Icons.settings_backup_restore_rounded,
                            color: cs.primary,
                          ),
                          title: const Text(
                            'Ikuti Nada Default Alarm Aplikasi',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          trailing: widget.currentUri.isEmpty
                              ? Icon(Icons.check_circle_rounded,
                                  color: cs.primary)
                              : null,
                          onTap: () {
                            NativeAlarmService.instance.stopPreview();
                            Navigator.of(context).pop(
                              const AlarmToneOption(
                                uri: '',
                                title: '',
                                category: 'Default',
                              ),
                            );
                          },
                        ),
                      if (filtered.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Tidak ada nada bawaan ditemukan.\n'
                            'Gunakan tombol "Audio Penyimpanan" atau "Sistem HP" di atas.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                        )
                      else
                        ...filtered.map((tone) {
                          final selected = tone.uri == widget.currentUri;
                          final playing = tone.uri == _playingUri;
                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            selected: selected,
                            leading: IconButton(
                              tooltip: playing ? 'Hentikan' : 'Putar contoh',
                              icon: Icon(
                                playing
                                    ? Icons.stop_circle_rounded
                                    : Icons.play_circle_outline_rounded,
                                color: playing ? cs.error : cs.primary,
                                size: 28,
                              ),
                              onPressed: () => _togglePreview(tone.uri),
                            ),
                            title: Text(
                              tone.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${tone.category} • Bawaan ${_brand.brand}',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            trailing: selected
                                ? Icon(
                                    Icons.check_circle_rounded,
                                    color: cs.primary,
                                  )
                                : const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              NativeAlarmService.instance.stopPreview();
                              Navigator.of(context).pop(tone);
                            },
                          );
                        }),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
