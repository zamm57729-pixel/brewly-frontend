import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/cart.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _jumlah = 1;

  @override
  Widget build(BuildContext context) {
    final produk = widget.product;
    final bisaDibeli = produk.tersedia && produk.stok > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          ValueListenableBuilder<int>(
            valueListenable: Cart.instance.jumlahItem,
            builder: (context, jumlah, _) {
              return IconButton(
                tooltip: 'Keranjang',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
                icon: Badge(
                  isLabelVisible: jumlah > 0,
                  label: Text('$jumlah'),
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
              );
            },
          ),
        ],
      ),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(120),
                topRight: Radius.circular(120),
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkCoffee.withValues(alpha: 0.16),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(120),
                topRight: Radius.circular(120),
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              child: ProductImage(
                gambar: produk.gambar,
                width: double.infinity,
                height: 250,
                radius: 0,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(width: 16, height: 1.2, color: AppColors.accent),
              const SizedBox(width: 7),
              Text(
                produk.namaKategori.toUpperCase(),
                style: AppText.label.copyWith(
                  fontSize: 8.5,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(produk.nama, style: AppText.display(34, height: 1.05)),
          const SizedBox(height: 8),
          Text(
            rupiah(produk.harga),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.coffee,
            ),
          ),
          const SizedBox(height: 18),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tentang menu ini',
                  style: AppText.display(18),
                ),
                const SizedBox(height: 6),
                Text(
                  (produk.deskripsi == null || produk.deskripsi!.isEmpty)
                      ? 'Belum ada deskripsi untuk produk ini.'
                      : produk.deskripsi!,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.inventory_2_outlined,
                        size: 16, color: AppColors.lightCoffee),
                    const SizedBox(width: 6),
                    Text(
                      produk.stok > 0
                          ? 'Stok tersedia: ${produk.stok}'
                          : 'Stok habis',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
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
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: AppColors.paper),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DashedDivider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                child: Row(
                  children: [
                    _pengaturJumlah(bisaDibeli),
                    const SizedBox(width: 14),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: bisaDibeli ? _tambahKeKeranjang : null,
                        child: Text(
                          bisaDibeli
                              ? 'Tambah • ${rupiah(produk.harga * _jumlah)}'
                              : 'Stok habis',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pengaturJumlah(bool aktif) {
    final produk = widget.product;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.darkCoffee.withValues(alpha: 0.7),
          width: 1.1,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: aktif && _jumlah > 1
                ? () => setState(() => _jumlah--)
                : null,
            icon: const Icon(Icons.remove_rounded, size: 17),
            color: AppColors.accent,
          ),
          SizedBox(
            width: 20,
            child: Text(
              '$_jumlah',
              textAlign: TextAlign.center,
              style: AppText.display(18),
            ),
          ),
          IconButton(
            onPressed: aktif && _jumlah < produk.stok
                ? () => setState(() => _jumlah++)
                : null,
            icon: const Icon(Icons.add_rounded, size: 17),
            color: AppColors.accent,
          ),
        ],
      ),
    );
  }

  void _tambahKeKeranjang() {
    Cart.instance.tambah(widget.product, jumlah: _jumlah);
    tampilkanPesan(
      context,
      '${widget.product.nama} ($_jumlah) masuk keranjang',
    );
  }
}
