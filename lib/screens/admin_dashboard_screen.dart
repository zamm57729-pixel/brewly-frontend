import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'admin_orders_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_users_screen.dart';
import 'order_detail_screen.dart';

/// Dashboard utama admin: statistik penjualan, stok, kasir, dan transaksi.
class AdminDashboardScreen extends StatefulWidget {
  final User user;

  const AdminDashboardScreen({super.key, required this.user});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic>? _data;
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  num _angka(dynamic nilai) {
    if (nilai is num) return nilai;
    return num.tryParse('${nilai ?? 0}') ?? 0;
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      final token = await Session.token();
      if (token == null) throw ApiException('Sesi berakhir. Silakan login ulang.', 401);

      final data = await ApiService.getAdminDashboard(token);

      if (!mounted) return;
      setState(() {
        _data = data;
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

  void _buka(Widget halaman) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => halaman))
        .then((_) {
      if (mounted) _muat();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _memuat ? null : _muat,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: AppBackground(child: _isi()),
    );
  }

  Widget _isi() {
    if (_memuat) return const LoadingView(pesan: 'Memuat statistik...');
    if (_error != null) return ErrorView(pesan: _error!, onRetry: _muat);

    final data = _data ?? {};
    final stat = Map<String, dynamic>.from(data['statistik'] ?? {});
    final stokMenipis = (data['stok_menipis'] as List<dynamic>? ?? []);
    final terbaru = (data['transaksi_terbaru'] as List<dynamic>? ?? []);

    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
        children: [
          _header(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.payments_rounded,
                  label: 'Total pendapatan',
                  nilai: rupiah(_angka(stat['total_pendapatan'])),
                  warna: AppColors.hijau,
                  keterangan: 'Hari ini ${rupiah(_angka(stat['pendapatan_hari_ini']))}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.receipt_long_rounded,
                  label: 'Total transaksi',
                  nilai: '${_angka(stat['total_transaksi'])}',
                  keterangan: '${_angka(stat['transaksi_hari_ini'])} hari ini',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.local_cafe_rounded,
                  label: 'Produk',
                  nilai: '${_angka(stat['total_produk'])}',
                  warna: AppColors.accent,
                  keterangan: '${_angka(stat['total_kategori'])} kategori',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.inventory_2_outlined,
                  label: 'Total stok',
                  nilai: '${_angka(stat['total_stok'])}',
                  warna: AppColors.kuning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.badge_outlined,
                  label: 'Akun kasir',
                  nilai: '${_angka(stat['total_kasir'])}',
                  keterangan: '${_angka(stat['total_pelanggan'])} pelanggan',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.hourglass_top_rounded,
                  label: 'Kasir menunggu',
                  nilai: '${_angka(stat['kasir_menunggu'])}',
                  warna: AppColors.kuning,
                  keterangan: '${_angka(stat['transaksi_pending'])} transaksi pending',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const SectionTitle('Menu Cepat'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _menuCepat(
                  icon: Icons.bar_chart_rounded,
                  judul: 'Laporan',
                  warna: AppColors.hijau,
                  onTap: () => _buka(const AdminReportsScreen()),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _menuCepat(
                  icon: Icons.manage_accounts_outlined,
                  judul: 'Kelola Kasir',
                  warna: AppColors.accent,
                  onTap: () => _buka(const AdminUsersScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionTitle('Stok Menipis'),
          const SizedBox(height: 8),
          AppCard(
            child: stokMenipis.isEmpty
                ? const Text(
                    'Semua stok produk masih aman.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
                  )
                : Column(
                    children: stokMenipis.map((item) {
                      final produk = Map<String, dynamic>.from(item);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                size: 16, color: AppColors.kuning),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                '${produk['nama_produk']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.darkCoffee,
                                ),
                              ),
                            ),
                            Text(
                              'Sisa ${produk['stok']}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.kuning,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 20),
          SectionTitle(
            'Transaksi Terbaru',
            aksi: 'Lihat semua',
            onAksi: () => _buka(const AdminOrdersScreen()),
          ),
          const SizedBox(height: 8),
          if (terbaru.isEmpty)
            const AppCard(
              child: Text(
                'Belum ada transaksi.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
              ),
            )
          else
            ...terbaru.map((item) {
              final order = Order.fromJson(Map<String, dynamic>.from(item));
              return Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: InkWell(
                  onTap: () => _buka(OrderDetailScreen(orderId: order.id)),
                  borderRadius: BorderRadius.circular(14),
                  child: AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.orderNumber,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkCoffee,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${order.namaUser} • ${tanggalWaktu(order.createdAt)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.textGrey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              rupiah(order.totalHarga),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.coffee,
                              ),
                            ),
                            const SizedBox(height: 3),
                            StatusChip(
                              status: order.status,
                              label: labelStatus(order.status),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _header() {
    return BrewlyDeskHeader(
      eyebrow: 'ADMIN DESK  /  HARI INI',
      greeting: 'Selamat bekerja,',
      nama: widget.user.nama,
      subtitle: 'Ringkasan operasional Brewly dalam satu layar.',
      badge: 'ADMIN',
    );
  }

  Widget _menuCepat({
    required IconData icon,
    required String judul,
    required Color warna,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 20, color: warna),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                judul,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkCoffee,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: AppColors.lightCoffee),
          ],
        ),
      ),
    );
  }
}
