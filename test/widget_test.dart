import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cv_artha_techno_stok/app.dart';

void main() {
  testWidgets('Menampilkan splash screen lalu fade ke Login PIN',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ArthaTechnoApp(),
      ),
    );

    // Frame awal menampilkan splash screen CV Artha Techno.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('ARTHA TECHNO'), findsOneWidget);
    expect(find.text('CV ARTHA TECHNO'), findsOneWidget);

    // Lewati durasi tampil minimum splash (>= 2,5 detik) + fade 500 ms.
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('CV Artha Techno'), findsOneWidget);
    expect(find.text('Masukkan PIN Anda'), findsOneWidget);
  });
}
