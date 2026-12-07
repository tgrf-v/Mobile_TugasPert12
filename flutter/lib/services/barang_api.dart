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

  void close() => client.close();
}
