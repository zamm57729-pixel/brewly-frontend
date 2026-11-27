import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'admin_product_form_screen.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  List<Product> _produk = [];
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      final produk = await ApiService.getProducts();

      if (!mounted) return;
      setState(() {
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

  Future<void> _bukaForm({Product? produk}) async {
    final tersimpan = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminProductFormScreen(produk: produk),
      ),
    );

    if (tersimpan == true) await _muat();
  }

  Future<void> _hapus(Product produk) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Hapus produk?'),
          content: Text(
            '"${produk.nama}" akan dihapus dari daftar produk.',
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Hapus', style: TextStyle(color: AppColors.merah)),
            ),
          ],
        );
      },
    );

    if (setuju != true || !mounted) return;

    try {
      final token = await Session.token();
      if (!mounted) return;

      if (token == null) {
        tampilkanPesan(context, 'Sesi berakhir, silakan login ulang.', error: true);
        return;
      }

      await ApiService.deleteProduct(token: token, id: produk.id);

      if (!mounted) return;
      tampilkanPesan(context, 'Produk dihapus');
      await _muat();
    } on ApiException catch (error) {
      if (!mounted) return;
      tampilkanPesan(context, error.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Produk')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(),
        backgroundColor: AppColors.coffee,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: AppBackground(child: _isi()),
    );
  }

  Widget _isi() {
    if (_memuat) return const LoadingView();
    if (_error != null) return ErrorView(pesan: _error!, onRetry: _muat);

    if (_produk.isEmpty) {
      return const EmptyView(
        icon: Icons.local_cafe_outlined,
        judul: 'Belum ada produk',
        pesan: 'Tambahkan produk pertama lewat tombol di bawah.',
      );
    }

    return RefreshIndicator(
      color: AppColors.coffee,
      onRefresh: _muat,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
        itemCount: _produk.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final produk = _produk[index];

          return InkWell(
            onTap: () => _bukaForm(produk: produk),
            borderRadius: BorderRadius.circular(16),
            child: AppCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductImage(
                    gambar: produk.gambar,
                    width: 58,
                    height: 58,
                    radius: 12,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                produk.nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkCoffee,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: produk.tersedia
                                    ? AppColors.hijau.withValues(alpha: 0.12)
                                    : AppColors.merah.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                produk.tersedia ? 'Tersedia' : 'Nonaktif',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: produk.tersedia
                                      ? AppColors.hijau
                                      : AppColors.merah,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${produk.namaKategori} • Stok ${produk.stok}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textGrey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              rupiah(produk.harga),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.coffee,
                              ),
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () => _bukaForm(produk: produk),
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: AppColors.coffee,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () => _hapus(produk),
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: AppColors.merah,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
