import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inventaris_flutter/pages/home_page.dart';
import 'package:inventaris_flutter/services/api_client.dart';
import 'package:inventaris_flutter/services/barang_api.dart';
import 'package:inventaris_flutter/services/mahasiswa_api.dart';

void main() {
  testWidgets('Menampilkan 2 menu utama dan memuat data barang & mahasiswa', (tester) async {
    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/barang.php')) {
        return http.Response(
          jsonEncode([
            {'id': 1, 'kode': 'B001', 'nama': 'Laptop', 'stok': 5},
          ]),
          200,
        );
      }
      if (request.url.path.endsWith('/mahasiswa.php')) {
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'nim': '240111014',
              'nama': "Tegar Rifa'i",
              'prodi': 'Teknik Informatika',
              'angkatan': 2024,
              'email': 'tegar@uhb.ac.id',
            },
          ]),
          200,
        );
      }
      return http.Response('{"error":"Not found"}', 404);
    });

    final apiClient = ApiClient(mockClient);
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          barangApi: BarangApi(apiClient),
          mahasiswaApi: MahasiswaApi(apiClient),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Inventaris Barang'), findsOneWidget);
    expect(find.text('Data Mahasiswa'), findsOneWidget);
    expect(find.text('Laptop'), findsOneWidget);

    await tester.tap(find.text('Data Mahasiswa'));
    await tester.pumpAndSettle();

    expect(find.text("Tegar Rifa'i"), findsOneWidget);
    expect(find.textContaining('240111014'), findsOneWidget);
  });
}
