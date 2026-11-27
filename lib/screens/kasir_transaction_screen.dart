import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'receipt_screen.dart';

/// Halaman kasir untuk membuat transaksi langsung di coffee shop.
class KasirTransactionScreen extends StatefulWidget {
  const KasirTransactionScreen({super.key});

  @override
  State<KasirTransactionScreen> createState() => _KasirTransactionScreenState();
}

class _KasirTransactionScreenState extends State<KasirTransactionScreen> {
  final _search = TextEditingController();
  final Map<int, int> _jumlah = {};

  List<Product> _produk = [];
  List<Category> _kategori = [];
  int? _kategoriDipilih;
  bool _memuat = true;
  bool _memproses = false;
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

  /// Menyegarkan stok tanpa menampilkan loading penuh.
  Future<void> _segarkanStok() async {
    try {
      final produk = await ApiService.getProducts();
      if (!mounted) return;
      setState(() => _produk = produk);
    } on ApiException {
      // Diamkan; transaksi sudah tersimpan di server.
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

  int get _totalItem => _jumlah.values.fold(0, (total, jumlah) => total + jumlah);

  double get _total {
    var total = 0.0;
    _jumlah.forEach((id, jumlah) {
      final produk = _produk.where((item) => item.id == id);
      if (produk.isNotEmpty) total += produk.first.harga * jumlah;
    });
    return total;
  }

  void _ubahJumlah(Product produk, int selisih) {
    final sekarang = _jumlah[produk.id] ?? 0;
    var baru = sekarang + selisih;

    if (baru > produk.stok) baru = produk.stok;
    if (baru <= 0) {
      setState(() => _jumlah.remove(produk.id));
      return;
    }

    setState(() => _jumlah[produk.id] = baru);
  }

  Future<void> _bukaPembayaran() async {
    if (_jumlah.isEmpty) return;

    final nama = TextEditingController();
    final catatan = TextEditingController();
    var metode = 'cash';

    final hasil = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setStateSheet) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                18,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pembayaran',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkCoffee,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$_totalItem item • ${rupiah(_total)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textGrey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nama,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama pelanggan (opsional)',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: catatan,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Catatan (opsional)',
                        hintText: 'Contoh: tanpa gula',
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Metode Pembayaran',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkCoffee,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _pilihanMetode(
                          nilai: 'cash',
                          label: 'Cash',
                          icon: Icons.payments_outlined,
                          dipilih: metode,
                          onTap: () => setStateSheet(() => metode = 'cash'),
                        ),
                        const SizedBox(width: 8),
                        _pilihanMetode(
                          nilai: 'qris',
                          label: 'QRIS',
                          icon: Icons.qr_code_rounded,
                          dipilih: metode,
                          onTap: () => setStateSheet(() => metode = 'qris'),
                        ),
                        const SizedBox(width: 8),
                        _pilihanMetode(
                          nilai: 'transfer',
                          label: 'Transfer',
                          icon: Icons.account_balance_outlined,
                          dipilih: metode,
                          onTap: () => setStateSheet(() => metode = 'transfer'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(sheetContext).pop({
                          'nama': nama.text.trim(),
                          'catatan': catatan.text.trim(),
                          'metode': metode,
                        });
                      },
                      child: Text('Simpan Transaksi • ${rupiah(_total)}'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    nama.dispose();
    catatan.dispose();

    if (hasil == null || !mounted) return;

    await _simpanTransaksi(
      namaPelanggan: hasil['nama']!.isEmpty ? null : hasil['nama'],
      catatan: hasil['catatan']!.isEmpty ? null : hasil['catatan'],
      metode: hasil['metode']!,
    );
  }

  Future<void> _simpanTransaksi({
    required String? namaPelanggan,
    required String? catatan,
    required String metode,
  }) async {
    setState(() => _memproses = true);

    try {
      final token = await Session.token();
      if (token == null) throw ApiException('Sesi berakhir. Silakan login ulang.', 401);

      final order = await ApiService.createOrder(
        token: token,
        paymentMethod: metode,
        customerName: namaPelanggan,
        catatan: catatan,
        items: _jumlah.entries
            .map((entry) => {
                  'id_product': entry.key,
                  'jumlah': entry.value,
                })
            .toList(),
      );

      if (!mounted) return;
      setState(() => _jumlah.clear());
      await _segarkanStok();

      if (!mounted) return;
      final bayar = await _dialogTransaksi(order);

      if (bayar == true) {
        await _prosesPembayaran(order.id);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      tampilkanPesan(context, error.message, error: true);
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
  }

  Future<bool?> _dialogTransaksi(Order order) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.hijau),
              SizedBox(width: 8),
              Text('Transaksi Tersimpan'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _baris('Nomor', order.orderNumber),
              _baris('Total', rupiah(order.totalHarga)),
              _baris('Metode', labelPembayaran(order.paymentMethod)),
              _baris('Status', labelStatus(order.status)),
              const SizedBox(height: 6),
              const Text(
                'Proses pembayaran sekarang agar status menjadi lunas.',
                style: TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Nanti'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Bayar Sekarang',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _prosesPembayaran(int orderId) async {
    setState(() => _memproses = true);

    try {
      final token = await Session.token();
      if (token == null) throw ApiException('Sesi berakhir.', 401);

      await ApiService.updateOrderStatus(
        token: token,
        id: orderId,
        status: 'paid',
      );

      final detail = await ApiService.getOrder(token, orderId);

      if (!mounted) return;
      setState(() => _memproses = false);

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ReceiptScreen(orderId: detail.id),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      tampilkanPesan(context, error.message, error: true);
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi Baru'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _memuat || _memproses ? null : _muat,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: AppBackground(
        child: _isi(),
      ),
      bottomNavigationBar: _jumlah.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.latte)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_totalItem item',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textGrey,
                            ),
                          ),
                          Text(
                            rupiah(_total),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.coffee,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 160,
                      child: ElevatedButton(
                        onPressed: _memproses ? null : _bukaPembayaran,
                        child: _memproses
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Bayar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _isi() {
    if (_memuat) return const LoadingView(pesan: 'Memuat produk...');
    if (_error != null) return ErrorView(pesan: _error!, onRetry: _muat);

    final produk = _tampil;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Cari produk untuk transaksi...',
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
          height: 32,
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
        const SizedBox(height: 6),
        Expanded(
          child: produk.isEmpty
              ? const EmptyView(
                  icon: Icons.local_cafe_outlined,
                  judul: 'Produk tidak ditemukan',
                  pesan: 'Coba kata kunci atau kategori lain.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                  itemCount: produk.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) => _kartuProduk(produk[index]),
                ),
        ),
      ],
    );
  }

  Widget _kartuProduk(Product produk) {
    final jumlah = _jumlah[produk.id] ?? 0;
    final habis = !produk.tersedia || produk.stok <= 0;

    return AppCard(
      padding: const EdgeInsets.all(11),
      child: Row(
        children: [
          ProductImage(
            gambar: produk.gambar,
            width: 52,
            height: 52,
            radius: 10,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produk.nama,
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
                  '${rupiah(produk.harga)} • stok ${produk.stok}',
                  style: TextStyle(
                    fontSize: 11,
                    color: habis ? AppColors.merah : AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (habis)
            const Text(
              'Habis',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.merah,
              ),
            )
          else if (jumlah == 0)
            InkWell(
              onTap: () => _ubahJumlah(produk, 1),
              borderRadius: BorderRadius.circular(9),
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.coffee,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(Icons.add_rounded,
                    size: 17, color: Colors.white),
              ),
            )
          else
            Row(
              children: [
                _tombolJumlah(
                  icon: Icons.remove_rounded,
                  onTap: () => _ubahJumlah(produk, -1),
                ),
                SizedBox(
                  width: 26,
                  child: Text(
                    '$jumlah',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkCoffee,
                    ),
                  ),
                ),
                _tombolJumlah(
                  icon: Icons.add_rounded,
                  onTap: jumlah < produk.stok
                      ? () => _ubahJumlah(produk, 1)
                      : null,
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _tombolJumlah({required IconData icon, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: AppColors.latte),
        ),
        child: Icon(
          icon,
          size: 14,
          color: onTap == null ? AppColors.lightCoffee : AppColors.coffee,
        ),
      ),
    );
  }

  Widget _chip(String label, int? id) {
    final dipilih = _kategoriDipilih == id;

    return GestureDetector(
      onTap: () => setState(() => _kategoriDipilih = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13),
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
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: dipilih ? Colors.white : AppColors.darkCoffee,
          ),
        ),
      ),
    );
  }

  Widget _pilihanMetode({
    required String nilai,
    required String label,
    required IconData icon,
    required String dipilih,
    required VoidCallback onTap,
  }) {
    final aktif = dipilih == nilai;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: aktif ? AppColors.latte : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: aktif ? AppColors.coffee : AppColors.latte,
              width: aktif ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: AppColors.coffee),
              const SizedBox(height: 3),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkCoffee,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.darkCoffee,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
