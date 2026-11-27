import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'order_detail_screen.dart';

/// Admin melihat seluruh transaksi dari semua kasir dan user.
class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String? _status;
  List<Order> _orders = [];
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

      final orders = await ApiService.getOrders(token, status: _status);

      if (!mounted) return;
      setState(() {
        _orders = orders;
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
      appBar: AppBar(
        title: const Text('Semua Transaksi'),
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
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
              child: Row(
                children: [
                  _chip('Semua', null),
                  const SizedBox(width: 8),
                  _chip('Menunggu', 'pending'),
                  const SizedBox(width: 8),
                  _chip('Lunas', 'paid'),
                  const SizedBox(width: 8),
                  _chip('Batal', 'cancelled'),
                ],
              ),
            ),
            Expanded(child: _isi()),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, String? nilai) {
    final dipilih = _status == nilai;

    return GestureDetector(
      onTap: () {
        if (_status == nilai) return;
        setState(() => _status = nilai);
        _muat();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: dipilih ? AppColors.coffee : Colors.white,
          borderRadius: BorderRadius.circular(20),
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
    if (_memuat) return const LoadingView(pesan: 'Memuat transaksi...');
    if (_error != null) return ErrorView(pesan: _error!, onRetry: _muat);

    if (_orders.isEmpty) {
      return const EmptyView(
        icon: Icons.receipt_long_outlined,
        judul: 'Belum ada transaksi',
        pesan: 'Transaksi dari kasir dan user akan muncul di sini.',
      );
    }

    final total = _orders
        .where((order) => order.status == 'paid')
        .fold<double>(0, (jumlah, order) => jumlah + order.totalHarga);

    return RefreshIndicator(
      color: AppColors.coffee,
      onRefresh: _muat,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: _orders.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Text(
                    '${_orders.length} transaksi',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Lunas: ${rupiah(total)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.hijau,
                    ),
                  ),
                ],
              ),
            );
          }

          final order = _orders[index - 1];

          return InkWell(
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OrderDetailScreen(orderId: order.id),
                ),
              );
              if (mounted) _muat();
            },
            borderRadius: BorderRadius.circular(16),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          order.orderNumber,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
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
                  const SizedBox(height: 3),
                  Text(
                    tanggalWaktu(order.createdAt),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Oleh ${order.namaUser}'
                    '${order.rolePembuat.isEmpty ? '' : ' • ${order.rolePembuat}'}'
                    '${order.customerName == null || order.customerName!.isEmpty ? '' : ' • Pemesan: ${order.customerName}'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 9),
                    child: Divider(height: 1),
                  ),
                  Row(
                    children: [
                      Text(
                        '${order.items.length} item • ${labelPembayaran(order.paymentMethod)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textGrey,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        rupiah(order.totalHarga),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.coffee,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.lightCoffee,
                      ),
                    ],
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
