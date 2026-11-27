import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import 'common.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onTambah;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onTambah,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(72),
                      topRight: Radius.circular(72),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.darkCoffee.withValues(alpha: 0.14),
                        blurRadius: 18,
                        offset: const Offset(0, 9),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(72),
                      topRight: Radius.circular(72),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    child: ProductImage(
                      gambar: product.gambar,
                      width: double.infinity,
                      height: 132,
                      radius: 0,
                    ),
                  ),
                ),
                if (!product.tersedia)
                  Positioned(
                    top: 12,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.paper,
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(
                            color: AppColors.merah.withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Text(
                          'HABIS',
                          style: TextStyle(
                            color: AppColors.merah,
                            fontSize: 8,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 7,
                  bottom: 7,
                  child: InkWell(
                    onTap: product.tersedia ? onTambah : null,
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: product.tersedia
                            ? AppColors.accent
                            : AppColors.latte,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.paper,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: 19,
                        color: product.tersedia
                            ? AppColors.darkCoffee
                            : AppColors.lightCoffee,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              product.namaKategori.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 8,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w800,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              product.nama,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.display(17.5, height: 1.1),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    rupiah(product.harga),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.coffee,
                    ),
                  ),
                ),
                if (product.tersedia)
                  Text(
                    'STOK ${product.stok}',
                    style: const TextStyle(
                      fontSize: 7.5,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w700,
                      color: AppColors.lightCoffee,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
