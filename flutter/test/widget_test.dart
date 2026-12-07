import 'package:flutter_test/flutter_test.dart';
import 'package:inventaris_flutter/main.dart';

void main() {
  testWidgets('Menampilkan kerangka awal aplikasi', (tester) async {
    await tester.pumpWidget(const InventarisApp());
    expect(find.text('Inventaris Laboratorium'), findsOneWidget);
  });
}
