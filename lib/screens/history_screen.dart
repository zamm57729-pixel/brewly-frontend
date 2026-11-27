import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'order_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  final User user;

  const HistoryScreen({super.key, required this.user});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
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

      if (token == null) {
        if (!mounted) return;
        setState(() {
          _error = 'Sesi berakhir. Silakan login ulang.';
          _memuat = false;
        });
        return;
      }

      final orders = await ApiService.getOrders(token);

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
    return AppBackground(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.darkCoffee, AppColors.coffee],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.coffee.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Riwayat Transaksi',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.user.isAdmin
                                ? 'Semua transaksi dari seluruh kasir dan user'
                                : widget.user.isKasir
                                    ? 'Transaksi yang Anda layani'
                                    : 'Pesanan milik ${widget.user.nama}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.75),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.coffee,
              onRefresh: _muat,
              child: _isi(),
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _isi() {
    if (_memuat) return const LoadingView(pesan: 'Memuat transaksi...');

    if (_error != null) {
      return ListView(
        children: [
          SizedBox(
            height: 400,
            child: ErrorView(pesan: _error!, onRetry: _muat),
          ),
        ],
      );
    }

    if (_orders.isEmpty) {
      return ListView(
        children: const [
          SizedBox(
            height: 400,
            child: EmptyView(
              icon: Icons.receipt_long_outlined,
              judul: 'Belum ada transaksi',
              pesan: 'Transaksi yang kamu buat akan muncul di sini.',
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: _orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = _orders[index];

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
                const SizedBox(height: 4),
                Text(
                  tanggalWaktu(order.createdAt),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textGrey,
                  ),
                ),
                if (widget.user.isAdmin) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Dibuat oleh: ${order.namaUser}'
                    '${order.rolePembuat.isEmpty ? '' : ' (${order.rolePembuat})'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textGrey,
                    ),
                  ),
                ] else if (order.customerName != null &&
                    order.customerName!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Pemesan: ${order.customerName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.local_cafe_outlined,
                      size: 14,
                      color: AppColors.lightCoffee,
                    ),
                    const SizedBox(width: 4),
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
    );
  }
}
