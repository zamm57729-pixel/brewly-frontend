import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// Laporan penjualan admin (hanya transaksi berstatus paid).
class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  late DateTime _mulai;
  late DateTime _akhir;

  Map<String, dynamic>? _laporan;
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final sekarang = DateTime.now();
    _mulai = DateTime(sekarang.year, sekarang.month, 1);
    _akhir = sekarang;
    _muat();
  }

  String _tanggalApi(DateTime tanggal) {
    final bulan = tanggal.month.toString().padLeft(2, '0');
    final hari = tanggal.day.toString().padLeft(2, '0');
    return '${tanggal.year}-$bulan-$hari';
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

      final laporan = await ApiService.getSalesReport(
        token,
        startDate: _tanggalApi(_mulai),
        endDate: _tanggalApi(_akhir),
      );

      if (!mounted) return;
      setState(() {
        _laporan = laporan;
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

  Future<void> _pilihTanggal({required bool mulai}) async {
    final awal = mulai ? DateTime(2020) : _mulai;
    final akhir = DateTime.now();

    final hasil = await showDatePicker(
      context: context,
      initialDate: mulai ? _mulai : _akhir,
      firstDate: awal,
      lastDate: akhir,
      helpText: mulai ? 'Pilih tanggal mulai' : 'Pilih tanggal akhir',
    );

    if (hasil == null) return;

    setState(() {
      if (mulai) {
        _mulai = hasil;
        if (_mulai.isAfter(_akhir)) _akhir = hasil;
      } else {
        _akhir = hasil;
        if (_akhir.isBefore(_mulai)) _mulai = hasil;
      }
    });

    _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Penjualan'),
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: _tombolTanggal('Dari', _mulai, () => _pilihTanggal(mulai: true)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _tombolTanggal('Sampai', _akhir, () => _pilihTanggal(mulai: false)),
              ),
            ],
          ),
        ),
        Expanded(child: _konten()),
      ],
    );
  }

  Widget _konten() {
    if (_memuat) return const LoadingView(pesan: 'Menghitung laporan...');
    if (_error != null) return ErrorView(pesan: _error!, onRetry: _muat);

    final laporan = _laporan;
    if (laporan == null) return const SizedBox.shrink();

    final ringkasan = Map<String, dynamic>.from(laporan['ringkasan'] ?? {});
    final perHari = (laporan['per_hari'] as List<dynamic>? ?? []);
    final perMetode = (laporan['per_metode_pembayaran'] as List<dynamic>? ?? []);
    final terlaris = (laporan['produk_terlaris'] as List<dynamic>? ?? []);

    return RefreshIndicator(
      color: AppColors.coffee,
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.payments_outlined,
                  label: 'Pendapatan',
                  nilai: rupiah(_angka(ringkasan['total_pendapatan'])),
                  warna: AppColors.hijau,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.receipt_long_outlined,
                  label: 'Transaksi',
                  nilai: '${_angka(ringkasan['total_transaksi'])}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.local_cafe_outlined,
                  label: 'Item terjual',
                  nilai: '${_angka(ringkasan['total_item'])}',
                  warna: AppColors.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.trending_up_rounded,
                  label: 'Rata-rata / transaksi',
                  nilai: rupiah(_angka(ringkasan['rata_rata_transaksi'])),
                  warna: AppColors.kuning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionTitle('Penjualan per Hari'),
          const SizedBox(height: 8),
          if (perHari.isEmpty)
            const AppCard(
              child: Text(
                'Belum ada transaksi lunas pada periode ini.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
              ),
            )
          else
            AppCard(
              child: Column(
                children: [
                  ...perHari.map((item) {
                    final data = Map<String, dynamic>.from(item);
                    final jumlah = _angka(data['jumlah_transaksi']);
                    final pendapatan = _angka(data['pendapatan']);
                    final maxPendapatan = perHari.fold<num>(1, (maks, row) {
                      final nilai = _angka(Map<String, dynamic>.from(row)['pendapatan']);
                      return nilai > maks ? nilai : maks;
                    });
                    final rasio = (pendapatan / maxPendapatan).clamp(0.0, 1.0);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${data['tanggal']}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.darkCoffee,
                                  ),
                                ),
                              ),
                              Text(
                                '$jumlah transaksi • ${rupiah(pendapatan)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textGrey,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: rasio.toDouble(),
                              minHeight: 7,
                              backgroundColor: AppColors.latte,
                              color: AppColors.coffee,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          const SizedBox(height: 20),
          const SectionTitle('Metode Pembayaran'),
          const SizedBox(height: 8),
          AppCard(
            child: perMetode.isEmpty
                ? const Text(
                    'Belum ada data pembayaran.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
                  )
                : Column(
                    children: perMetode.map((item) {
                      final data = Map<String, dynamic>.from(item);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                labelPembayaran('${data['payment_method']}'),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.darkCoffee,
                                ),
                              ),
                            ),
                            Text(
                              '${_angka(data['jumlah_transaksi'])}x',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textGrey,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              rupiah(_angka(data['total'])),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.coffee,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 20),
          const SectionTitle('Produk Terlaris'),
          const SizedBox(height: 8),
          AppCard(
            child: terlaris.isEmpty
                ? const Text(
                    'Belum ada produk terjual.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
                  )
                : Column(
                    children: terlaris.map((item) {
                      final data = Map<String, dynamic>.from(item);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: Row(
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.latte,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                '${terlaris.indexOf(item) + 1}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.coffee,
                                ),
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                '${data['nama_produk']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.darkCoffee,
                                ),
                              ),
                            ),
                            Text(
                              '${_angka(data['jumlah_terjual'])} terjual',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tombolTanggal(String label, DateTime tanggal, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.latte),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 14, color: AppColors.coffee),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textGrey,
                    ),
                  ),
                  Text(
                    tanggalSingkat(tanggal),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkCoffee,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
