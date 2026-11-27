import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'receipt_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  Order? _order;
  User? _user;
  bool _memuat = true;
  bool _memproses = false;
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
      final token = await Session.token();

      if (token == null) {
        if (!mounted) return;
        setState(() {
          _error = 'Sesi berakhir. Silakan login ulang.';
          _memuat = false;
        });
        return;
      }

      final user = await Session.user();
      final order = await ApiService.getOrder(token, widget.orderId);

      if (!mounted) return;
      setState(() {
        _user = user;
        _order = order;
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

  bool get _bisaMemproses {
    final user = _user;
    final order = _order;
    if (user == null || order == null) return false;
    return (user.isAdmin || user.isKasir) && order.menunggu;
  }

  Future<void> _ubahStatus(String status) async {
    final order = _order;
    if (order == null) return;

    final lunas = status == 'paid';

    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(lunas ? 'Proses pembayaran?' : 'Batalkan transaksi?'),
          content: Text(
            lunas
                ? 'Transaksi ${order.orderNumber} akan ditandai lunas dengan metode ${labelPembayaran(order.paymentMethod)}.'
                : 'Transaksi ${order.orderNumber} dibatalkan dan stok produk dikembalikan.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textGrey,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Tidak'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                lunas ? 'Bayar' : 'Batalkan',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: lunas ? AppColors.hijau : AppColors.merah,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (setuju != true || !mounted) return;

    setState(() => _memproses = true);

    try {
      final token = await Session.token();
      if (token == null) throw ApiException('Sesi berakhir.', 401);

      await ApiService.updateOrderStatus(
        token: token,
        id: order.id,
        status: status,
      );

      if (!mounted) return;
      tampilkanPesan(
        context,
        lunas ? 'Pembayaran berhasil diproses' : 'Transaksi dibatalkan',
      );
      await _muat();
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
        title: const Text('Detail Transaksi'),
        actions: [
          if (_order != null)
            IconButton(
              tooltip: 'Lihat struk',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ReceiptScreen(orderId: _order!.id),
                  ),
                );
              },
              icon: const Icon(Icons.print_outlined),
            ),
        ],
      ),
      body: AppBackground(child: _isi()),
    );
  }

  Widget _isi() {
    if (_memuat) return const LoadingView(pesan: 'Memuat detail transaksi...');

    if (_error != null) return ErrorView(pesan: _error!, onRetry: _muat);

    final order = _order!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      order.orderNumber,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkCoffee,
                      ),
                    ),
                  ),
                  StatusChip(
                    status: order.status,
                    label: labelStatus(order.status),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                tanggalWaktu(order.createdAt),
                style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),
              _baris(
                'Dibuat oleh',
                order.namaUser.isEmpty
                    ? '-'
                    : '${order.namaUser}'
                        '${order.rolePembuat.isEmpty ? '' : ' (${order.rolePembuat})'}',
              ),
              _baris(
                'Pemesan',
                (order.customerName == null || order.customerName!.isEmpty)
                    ? '-'
                    : order.customerName!,
              ),
              _baris('Pembayaran', labelPembayaran(order.paymentMethod)),
              _baris(
                'Catatan',
                (order.catatan == null || order.catatan!.isEmpty)
                    ? '-'
                    : order.catatan!,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Item Pesanan',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.darkCoffee,
          ),
        ),
        const SizedBox(height: 10),
        AppCard(
          child: Column(
            children: [
              ...order.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      ProductImage(
                        gambar: item.gambar,
                        width: 46,
                        height: 46,
                        radius: 10,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.namaProduk,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkCoffee,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item.jumlah} x ${rupiah(item.hargaSatuan)}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        rupiah(item.subtotal),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkCoffee,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    rupiah(order.totalHarga),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.coffee,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_bisaMemproses) ...[
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tindakan Transaksi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkCoffee,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Proses pembayaran atau batalkan transaksi yang masih menunggu.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textGrey),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _memproses
                            ? null
                            : () => _ubahStatus('cancelled'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.merah,
                          side: const BorderSide(color: AppColors.merah),
                          minimumSize: const Size.fromHeight(46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Batalkan'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                            _memproses ? null : () => _ubahStatus('paid'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.hijau,
                          minimumSize: const Size.fromHeight(46),
                        ),
                        child: _memproses
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Bayar Sekarang'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (order.menunggu && !_bisaMemproses) ...[
          const SizedBox(height: 16),
          AppCard(
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    size: 18, color: AppColors.kuning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    (_user?.isUser ?? false)
                        ? 'Pesanan sedang menunggu diproses admin. Status akan berubah setelah pembayaran dikonfirmasi.'
                        : 'Transaksi masih menunggu pembayaran.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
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
                fontWeight: FontWeight.w600,
                color: AppColors.darkCoffee,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
