import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/cart.dart';
import '../utils/app_theme.dart';
import '../widgets/brewly_nav_bar.dart';
import 'admin_categories_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_products_screen.dart';
import 'cart_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'kasir_dashboard_screen.dart';
import 'kasir_products_screen.dart';
import 'kasir_transaction_screen.dart';
import 'profile_screen.dart';

/// Navigasi utama yang berbeda untuk setiap role.
class MainNav extends StatefulWidget {
  final User user;
  final int initialIndex;

  const MainNav({super.key, required this.user, this.initialIndex = 0});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  late int _index = widget.initialIndex;
  final Set<int> _sudahDibuka = {};

  @override
  void initState() {
    super.initState();
    _sudahDibuka.add(0);
    _sudahDibuka.add(widget.initialIndex);
  }

  void _pilihTab(int index) {
    setState(() {
      _index = index;
      _sudahDibuka.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user.isAdmin) return _shellAdmin();
    if (widget.user.isKasir) return _shellKasir();
    return _shellUser();
  }

  /// IndexedStack hanya membangun tab yang sudah pernah dibuka supaya
  /// halaman tidak memanggil API yang tidak diperlukan sejak awal.
  Widget _isi(List<Widget> halaman) {
    return IndexedStack(
      index: _index,
      children: List.generate(halaman.length, (i) {
        if (i != _index && !_sudahDibuka.contains(i)) {
          return const SizedBox.shrink();
        }
        return halaman[i];
      }),
    );
  }

  Widget _shellAdmin() {
    return Scaffold(
      body: _isi([
        AdminDashboardScreen(user: widget.user),
        const AdminProductsScreen(),
        const AdminCategoriesScreen(),
        const AdminOrdersScreen(),
        ProfileScreen(user: widget.user),
      ]),
      bottomNavigationBar: BrewlyNavBar(
        selectedIndex: _index,
        onSelected: _pilihTab,
        items: const [
          BrewlyNavItem(
            icon: Icons.space_dashboard_outlined,
            activeIcon: Icons.space_dashboard_rounded,
            label: 'Dashboard',
          ),
          BrewlyNavItem(
            icon: Icons.local_cafe_outlined,
            activeIcon: Icons.local_cafe_rounded,
            label: 'Produk',
          ),
          BrewlyNavItem(
            icon: Icons.category_outlined,
            activeIcon: Icons.category_rounded,
            label: 'Kategori',
          ),
          BrewlyNavItem(
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long_rounded,
            label: 'Transaksi',
          ),
          BrewlyNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _shellKasir() {
    return Scaffold(
      body: _isi([
        KasirDashboardScreen(user: widget.user),
        const KasirTransactionScreen(),
        const KasirProductsScreen(),
        HistoryScreen(user: widget.user),
        ProfileScreen(user: widget.user),
      ]),
      bottomNavigationBar: BrewlyNavBar(
        selectedIndex: _index,
        onSelected: _pilihTab,
        items: const [
          BrewlyNavItem(
            icon: Icons.space_dashboard_outlined,
            activeIcon: Icons.space_dashboard_rounded,
            label: 'Dashboard',
          ),
          BrewlyNavItem(
            icon: Icons.point_of_sale_outlined,
            activeIcon: Icons.point_of_sale_rounded,
            label: 'Kasir',
          ),
          BrewlyNavItem(
            icon: Icons.local_cafe_outlined,
            activeIcon: Icons.local_cafe_rounded,
            label: 'Produk',
          ),
          BrewlyNavItem(
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long_rounded,
            label: 'Riwayat',
          ),
          BrewlyNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _shellUser() {
    return Scaffold(
      body: _isi([
        HomeScreen(user: widget.user),
        HistoryScreen(user: widget.user),
        ProfileScreen(user: widget.user),
      ]),
      floatingActionButton: _index == 0
          ? ValueListenableBuilder<int>(
              valueListenable: Cart.instance.jumlahItem,
              builder: (context, jumlah, _) {
                return FloatingActionButton.extended(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    );
                  },
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.darkCoffee,
                  elevation: 3,
                  shape: const StadiumBorder(),
                  icon: Badge(
                    isLabelVisible: jumlah > 0,
                    backgroundColor: AppColors.darkCoffee,
                    textColor: AppColors.cream,
                    label: Text('$jumlah'),
                    child: const Icon(Icons.shopping_bag_outlined),
                  ),
                  label: const Text(
                    'Keranjang',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                );
              },
            )
          : null,
      bottomNavigationBar: BrewlyNavBar(
        selectedIndex: _index,
        onSelected: _pilihTab,
        items: const [
          BrewlyNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Beranda',
          ),
          BrewlyNavItem(
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long_rounded,
            label: 'Riwayat',
          ),
          BrewlyNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
