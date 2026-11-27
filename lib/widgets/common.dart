import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../utils/app_theme.dart';

/// Gambar produk dari server.
///
/// - [gambar]      : path relatif dari field `gambar` (mis. `/uploads/a.jpg`)
/// - [urlLengkap]  : field `gambar_url` dari backend, dipakai lebih dulu
class ProductImage extends StatelessWidget {
  final String? gambar;
  final String? urlLengkap;
  final double? width;
  final double? height;
  final double radius;

  const ProductImage({
    super.key,
    required this.gambar,
    this.urlLengkap,
    this.width,
    this.height,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final url = ApiConfig.urlGambar(gambar, urlLengkap: urlLengkap);

    if (url == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: _placeholder(),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        semanticLabel: 'Gambar produk',
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Gagal memuat gambar produk: $url -> $error');
          return _placeholder(
            ikon: Icons.broken_image_outlined,
            label: 'Gambar gagal dimuat',
          );
        },
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _placeholder(
            ikon: null,
            label: 'Memuat gambar',
            child: const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
      ),
    );
  }

  Widget _placeholder({
    IconData? ikon = Icons.local_cafe_rounded,
    String? label,
    Widget? child,
  }) {
    return Container(
      width: width,
      height: height,
      color: AppColors.latte,
      alignment: Alignment.center,
      child: child ??
          Icon(
            ikon ?? Icons.local_cafe_rounded,
            color: AppColors.lightCoffee,
            size: 30,
            semanticLabel: label,
          ),
    );
  }
}

class LoadingView extends StatelessWidget {
  final String pesan;

  const LoadingView({super.key, this.pesan = 'Memuat data...'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
          const SizedBox(height: 16),
          Text(
            pesan.toUpperCase(),
            style: AppText.label.copyWith(color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String pesan;

  const EmptyView({
    super.key,
    this.icon = Icons.inbox_rounded,
    required this.judul,
    required this.pesan,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.paper,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.latte),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkCoffee.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(icon, size: 34, color: AppColors.accent),
            ),
            const SizedBox(height: 20),
            Text(judul, textAlign: TextAlign.center, style: AppText.display(22)),
            const SizedBox(height: 8),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.5,
                color: AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  final String pesan;
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.pesan, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 38,
              color: AppColors.accent,
            ),
            const SizedBox(height: 14),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textGrey,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label status bergaya cap/stempel tiket.
class StatusChip extends StatelessWidget {
  final String status;
  final String label;

  const StatusChip({super.key, required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    Color warna;
    switch (status) {
      case 'paid':
        warna = AppColors.hijau;
        break;
      case 'cancelled':
        warna = AppColors.merah;
        break;
      default:
        warna = AppColors.kuning;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: warna.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: warna,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

/// Latar kertas dengan cincin kopi samar dan tekstur garis halus.
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF6EFE5),
                AppColors.cream,
                Color(0xFFEFE3D3),
              ],
              stops: [0, 0.55, 1],
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: const _PaperMarksPainter()),
          ),
        ),
        child,
      ],
    );
  }
}

class _PaperMarksPainter extends CustomPainter {
  const _PaperMarksPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = AppColors.accent.withValues(alpha: 0.13);

    canvas.drawCircle(Offset(size.width * 0.94, 74), 82, ring);
    canvas.drawCircle(
      Offset(size.width * 0.94, 74),
      100,
      ring..color = AppColors.accent.withValues(alpha: 0.06),
    );

