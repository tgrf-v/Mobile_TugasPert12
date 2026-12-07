import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/mahasiswa.dart';
import '../services/api_client.dart';
import '../services/mahasiswa_api.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/data_state_view.dart';
import '../widgets/search_field.dart';
import 'mahasiswa_form_page.dart';

class MahasiswaPage extends StatefulWidget {
  final MahasiswaApi? api;

  const MahasiswaPage({super.key, this.api});

  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  late final MahasiswaApi _api;
  late final bool _ownsApi;
  final TextEditingController _searchCtrl = TextEditingController();
  List<Mahasiswa> _daftar = [];
  String _query = '';
  bool _loading = false;
  bool _busy = false;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    _ownsApi = widget.api == null;
    _api = widget.api ?? MahasiswaApi(ApiClient(http.Client()));
    _muat();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    if (_ownsApi) _api.close();
    super.dispose();
  }

  List<Mahasiswa> get _filtered {
    if (_query.isEmpty) return _daftar;
    final q = _query.toLowerCase();
    return _daftar
        .where(
          (m) =>
              m.nama.toLowerCase().contains(q) ||
              m.nim.toLowerCase().contains(q) ||
              m.prodi.toLowerCase().contains(q) ||
              m.email.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _pesanError = null;
    });
    try {
      final hasil = await _api.semua();
      if (!mounted) return;
      setState(() => _daftar = hasil);
    } catch (e) {
      if (!mounted) return;
      setState(() => _pesanError = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _aksi(Future<void> Function() fn) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await fn();
      if (!mounted) return;
      await _muat();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _bukaForm({Mahasiswa? mahasiswa}) async {
    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => MahasiswaFormPage(mahasiswa: mahasiswa),
      ),
    );
    if (hasil == null || !mounted) return;
    await _aksi(
      () => mahasiswa == null
          ? _api.tambah(
              nim: hasil['nim'] as String,
              nama: hasil['nama'] as String,
              prodi: hasil['prodi'] as String,
              angkatan: hasil['angkatan'] as int,
              email: hasil['email'] as String,
            )
          : _api.ubah(
              mahasiswa,
              nim: hasil['nim'] as String,
              nama: hasil['nama'] as String,
              prodi: hasil['prodi'] as String,
              angkatan: hasil['angkatan'] as int,
              email: hasil['email'] as String,
            ),
    );
  }

  Future<void> _naikkanAngkatan(Mahasiswa mahasiswa) async {
    if (mahasiswa.angkatan >= 2100) return;
    await _aksi(() => _api.ubahAngkatan(mahasiswa, mahasiswa.angkatan + 1));
  }

  Future<void> _konfirmasiHapus(Mahasiswa mahasiswa) async {
    final setuju = await showConfirmDeleteDialog(
      context,
      title: 'Hapus mahasiswa?',
      message: 'Hapus ${mahasiswa.nama} (${mahasiswa.nim}) dari daftar?',
    );
    if (setuju && mounted) {
      await _aksi(() => _api.hapus(mahasiswa));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Mahasiswa'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _muat,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_loading || _busy) const LinearProgressIndicator(),
          SearchField(
            controller: _searchCtrl,
            hintText: 'Cari NIM, nama, prodi, atau email...',
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _busy ? null : () => _bukaForm(),
        tooltip: 'Tambah Mahasiswa',
        child: const Icon(Icons.person_add_alt_1),
      ),
    );
  }

  Widget _buildBody() {
    if (_pesanError != null && _daftar.isEmpty) {
      return DataStateView(
        icon: Icons.cloud_off_rounded,
        iconColor: const Color(0xFFDC2626),
        title: 'Gagal Memuat Data',
        message: _pesanError!,
        onRetry: _loading ? null : _muat,
      );
    }
    if (_daftar.isEmpty) {
      return DataStateView(
        icon: Icons.school_outlined,
        title: _loading ? 'Memuat Data...' : 'Belum Ada Mahasiswa',
        message: _loading
            ? 'Mengambil daftar mahasiswa dari server PHP + MySQL.'
            : 'Daftar mahasiswa masih kosong. Tekan tombol + untuk menambah.',
      );
    }
    final items = _filtered;
    if (items.isEmpty) {
      return const DataStateView(
        icon: Icons.search_off_rounded,
        title: 'Tidak Ditemukan',
        message: 'Tidak ada mahasiswa yang cocok dengan kata kunci pencarian.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 88),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final m = items[index];
        return Card(
          key: ValueKey('mahasiswa-${m.id}'),
          child: ListTile(
            title: Text(m.nama, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${m.nim} • ${m.prodi} (${m.angkatan})\n${m.email}'),
            isThreeLine: true,
            trailing: Wrap(
              spacing: 2,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit',
                  onPressed: _busy ? null : () => _bukaForm(mahasiswa: m),
                ),
                IconButton(
                  icon: const Icon(Icons.trending_up),
                  tooltip: 'Naikkan angkatan +1',
                  onPressed: _busy ? null : () => _naikkanAngkatan(m),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Hapus',
                  onPressed: _busy ? null : () => _konfirmasiHapus(m),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
