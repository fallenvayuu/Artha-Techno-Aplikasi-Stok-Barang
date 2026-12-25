import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';

/// Halaman Login PIN dengan dukungan multi-pengguna (Admin & Karyawan).
class LoginPinPage extends ConsumerStatefulWidget {
  const LoginPinPage({super.key});

  @override
  ConsumerState<LoginPinPage> createState() => _LoginPinPageState();
}

class _LoginPinPageState extends ConsumerState<LoginPinPage> {
  String _pin = '';
  bool _isSubmitting = false;
  String? _errorMessage;

  static const int _maxPinLength = 6;

  void _onDigit(String digit) {
    if (_isSubmitting || _pin.length >= _maxPinLength) return;
    setState(() {
      _pin += digit;
      _errorMessage = null;
    });
  }

  void _onBackspace() {
    if (_isSubmitting || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _errorMessage = null;
    });
  }

  void _onClear() {
    if (_isSubmitting) return;
    setState(() {
      _pin = '';
      _errorMessage = null;
    });
  }

  Future<void> _submit() async {
    if (_pin.length < 4) {
      setState(() => _errorMessage = 'Masukkan minimal 4 digit PIN');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final success =
          await ref.read(currentUserProvider.notifier).loginWithPin(_pin);
      if (!success && mounted) {
        setState(() {
          _pin = '';
          _errorMessage = 'PIN tidak cocok atau akun nonaktif.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = 'Gagal memeriksa PIN: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 40,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Header brand
                    Column(
                      children: [
                        const SizedBox(height: 16),
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            Icons.inventory_2_rounded,
                            size: 38,
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppConstants.appName,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppConstants.appSubtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'Masukkan PIN Anda',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Indikator titik PIN
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_maxPinLength, (index) {
                            final filled = index < _pin.length;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 140),
                              margin: const EdgeInsets.symmetric(horizontal: 7),
                              width: filled ? 18 : 14,
                              height: filled ? 18 : 14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: filled ? cs.primary : Colors.transparent,
                                border: Border.all(
                                  color: filled ? cs.primary : cs.outline,
                                  width: 2,
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 22,
                          child: _errorMessage != null
                              ? Text(
                                  _errorMessage!,
                                  style: TextStyle(
                                    color: cs.error,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                )
                              : Text(
                                  'Default: Admin ${AppConstants.defaultAdminPin} • Karyawan ${AppConstants.defaultStaffPin}',
                                  style: TextStyle(
                                    color: cs.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Keypad angka besar ramah satu tangan
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Column(
                        children: [
                          _buildKeyRow(['1', '2', '3']),
                          const SizedBox(height: 12),
                          _buildKeyRow(['4', '5', '6']),
                          const SizedBox(height: 12),
                          _buildKeyRow(['7', '8', '9']),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _PinActionKey(
                                  label: 'Hapus',
                                  icon: Icons.backspace_outlined,
                                  onTap: _onBackspace,
                                  onLongPress: _onClear,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _PinDigitKey(
                                  digit: '0',
                                  onTap: () => _onDigit('0'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SizedBox(
                                  height: 64,
                                  child: FilledButton(
                                    onPressed: _isSubmitting ? null : _submit,
                                    style: FilledButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                    ),
                                    child: _isSubmitting
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 28,
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Mode offline • Data tersimpan lokal di perangkat',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildKeyRow(List<String> digits) {
    return Row(
      children: [
        for (int i = 0; i < digits.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: _PinDigitKey(
              digit: digits[i],
              onTap: () => _onDigit(digits[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _PinDigitKey extends StatelessWidget {
  const _PinDigitKey({
    required this.digit,
    required this.onTap,
  });

  final String digit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          height: 64,
          child: Center(
            child: Text(
              digit,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinActionKey extends StatelessWidget {
  const _PinActionKey({
    required this.label,
    required this.icon,
    required this.onTap,
    this.onLongPress,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: label,
      child: Material(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          onLongPress: onLongPress,
          child: SizedBox(
            height: 64,
            child: Center(
              child: Icon(icon, color: cs.onSurfaceVariant, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}
