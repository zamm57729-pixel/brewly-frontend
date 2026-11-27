import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/cart.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'login_screen.dart';
import 'main_nav.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _nama = TextEditingController();
  final _catatan = TextEditingController();

  User? _user;
  String _metode = 'cash';
  bool _memuat = false;

  @override
  void initState() {
    super.initState();
    _muatUser();
  }

  @override
  void dispose() {
    _nama.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _muatUser() async {
    final user = await Session.user();
    if (!mounted) return;

    setState(() {
      _user = user;
      _nama.text = user?.nama ?? '';
    });
  }

  Future<void> _buatPesanan() async {
    final cart = Cart.instance;

    if (cart.items.isEmpty) {
      tampilkanPesan(context, 'Keranjang masih kosong', error: true);
      return;
    }

    setState(() => _memuat = true);

    try {
      final token = await Session.token();

      if (token == null) {
        if (!mounted) return;
        _keluarKarenaSesi();
        return;
      }

      final order = await ApiService.createOrder(
        token: token,
        paymentMethod: _metode,
        customerName: _nama.text.trim().isEmpty ? null : _nama.text.trim(),
        catatan: _catatan.text.trim().isEmpty ? null : _catatan.text.trim(),
        // Hanya id produk & jumlah. Harga dihitung backend dari database.
        items: cart.items
            .map((item) => {
                  'id_product': item.product.id,
                  'jumlah': item.jumlah,
                })
            .toList(),
      );

      // Transaksi sudah tersimpan di database, kosongkan keranjang
      cart.kosongkan();

      if (!mounted) return;
      await _dialogSukses(order);
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        _keluarKarenaSesi();
        return;
      }

      tampilkanPesan(context, error.message, error: true);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  void _keluarKarenaSesi() {
    Session.hapus();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _dialogSukses(Order order) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.hijau),
              SizedBox(width: 8),
              Text('Pesanan Berhasil'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Transaksi tersimpan di database.',
                style: TextStyle(fontSize: 13, color: AppColors.textGrey),
              ),
              const SizedBox(height: 14),
              _baris('Nomor pesanan', order.orderNumber),
              _baris('Total', rupiah(order.totalHarga)),
              _baris('Pembayaran', labelPembayaran(order.paymentMethod)),
              _baris('Status', labelStatus(order.status)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Lihat Riwayat'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    final user = _user;
    if (user == null) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    // Buka aplikasi lagi di tab Riwayat
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => MainNav(user: user, initialIndex: 1),
      ),
      (route) => false,
    );
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.darkCoffee,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Cart.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: AppBackground(
        child: AnimatedBuilder(
          animation: cart.jumlahItem,
          builder: (context, _) {
          if (cart.items.isEmpty) {
            return const EmptyView(
              icon: Icons.shopping_bag_outlined,
              judul: 'Tidak ada pesanan',
              pesan: 'Keranjang kosong, silakan pilih produk dulu.',
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              const _JudulBagian('Ringkasan Pesanan'),
              AppCard(
                child: Column(
                  children: [
                    ...cart.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.product.nama} x${item.jumlah}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.darkCoffee,
                                ),
                              ),
                            ),
                            Text(
                              rupiah(item.subtotal),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkCoffee,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const DashedDivider(),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          'TOTAL',
                          style: AppText.label.copyWith(fontSize: 8.5),
                        ),
                        const Spacer(),
                        Text(
                          rupiah(cart.total),
                          style: AppText.display(23),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const _JudulBagian('Nama Pemesan'),
              TextField(
                controller: _nama,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Nama untuk pesanan',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 18),
              const _JudulBagian('Metode Pembayaran'),
              _pilihanMetode(
                nilai: 'cash',
                label: 'Cash',
                keterangan: 'Bayar tunai di kasir',
                icon: Icons.payments_outlined,
              ),
              const SizedBox(height: 10),
              _pilihanMetode(
                nilai: 'qris',
                label: 'QRIS',
                keterangan: 'Scan kode QR saat membayar',
                icon: Icons.qr_code_rounded,
              ),
              const SizedBox(height: 10),
              _pilihanMetode(
                nilai: 'transfer',
                label: 'Transfer',
                keterangan: 'Transfer ke rekening Brewly',
                icon: Icons.account_balance_outlined,
              ),
              const SizedBox(height: 18),
              const _JudulBagian('Catatan (opsional)'),
              TextField(
                controller: _catatan,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Contoh: tanpa gula, es sedikit',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      size: 15, color: AppColors.lightCoffee),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Total dan stok dihitung ulang oleh server saat pesanan dibuat.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textGrey.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
        ),
      ),
      bottomNavigationBar: AnimatedBuilder(
        animation: cart.jumlahItem,
        builder: (context, _) {
          if (cart.items.isEmpty) return const SizedBox.shrink();

          return Container(
            decoration: const BoxDecoration(color: AppColors.paper),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const DashedDivider(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                    child: ElevatedButton(
                      onPressed: _memuat ? null : _buatPesanan,
                      child: _memuat
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.paper,
                              ),
                            )
                          : Text('Buat Pesanan • ${rupiah(cart.total)}'),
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

  Widget _pilihanMetode({
    required String nilai,
    required String label,
    required String keterangan,
    required IconData icon,
  }) {
    final dipilih = _metode == nilai;

    return GestureDetector(
      onTap: () => setState(() => _metode = nilai),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: dipilih
              ? AppColors.accentSoft.withValues(alpha: 0.32)
              : AppColors.paper,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: dipilih ? AppColors.accent : AppColors.latte,
            width: dipilih ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.accent, size: 21),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkCoffee,
                    ),
                  ),
                  Text(
                    keterangan,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              dipilih
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: dipilih ? AppColors.accent : AppColors.lightCoffee,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }
}

class _JudulBagian extends StatelessWidget {
  final String teks;

  const _JudulBagian(this.teks);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 15,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(teks, style: AppText.display(18)),
        ],
      ),
    );
  }
}
