import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';

/// Form reusable untuk tambah dan edit data mahasiswa.
class MahasiswaFormPage extends StatefulWidget {
  final Mahasiswa? mahasiswa;

  const MahasiswaFormPage({super.key, this.mahasiswa});

  @override
  State<MahasiswaFormPage> createState() => _MahasiswaFormPageState();
}

class _MahasiswaFormPageState extends State<MahasiswaFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nim;
  late final TextEditingController _nama;
  late final TextEditingController _prodi;
  late final TextEditingController _angkatan;
  late final TextEditingController _email;
  bool _submitting = false;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void initState() {
    super.initState();
    _nim = TextEditingController(text: widget.mahasiswa?.nim ?? '');
    _nama = TextEditingController(text: widget.mahasiswa?.nama ?? '');
    _prodi = TextEditingController(
      text: widget.mahasiswa?.prodi ?? 'Teknik Informatika',
    );
    _angkatan = TextEditingController(
      text: widget.mahasiswa?.angkatan.toString() ?? '2024',
    );
    _email = TextEditingController(text: widget.mahasiswa?.email ?? '');
  }

  @override
  void dispose() {
    _nim.dispose();
    _nama.dispose();
    _prodi.dispose();
    _angkatan.dispose();
    _email.dispose();
    super.dispose();
  }

  void _simpan() {
    if (_submitting || !_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    Navigator.pop(context, {
      'nim': _nim.text.trim(),
      'nama': _nama.text.trim(),
      'prodi': _prodi.text.trim(),
      'angkatan': int.parse(_angkatan.text.trim()),
      'email': _email.text.trim().toLowerCase(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.mahasiswa != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Mahasiswa' : 'Tambah Mahasiswa')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextFormField(
                  controller: _nim,
                  decoration: const InputDecoration(
                    labelText: 'NIM',
                    hintText: 'Contoh: 240111014',
                  ),
                  textCapitalization: TextCapitalization.characters,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'NIM wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _nama,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    hintText: 'Contoh: Tegar Rifa\'i',
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _prodi,
                  decoration: const InputDecoration(
                    labelText: 'Program Studi',
                    hintText: 'Contoh: Teknik Informatika',
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Program studi wajib diisi'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _angkatan,
                  decoration: const InputDecoration(
                    labelText: 'Angkatan',
                    hintText: 'Contoh: 2024',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final parsed = int.tryParse((v ?? '').trim());
                    if (parsed == null || parsed < 2000 || parsed > 2100) {
                      return 'Angkatan harus antara 2000 sampai 2100';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _email,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'Contoh: tegar@uhb.ac.id',
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final text = (v ?? '').trim();
                    if (text.isEmpty) return 'Email wajib diisi';
                    if (!_emailPattern.hasMatch(text)) {
                      return 'Format email tidak valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submitting ? null : _simpan,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(_submitting ? 'Menyimpan...' : 'Simpan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
