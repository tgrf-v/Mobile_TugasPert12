import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/barang.dart';

class BarangPage extends StatelessWidget {
  const BarangPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Tahap 1: JSON lokal untuk memahami model sebelum komunikasi HTTP.
    const jsonLokal = '[{"id":1,"kode":"B001","nama":"Laptop","stok":5}]';
    final daftar = (jsonDecode(jsonLokal) as List)
        .map((item) => Barang.fromJson(item as Map<String, dynamic>))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Inventaris Laboratorium')),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: daftar.length,
        itemBuilder: (context, index) {
          final barang = daftar[index];
          return Card(
            child: ListTile(
              title: Text(barang.nama),
              subtitle: Text('${barang.kode} | Stok: ${barang.stok}'),
            ),
          );
        },
      ),
    );
  }
}
