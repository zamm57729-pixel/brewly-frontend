import 'dart:async';

import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/cart.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final User user;

  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  Timer? _debounce;
  List<Category> _kategori = [];
  List<Product> _produk = [];
  Map<String, dynamic>? _stat;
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
    _debounce?.cancel();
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
      final produk = await ApiService.getProducts(search: _search.text);

      Map<String, dynamic>? stat;
      final token = await Session.token();

      if (token != null) {
        try {
          stat = await ApiService.getUserDashboard(token);
        } on ApiException {
          // Statistik bersifat pelengkap; daftar produk tetap ditampilkan.
        }
      }

      if (!mounted) return;

      setState(() {
        _kategori = kategori;
        _produk = produk;
        _stat = stat;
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

  /// Mencari produk lewat API (endpoint ?search=) dengan jeda 400 ms.
  void _cari(String nilai) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final produk = await ApiService.getProducts(search: nilai);
        if (!mounted) return;
        setState(() => _produk = produk);
      } on ApiException catch (error) {
        if (!mounted) return;
        tampilkanPesan(context, error.message, error: true);
      }
    });
  }

  List<Product> get _produkTampil {
    if (_kategoriDipilih == null) return _produk;
    return _produk
        .where((produk) => produk.idCategory == _kategoriDipilih)
        .toList();
  }

  void _tambahKeKeranjang(Product produk) {
    Cart.instance.tambah(produk);
    tampilkanPesan(context, '${produk.nama} masuk keranjang');
  }

  String get _salam {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Selamat pagi';
    if (jam < 15) return 'Selamat siang';
    if (jam < 19) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final produkTampil = _produkTampil;

    return AppBackground(
      child: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accent,
          onRefresh: _muat,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
            children: [
              _header(),
              const SizedBox(height: 16),
              _ringkasanPesanan(),
              const SizedBox(height: 18),
              _kolomPencarian(),
              const SizedBox(height: 18),
              _daftarKategori(),
              const SizedBox(height: 24),
              _judulMenu(produkTampil.length),
              const SizedBox(height: 14),
              if (_memuat)
                const SizedBox(height: 300, child: LoadingView())
              else if (_error != null)
                SizedBox(
                  height: 300,
                  child: ErrorView(pesan: _error!, onRetry: _muat),
                )
              else if (produkTampil.isEmpty)
                const SizedBox(
                  height: 300,
                  child: EmptyView(
                    icon: Icons.coffee_outlined,
                    judul: 'Belum ada yang cocok',
                    pesan: 'Coba kata kunci lain atau pilih kategori berbeda.',
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 22,
                    mainAxisExtent: 226,
                  ),
                  itemCount: produkTampil.length,
                  itemBuilder: (context, index) {
                    final produk = produkTampil[index];

                    return ProductCard(
                      product: produk,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(product: produk),
                          ),
                        );
                      },
                      onTambah: () => _tambahKeKeranjang(produk),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.darkCoffee,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkCoffee.withValues(alpha: 0.2),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -64,
            top: -70,
            child: _ring(210, AppColors.accent.withValues(alpha: 0.28), 26),
          ),
          Positioned(
            right: -20,
            bottom: -46,
            child: Icon(
              Icons.local_cafe_rounded,
              size: 140,
              color: AppColors.cream.withValues(alpha: 0.055),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'BREWLY  /  DAILY MENU',
                      style: AppText.label.copyWith(
                        color: AppColors.cream.withValues(alpha: 0.55),
                        fontSize: 8,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const Spacer(),
                    Transform.rotate(
                      angle: 0.1,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.7),
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 5,
                              color: AppColors.accent,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'OPEN',
                              style: TextStyle(
                                fontSize: 8,
                                letterSpacing: 1.3,
                                fontWeight: FontWeight.w800,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  '$_salam,',
                  style: AppText.display(
                    17,
                    style: FontStyle.italic,
                    color: AppColors.cream.withValues(alpha: 0.62),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.user.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(32, color: AppColors.cream),
                ),
                const SizedBox(height: 8),
                Text(
                  'Apa yang mau kamu seduh hari ini?',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.cream.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      width: 16,
                      height: 1.2,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'BUKA 08.00 — 22.00',
                      style: TextStyle(
                        fontSize: 8,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cream.withValues(alpha: 0.5),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'DINE IN  ·  TAKEAWAY',
                      style: TextStyle(
                        fontSize: 8,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cream.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ring(double size, Color warna, double tebal) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: warna, width: tebal),
        ),
      ),
    );
  }

  num _angka(dynamic nilai) {
    if (nilai is num) return nilai;
    return num.tryParse('${nilai ?? 0}') ?? 0;
  }

  Widget _ringkasanPesanan() {
    final stat = _stat == null
        ? null
        : Map<String, dynamic>.from(_stat!['statistik'] ?? {});

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 15),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'RINGKASAN PESANAN',
                style: AppText.label.copyWith(fontSize: 8.5),
              ),
              const Spacer(),
              const Icon(
                Icons.confirmation_number_outlined,
                size: 14,
                color: AppColors.lightCoffee,
              ),
              const SizedBox(width: 4),
              Text(
                'AKUN ANDA',
                style: AppText.label.copyWith(
                  fontSize: 8,
                  color: AppColors.lightCoffee,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          const DashedDivider(),
          const SizedBox(height: 12),
          Row(
            children: [
              _angkaPesanan(
                nilai: '${_angka(stat?['total_pesanan'])}',
                label: 'Pesanan',
              ),
              const _Pemisah(),
              _angkaPesanan(
                nilai: '${_angka(stat?['pesanan_pending'])}',
                label: 'Menunggu',
              ),
              const _Pemisah(),
              _angkaPesanan(
                nilai: rupiah(_angka(stat?['total_belanja'])),
                label: 'Belanja',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _angkaPesanan({required String nilai, required String label}) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(nilai, style: AppText.display(23)),
          ),
          const SizedBox(height: 3),
          Text(
            label.toUpperCase(),
            style: AppText.label.copyWith(
              fontSize: 8,
              letterSpacing: 1.3,
              color: AppColors.textGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _kolomPencarian() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.darkCoffee.withValues(alpha: 0.85),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkCoffee.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(4, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _search,
        onChanged: _cari,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: 'Cari kopi, teh, atau camilan...',
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.accent,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 44),
          suffixIcon: _search.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    _search.clear();
                    setState(() {});
                    _cari('');
                  },
                ),
        ),
      ),
    );
  }

  Widget _daftarKategori() {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _tabKategori(
            label: 'Semua',
            jumlah: _produk.length,
            dipilih: _kategoriDipilih == null,
            onTap: () => setState(() => _kategoriDipilih = null),
          ),
          ..._kategori.map(
            (kategori) => _tabKategori(
              label: kategori.nama,
              jumlah: _produk
                  .where((produk) => produk.idCategory == kategori.id)
                  .length,
              dipilih: _kategoriDipilih == kategori.id,
              onTap: () => setState(() => _kategoriDipilih = kategori.id),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabKategori({
    required String label,
    required int jumlah,
    required bool dipilih,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(right: 22),
        padding: const EdgeInsets.only(bottom: 9, top: 3),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: dipilih ? AppColors.accent : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: dipilih ? FontWeight.w800 : FontWeight.w500,
                color:
                    dipilih ? AppColors.darkCoffee : AppColors.textGrey,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '$jumlah',
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                color: dipilih ? AppColors.accent : AppColors.lightCoffee,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _judulMenu(int jumlah) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MENU PILIHAN',
                style: AppText.label.copyWith(
                  color: AppColors.accent,
                  fontSize: 8.5,
                ),
              ),
              const SizedBox(height: 3),
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Pilihan '),
                    TextSpan(
                      text: 'hari ini',
                      style: AppText.display(
                        27,
                        style: FontStyle.italic,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
                style: AppText.display(27),
              ),
            ],
          ),
        ),
        Text(
          '$jumlah ITEM',
          style: AppText.label.copyWith(
            fontSize: 8.5,
            color: AppColors.textGrey,
          ),
        ),
      ],
    );
  }
}

class _Pemisah extends StatelessWidget {
  const _Pemisah();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      color: AppColors.latte,
    );
  }
}