    // Cincin kopi tebal yang sengaja tidak penuh.
    final stain = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..color = AppColors.coffee.withValues(alpha: 0.045);
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(-24, size.height * 0.72),
        radius: 78,
      ),
      -math.pi * 0.35,
      math.pi * 1.25,
      false,
      stain,
    );

    final hairline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.darkCoffee.withValues(alpha: 0.045);
    for (var i = 0; i < 3; i++) {
      final y = size.height * 0.18 + i * 8;
      canvas.drawLine(
        Offset(size.width - 54, y),
        Offset(size.width - 18, y),
        hairline,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Kotak kertas untuk konten, bukan kartu putih generik.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.latte.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkCoffee.withValues(alpha: 0.055),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Judul bagian dengan aksen kecil dan aksi opsional.
class SectionTitle extends StatelessWidget {
  final String judul;
  final String? aksi;
  final VoidCallback? onAksi;

  const SectionTitle(
    this.judul, {
    super.key,
    this.aksi,
    this.onAksi,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(judul, style: AppText.display(21)),
        ),
        if (aksi != null)
          InkWell(
            onTap: onAksi,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                children: [
                  Text(
                    aksi!.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 9.5,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w800,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.arrow_outward_rounded,
                    size: 13,
                    color: AppColors.accent,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Kartu statistik ringkas untuk dashboard.
class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String nilai;
  final Color? warna;
  final String? keterangan;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.nilai,
    this.warna,
    this.keterangan,
  });

  @override
  Widget build(BuildContext context) {
    final warnaAksen = warna ?? AppColors.accent;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: warnaAksen),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8.5,
                    height: 1.2,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textGrey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            nilai,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.display(25),
          ),
          if (keterangan != null) ...[
            const SizedBox(height: 3),
            Text(
              keterangan!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: warnaAksen,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Garis putus-putus untuk memisahkan bagian bergaya struk.
class DashedDivider extends StatelessWidget {
  final Color color;
  final double height;

  const DashedDivider({
    super.key,
    this.color = AppColors.latte,
    this.height = 1,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _DashedLinePainter(color)),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;

  const _DashedLinePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    const dash = 4.0;
    const gap = 4.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Header editorial untuk dashboard staf (admin & kasir).
class BrewlyDeskHeader extends StatelessWidget {
  final String eyebrow;
  final String greeting;
  final String nama;
  final String subtitle;
  final String badge;

  const BrewlyDeskHeader({
    super.key,
    required this.eyebrow,
    required this.greeting,
    required this.nama,
    required this.subtitle,
    required this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.darkCoffee,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkCoffee.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -58,
            top: -62,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.28),
                  width: 22,
                ),
              ),
            ),
          ),
          Positioned(
            right: -16,
            bottom: -40,
            child: Icon(
              Icons.coffee_maker_outlined,
              size: 118,
              color: AppColors.cream.withValues(alpha: 0.055),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      eyebrow,
                      style: AppText.label.copyWith(
                        fontSize: 8,
                        letterSpacing: 1.5,
                        color: AppColors.cream.withValues(alpha: 0.5),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.65),
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(
                          fontSize: 8,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  greeting,
                  style: AppText.display(
                    15,
                    style: FontStyle.italic,
                    color: AppColors.cream.withValues(alpha: 0.58),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(27, color: AppColors.cream),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    color: AppColors.cream.withValues(alpha: 0.55),
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Container(
                      width: 14,
                      height: 1.2,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'BUKA 08.00 — 22.00',
                      style: TextStyle(
                        fontSize: 7.5,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cream.withValues(alpha: 0.45),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'BREWLY CO. / EST. 24',
                      style: TextStyle(
                        fontSize: 7.5,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cream.withValues(alpha: 0.45),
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
}

/// Monogram Brewly untuk branding.
class BrewlyMark extends StatelessWidget {
  final double size;

  const BrewlyMark({super.key, this.size = 46});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.darkCoffee,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.local_cafe_rounded,
            color: AppColors.cream,
            size: size * 0.46,
          ),
          Positioned(
            top: size * 0.16,
            right: size * 0.16,
            child: Container(
              width: size * 0.15,
              height: size * 0.15,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Menampilkan pesan error di bawah layar.
void tampilkanPesan(BuildContext context, String pesan, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(pesan),
      backgroundColor: error ? AppColors.merah : AppColors.darkCoffee,
    ),
  );
}
