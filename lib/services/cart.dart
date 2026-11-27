import 'package:flutter/foundation.dart';

import '../models/product.dart';

class CartItem {
  final Product product;
  int jumlah;

  CartItem({required this.product, this.jumlah = 1});

  double get subtotal => product.harga * jumlah;
}

/// Keranjang belanja hanya disimpan di memori (state lokal).
/// Data transaksi tetap dikirim ke API saat checkout.
class Cart {
  Cart._();

  static final Cart instance = Cart._();

  final List<CartItem> items = [];

  /// Dipakai untuk menampilkan jumlah item di ikon keranjang.
  final ValueNotifier<int> jumlahItem = ValueNotifier<int>(0);

  double get total => items.fold<double>(0, (total, item) => total + item.subtotal);

  int get totalJumlah => items.fold<int>(0, (total, item) => total + item.jumlah);

  void tambah(Product produk, {int jumlah = 1}) {
    if (produk.stok <= 0) return;

    final index = items.indexWhere((item) => item.product.id == produk.id);

    if (index >= 0) {
      final baru = items[index].jumlah + jumlah;
      items[index].jumlah = baru > produk.stok ? produk.stok : baru;
    } else {
      items.add(
        CartItem(
          product: produk,
          jumlah: jumlah > produk.stok ? produk.stok : jumlah,
        ),
      );
    }

    _perbarui();
  }

  void ubahJumlah(int idProduk, int jumlah) {
    final index = items.indexWhere((item) => item.product.id == idProduk);
    if (index < 0) return;

    if (jumlah <= 0) {
      items.removeAt(index);
    } else {
      final stok = items[index].product.stok;
      items[index].jumlah = jumlah > stok ? stok : jumlah;
    }

    _perbarui();
  }

  void hapus(int idProduk) {
    items.removeWhere((item) => item.product.id == idProduk);
    _perbarui();
  }

  void kosongkan() {
    items.clear();
    _perbarui();
  }

  void _perbarui() {
    jumlahItem.value = totalJumlah;
  }
}
