import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/barang.dart';
import '../services/api_client.dart';
import '../services/barang_api.dart';
import '../widgets/data_state_view.dart';
import 'barang_form_page.dart';

class BarangPage extends StatefulWidget {
  final BarangApi? api;

  const BarangPage({super.key, this.api});

  @override
  State<BarangPage> createState() => _BarangPageState();
}

class _BarangPageState extends State<BarangPage> {
  late final BarangApi _api;
  late final bool _ownsApi;
  List<Barang> _daftar = [];
  bool _loading = false;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    _ownsApi = widget.api == null;
    _api = widget.api ?? BarangApi(ApiClient(http.Client()));
    _muat();
  }

  @override
  void dispose() {
    if (_ownsApi) _api.close();
    super.dispose();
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
    try {
      await fn();
      if (!mounted) return;
      await _muat();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
  }

  Future<void> _bukaForm({Barang? barang}) async {
    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => BarangFormPage(barang: barang)),
    );
    if (hasil == null || !mounted) return;
    await _aksi(
      () => barang == null
          ? _api.tambah(
              hasil['kode'] as String,
              hasil['nama'] as String,
              hasil['stok'] as int,
            )
          : _api.ubah(
              barang,
              hasil['kode'] as String,
              hasil['nama'] as String,
              hasil['stok'] as int,
            ),
    );
  }

  Future<void> _tambahSatuStok(Barang barang) async {
    await _aksi(() => _api.ubahStok(barang, barang.stok + 1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventaris Laboratorium'),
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
          if (_loading) const LinearProgressIndicator(),
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaForm(),
        tooltip: 'Tambah Barang',
        child: const Icon(Icons.add),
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
        icon: Icons.inventory_2_outlined,
        title: _loading ? 'Memuat Data...' : 'Belum Ada Barang',
        message: _loading
            ? 'Mengambil daftar inventaris dari server PHP + MySQL.'
            : 'Daftar barang masih kosong. Tambahkan barang pertama Anda.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _daftar.length,
      itemBuilder: (context, index) {
        final b = _daftar[index];
        return Card(
          child: ListTile(
            title: Text(b.nama, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${b.kode} | Stok: ${b.stok}'),
            trailing: Wrap(
              spacing: 2,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit',
                  onPressed: () => _bukaForm(barang: b),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: 'Tambah stok',
                  onPressed: () => _tambahSatuStok(b),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
