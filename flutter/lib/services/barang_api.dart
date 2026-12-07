import '../models/barang.dart';
import 'api_client.dart';

/// Layanan REST API untuk resource barang.
class BarangApi {
  final ApiClient client;

  BarangApi(this.client);

  static const String _endpoint = 'barang.php';

  Future<List<Barang>> semua() async {
    final data = await client.request(_endpoint, 'GET');
    if (data is! List) {
      throw ApiException('Format daftar barang tidak sesuai');
    }
    return data
        .map((item) => Barang.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> tambah(String kode, String nama, int stok) async {
    await client.request(
      _endpoint,
      'POST',
      body: {'kode': kode, 'nama': nama, 'stok': stok},
    );
  }

  Future<void> ubah(Barang barang, String kode, String nama, int stok) async {
    await client.request(
      _endpoint,
      'PUT',
      id: barang.id,
      body: {'kode': kode, 'nama': nama, 'stok': stok},
    );
  }

  Future<void> ubahStok(Barang barang, int stok) async {
    await client.request(
      _endpoint,
      'PATCH',
      id: barang.id,
      body: {'stok': stok},
    );
  }

  Future<void> hapus(Barang barang) async {
    await client.request(_endpoint, 'DELETE', id: barang.id);
  }

  void close() => client.close();
}
