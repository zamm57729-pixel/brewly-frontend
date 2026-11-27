import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// Daftar produk untuk kasir: hanya melihat harga dan stok, tanpa akses ubah.
class KasirProductsScreen extends StatefulWidget {
  const KasirProductsScreen({super.key});

  @override
  State<KasirProductsScreen> createState() => _KasirProductsScreenState();
}

class _KasirProductsScreenState extends State<KasirProductsScreen> {
  final _search = TextEditingController();

  List<Product> _produk = [];
  List<Category> _kategori = [];
  int? _kategoriDipilih;
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      final kategori = await ApiService.getCategories();
      final produk = await ApiService.getProducts();

      if (!mounted) return;
      setState(() {
        _kategori = kategori;
        _produk = produk;
        _memuat = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _memuat = false;
      });
    }
  }

  List<Product> get _tampil {
    final kata = _search.text.trim().toLowerCase();

    return _produk.where((produk) {
      final cocokKategori =
          _kategoriDipilih == null || produk.idCategory == _kategoriDipilih;
      final cocokNama = kata.isEmpty || produk.nama.toLowerCase().contains(kata);
      return cocokKategori && cocokNama;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Produk'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _memuat ? null : _muat,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: AppBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Cari produk...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                          },
                        ),
                ),
              ),
            ),
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _chip('Semua', null),
                  ..._kategori.map(
                    (kategori) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _chip(kategori.nama, kategori.id),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _isi()),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, int? id) {
    final dipilih = _kategoriDipilih == id;

    return GestureDetector(
      onTap: () => setState(() => _kategoriDipilih = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: dipilih ? AppColors.coffee : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: dipilih ? AppColors.coffee : AppColors.latte,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: dipilih ? Colors.white : AppColors.darkCoffee,
          ),
        ),
      ),
    );
  }

  Widget _isi() {
    if (_memuat) return const LoadingView(pesan: 'Memuat produk...');
    if (_error != null) return ErrorView(pesan: _error!, onRetry: _muat);

    final produk = _tampil;

    if (produk.isEmpty) {
      return const EmptyView(
        icon: Icons.local_cafe_outlined,
        judul: 'Produk tidak ditemukan',
        pesan: 'Coba kata kunci atau kategori lain.',
      );
    }

    return RefreshIndicator(
      color: AppColors.coffee,
      onRefresh: _muat,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        itemCount: produk.length,
        separatorBuilder: (_, _) => const SizedBox(height: 9),
        itemBuilder: (context, index) {
          final item = produk[index];
          final habis = !item.tersedia || item.stok <= 0;

          return AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ProductImage(
                  gambar: item.gambar,
                  width: 56,
                  height: 56,
                  radius: 11,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkCoffee,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.namaKategori} • Stok ${item.stok}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rupiah(item.harga),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.coffee,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusChip(
                  status: habis ? 'cancelled' : 'paid',
                  label: habis ? 'Habis' : 'Tersedia',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
