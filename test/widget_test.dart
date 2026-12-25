import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cv_artha_techno_stok/app.dart';

void main() {
  testWidgets('Menampilkan layar Login PIN saat pertama dibuka',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ArthaTechnoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CV Artha Techno'), findsOneWidget);
    expect(find.text('Masukkan PIN Anda'), findsOneWidget);
  });
}
