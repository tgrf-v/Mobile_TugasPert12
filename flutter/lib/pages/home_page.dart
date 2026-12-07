import 'package:flutter/material.dart';
import '../services/barang_api.dart';
import '../services/mahasiswa_api.dart';
import 'barang_page.dart';
import 'mahasiswa_page.dart';

/// Shell utama aplikasi dengan 2 menu: Inventaris Barang dan Data Mahasiswa.
class HomePage extends StatefulWidget {
  final BarangApi? barangApi;
  final MahasiswaApi? mahasiswaApi;

  const HomePage({
    super.key,
    this.barangApi,
    this.mahasiswaApi,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      BarangPage(api: widget.barangApi),
      MahasiswaPage(api: widget.mahasiswaApi),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        elevation: 0,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventaris Barang',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Data Mahasiswa',
          ),
        ],
      ),
    );
  }
}
