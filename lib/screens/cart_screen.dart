import 'package:flutter/material.dart';

import '../services/cart.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: AppBackground(
        child: AnimatedBuilder(
          animation: Cart.instance.jumlahItem,
          builder: (context, _) {
          final items = Cart.instance.items;

          if (items.isEmpty) {
            return const EmptyView(
              icon: Icons.shopping_bag_outlined,
              judul: 'Keranjang masih kosong',
              pesan: 'Pilih produk favoritmu di halaman Home.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];

              return AppCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductImage(
                      gambar: item.product.gambar,
                      width: 64,
                      height: 64,
                      radius: 12,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.product.nama,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkCoffee,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  Cart.instance.hapus(item.product.id);
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: const Padding(
                                  padding: EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: AppColors.merah,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            rupiah(item.product.harga),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textGrey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _tombolJumlah(
                                icon: Icons.remove_rounded,
                                aktif: item.jumlah > 1,
                                onTap: () => Cart.instance.ubahJumlah(
                                  item.product.id,
                                  item.jumlah - 1,
                                ),
                              ),
                              SizedBox(
                                width: 34,
                                child: Text(
                                  '${item.jumlah}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkCoffee,
                                  ),
                                ),
                              ),
                              _tombolJumlah(
                                icon: Icons.add_rounded,
                                aktif: item.jumlah < item.product.stok,
                                onTap: () => Cart.instance.ubahJumlah(
                                  item.product.id,
                                  item.jumlah + 1,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                rupiah(item.subtotal),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.coffee,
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
            },
          );
        },
        ),
      ),
      bottomNavigationBar: AnimatedBuilder(
        animation: Cart.instance.jumlahItem,
        builder: (context, _) {
          if (Cart.instance.items.isEmpty) return const SizedBox.shrink();

          final total = Cart.instance.total;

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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text(
                              'TOTAL',
                              style: AppText.label.copyWith(fontSize: 8.5),
                            ),
                            const Spacer(),
                            Text(
                              rupiah(total),
                              style: AppText.display(24),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CheckoutScreen(),
                              ),
                            );
                          },
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Lanjut ke Checkout'),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 16),
                            ],
                          ),
                        ),
                      ],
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

  Widget _tombolJumlah({
    required IconData icon,
    required bool aktif,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: aktif ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: aktif ? AppColors.cream : AppColors.cream.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: aktif ? AppColors.darkCoffee : AppColors.latte,
          ),
        ),
        child: Icon(
          icon,
          size: 15,
          color: aktif ? AppColors.accent : AppColors.lightCoffee,
        ),
      ),
    );
  }
}
