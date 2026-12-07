import '../models/mahasiswa.dart';
import 'api_client.dart';

/// Layanan REST API untuk resource mahasiswa.
class MahasiswaApi {
  final ApiClient client;

  MahasiswaApi(this.client);

  static const String _endpoint = 'mahasiswa.php';

  Future<List<Mahasiswa>> semua() async {
    final data = await client.request(_endpoint, 'GET');
    if (data is! List) {
      throw ApiException('Format daftar mahasiswa tidak sesuai');
    }
    return data
        .map((item) => Mahasiswa.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> tambah({
    required String nim,
    required String nama,
    required String prodi,
    required int angkatan,
    required String email,
  }) async {
    await client.request(
      _endpoint,
      'POST',
      body: {
        'nim': nim,
        'nama': nama,
        'prodi': prodi,
        'angkatan': angkatan,
        'email': email,
      },
    );
  }

  Future<void> ubah(
    Mahasiswa mahasiswa, {
    required String nim,
    required String nama,
    required String prodi,
    required int angkatan,
    required String email,
  }) async {
    await client.request(
      _endpoint,
      'PUT',
      id: mahasiswa.id,
      body: {
        'nim': nim,
        'nama': nama,
        'prodi': prodi,
        'angkatan': angkatan,
        'email': email,
      },
    );
  }

  Future<void> ubahAngkatan(Mahasiswa mahasiswa, int angkatan) async {
    await client.request(
      _endpoint,
      'PATCH',
      id: mahasiswa.id,
      body: {'angkatan': angkatan},
    );
  }

  Future<void> hapus(Mahasiswa mahasiswa) async {
    await client.request(_endpoint, 'DELETE', id: mahasiswa.id);
  }

  void close() => client.close();
}
