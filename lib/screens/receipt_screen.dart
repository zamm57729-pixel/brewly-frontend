import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// Struk pembayaran yang bisa ditampilkan ke pelanggan.
class ReceiptScreen extends StatefulWidget {
  final int orderId;

  const ReceiptScreen({super.key, required this.orderId});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  Order? _order;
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
      final token = await Session.token();
      if (token == null) throw ApiException('Sesi berakhir. Silakan login ulang.', 401);

      final order = await ApiService.getOrder(token, widget.orderId);

      if (!mounted) return;
      setState(() {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Struk Pembayaran')),
      body: AppBackground(
        child: _memuat
            ? const LoadingView(pesan: 'Menyiapkan struk...')
            : _error != null
                ? ErrorView(pesan: _error!, onRetry: _muat)
                : _struk(),
      ),
    );
  }

  Widget _struk() {
    final order = _order!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        AppCard(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.latte,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_cafe_rounded,
                  size: 26,
                  color: AppColors.coffee,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'BREWLY',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                  color: AppColors.darkCoffee,
                ),
              ),
              const Text(
                'Coffee Shop',
                style: TextStyle(fontSize: 11, color: AppColors.textGrey),
              ),
              const SizedBox(height: 14),
              const Text(
                '--------------------------------',
                style: TextStyle(fontSize: 10, color: AppColors.lightCoffee),
              ),
              const SizedBox(height: 10),
              _baris('No. Pesanan', order.orderNumber),
              _baris('Tanggal', tanggalWaktu(order.createdAt)),
              _baris('Kasir', order.namaUser.isEmpty ? '-' : order.namaUser),
              _baris(
                'Pelanggan',
                (order.customerName == null || order.customerName!.isEmpty)
                    ? '-'
                    : order.customerName!,
              ),
              _baris('Pembayaran', labelPembayaran(order.paymentMethod)),
              _baris('Status', labelStatus(order.status), tebal: true),
              const SizedBox(height: 10),
              const Text(
                '--------------------------------',
                style: TextStyle(fontSize: 10, color: AppColors.lightCoffee),
              ),
              const SizedBox(height: 10),
              ...order.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.namaProduk,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkCoffee,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            '${item.jumlah} x ${rupiah(item.hargaSatuan)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textGrey,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            rupiah(item.subtotal),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.darkCoffee,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Text(
                '--------------------------------',
                style: TextStyle(fontSize: 10, color: AppColors.lightCoffee),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    'TOTAL',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkCoffee,
                    ),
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
              if (order.catatan != null && order.catatan!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Catatan: ${order.catatan}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textGrey,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                'Terima kasih sudah ngopi di Brewly!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: AppColors.textGrey),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Selesai'),
        ),
      ],
    );
  }

  Widget _baris(String label, String nilai, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: tebal ? FontWeight.w800 : FontWeight.w600,
                color: AppColors.darkCoffee,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
