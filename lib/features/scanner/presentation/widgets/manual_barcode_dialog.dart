import 'package:flutter/material.dart';

/// Dialog input barcode / SKU / nomor seri manual jika kamera gagal membaca.
Future<String?> showManualBarcodeDialog(
  BuildContext context, {
  String title = 'Input Barcode Manual',
  String label = 'Barcode / SKU',
  String hint = 'Contoh: 8991234567890',
}) async {
  final controller = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: const Icon(Icons.qr_code_2_rounded),
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return '$label tidak boleh kosong';
            }
            return null;
          },
          onFieldSubmitted: (_) {
            if (formKey.currentState?.validate() ?? false) {
              Navigator.of(ctx).pop(controller.text.trim());
            }
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState?.validate() ?? false) {
              Navigator.of(ctx).pop(controller.text.trim());
            }
          },
          child: const Text('Lanjutkan'),
        ),
      ],
    ),
  );

  controller.dispose();
  return result;
}
