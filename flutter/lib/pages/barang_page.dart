import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/barang.dart';
import '../services/api_client.dart';
import '../services/barang_api.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/data_state_view.dart';
import '../widgets/search_field.dart';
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
  final TextEditingController _searchCtrl = TextEditingController();
  List<Barang> _daftar = [];
  String _query = '';
  bool _loading = false;
  bool _busy = false;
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
    _searchCtrl.dispose();
    if (_ownsApi) _api.close();
    super.dispose();
  }

  List<Barang> get _filtered {
    if (_query.isEmpty) return _daftar;
    final q = _query.toLowerCase();
    return _daftar
        .where(
          (b) =>
              b.nama.toLowerCase().contains(q) ||
              b.kode.toLowerCase().contains(q),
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

  Future<void> _konfirmasiHapus(Barang barang) async {
    final setuju = await showConfirmDeleteDialog(
      context,
      title: 'Hapus barang?',
      message: 'Hapus ${barang.nama} (${barang.kode}) dari inventaris?',
    );
    if (setuju && mounted) {
      await _aksi(() => _api.hapus(barang));
    }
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
          if (_loading || _busy) const LinearProgressIndicator(),
          SearchField(
            controller: _searchCtrl,
            hintText: 'Cari kode atau nama barang...',
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _busy ? null : () => _bukaForm(),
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
            : 'Daftar barang masih kosong. Tekan tombol + untuk menambah.',
      );
    }
    final items = _filtered;
    if (items.isEmpty) {
      return const DataStateView(
        icon: Icons.search_off_rounded,
        title: 'Tidak Ditemukan',
        message: 'Tidak ada barang yang cocok dengan kata kunci pencarian.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 88),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final b = items[index];
        return Card(
          key: ValueKey('barang-${b.id}'),
          child: ListTile(
            title: Text(b.nama, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${b.kode} | Stok: ${b.stok}'),
            trailing: Wrap(
              spacing: 2,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit',
                  onPressed: _busy ? null : () => _bukaForm(barang: b),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: 'Tambah stok',
                  onPressed: _busy ? null : () => _tambahSatuStok(b),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Hapus',
                  onPressed: _busy ? null : () => _konfirmasiHapus(b),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
