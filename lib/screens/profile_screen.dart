import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/cart.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../widgets/common.dart';
import 'admin_categories_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_products_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_users_screen.dart';
import 'kasir_products_screen.dart';
import 'kasir_transaction_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final User user;

  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late User _user = widget.user;
  bool _memuat = false;

  @override
  void initState() {
    super.initState();
    _muatProfil();
  }

  /// Mengambil data terbaru dari /api/auth/profile (misalnya role berubah).
  Future<void> _muatProfil() async {
    setState(() => _memuat = true);

    try {
      final token = await Session.token();
      if (token == null) return;

      final profil = await ApiService.getProfile(token);
      await Session.simpanUser(profil);

      if (!mounted) return;
      setState(() => _user = profil);
    } on ApiException {
      // Diamkan saja, data lama tetap dipakai
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _editProfil() async {
    final formKey = GlobalKey<FormState>();
    final nama = TextEditingController(text: _user.nama);
    final email = TextEditingController(text: _user.email);

    final hasil = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Edit Profil'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nama,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nama'),
                  validator: (nilai) {
                    final teks = (nilai ?? '').trim();
                    if (teks.isEmpty) return 'Nama wajib diisi';
                    if (teks.length < 2) return 'Nama minimal 2 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (nilai) {
                    final teks = (nilai ?? '').trim();
                    if (teks.isEmpty) return 'Email wajib diisi';
                    if (!teks.contains('@')) return 'Email tidak valid';
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.of(dialogContext).pop({
                  'nama': nama.text.trim(),
                  'email': email.text.trim(),
                });
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    nama.dispose();
    email.dispose();

    if (hasil == null || !mounted) return;

    setState(() => _memuat = true);

    try {
      final token = await Session.token();
      if (token == null) throw ApiException('Sesi berakhir.', 401);

      final user = await ApiService.updateProfile(
        token: token,
        nama: hasil['nama']!,
        email: hasil['email']!,
      );

      await Session.simpanUser(user);

      if (!mounted) return;
      setState(() => _user = user);
      tampilkanPesan(context, 'Profil berhasil diperbarui');
    } on ApiException catch (error) {
      if (!mounted) return;
      tampilkanPesan(context, error.message, error: true);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _gantiPassword() async {
    final formKey = GlobalKey<FormState>();
    final lama = TextEditingController();
    final baru = TextEditingController();
    final ulangi = TextEditingController();

    final hasil = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Ganti Password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: lama,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password lama'),
                  validator: (nilai) => (nilai ?? '').isEmpty
                      ? 'Password lama wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: baru,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password baru',
                    helperText: 'Minimal 6 karakter',
                  ),
                  validator: (nilai) {
                    if ((nilai ?? '').length < 6) return 'Minimal 6 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: ulangi,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Ulangi password baru',
                  ),
                  validator: (nilai) => nilai != baru.text
                      ? 'Password tidak sama'
                      : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.of(dialogContext).pop({
                  'lama': lama.text,
                  'baru': baru.text,
                });
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    lama.dispose();
    baru.dispose();
    ulangi.dispose();

    if (hasil == null || !mounted) return;

    try {
      final token = await Session.token();
      if (token == null) throw ApiException('Sesi berakhir.', 401);

      await ApiService.changePassword(
        token: token,
        passwordLama: hasil['lama']!,
        passwordBaru: hasil['baru']!,
      );

      if (!mounted) return;
      tampilkanPesan(context, 'Password berhasil diubah');
    } on ApiException catch (error) {
      if (!mounted) return;
      tampilkanPesan(context, error.message, error: true);
    }
  }

  Future<void> _logout() async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Keluar dari akun?'),
          content: const Text(
            'Kamu perlu login lagi untuk mengakses Brewly.',
            style: TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Keluar',
                style: TextStyle(color: AppColors.merah),
              ),
            ),
          ],
        );
      },
    );

    if (setuju != true || !mounted) return;

    try {
      final token = await Session.token();
      if (token != null) await ApiService.logout(token);
    } on ApiException {
      // Token mungkin sudah kedaluwarsa, tetap lanjut hapus sesi lokal
    }

    await Session.hapus();
    Cart.instance.kosongkan();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _tentangAplikasi() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Tentang Brewly'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Aplikasi Coffee Shop Brewly dibuat dengan Flutter dan terhubung ke REST API backend Node.js + MySQL.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: AppColors.textGrey,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Server API:\n${ApiConfig.baseUrl}',
                style: const TextStyle(fontSize: 12, color: AppColors.darkCoffee),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: SafeArea(
        child: RefreshIndicator(
          color: AppColors.coffee,
          onRefresh: _muatProfil,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              _kartuProfil(),
              if (_user.isAdmin) ...[
                const SizedBox(height: 22),
                const Text(
                  'Menu Admin',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkCoffee,
                  ),
                ),
                const SizedBox(height: 10),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _menuTile(
                        icon: Icons.category_outlined,
                        judul: 'Kelola Kategori',
                        onTap: () => _buka(const AdminCategoriesScreen()),
                      ),
                      const Divider(height: 1),
                      _menuTile(
                        icon: Icons.local_cafe_outlined,
                        judul: 'Kelola Produk',
                        onTap: () => _buka(const AdminProductsScreen()),
                      ),
                      const Divider(height: 1),
                      _menuTile(
                        icon: Icons.receipt_long_outlined,
                        judul: 'Semua Transaksi',
                        onTap: () => _buka(const AdminOrdersScreen()),
                      ),
                      const Divider(height: 1),
                      _menuTile(
                        icon: Icons.bar_chart_outlined,
                        judul: 'Laporan Penjualan',
                        onTap: () => _buka(const AdminReportsScreen()),
                      ),
                      const Divider(height: 1),
                      _menuTile(
                        icon: Icons.manage_accounts_outlined,
                        judul: 'Kelola Akun Kasir',
                        onTap: () => _buka(const AdminUsersScreen()),
                      ),
                    ],
                  ),
                ),
              ],
              if (_user.isKasir) ...[
                const SizedBox(height: 22),
                const Text(
                  'Menu Kasir',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkCoffee,
                  ),
                ),
                const SizedBox(height: 10),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _menuTile(
                        icon: Icons.point_of_sale_outlined,
                        judul: 'Buat Transaksi',
                        onTap: () => _buka(const KasirTransactionScreen()),
                      ),
                      const Divider(height: 1),
                      _menuTile(
                        icon: Icons.local_cafe_outlined,
                        judul: 'Daftar Produk',
                        onTap: () => _buka(const KasirProductsScreen()),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              const Text(
                'Akun',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkCoffee,
                ),
              ),
              const SizedBox(height: 10),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _menuTile(
                      icon: Icons.edit_outlined,
                      judul: 'Edit Profil',
                      onTap: _editProfil,
                    ),
                    const Divider(height: 1),
                    _menuTile(
                      icon: Icons.lock_outline_rounded,
                      judul: 'Ganti Password',
                      onTap: _gantiPassword,
                    ),
                    const Divider(height: 1),
                    _menuTile(
                      icon: Icons.info_outline_rounded,
                      judul: 'Tentang Aplikasi',
                      onTap: _tentangAplikasi,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Logout'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.merah,
                  side: const BorderSide(color: AppColors.merah),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kartuProfil() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.darkCoffee, AppColors.coffee],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.coffee.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.latte,
              child: Text(
                _inisial(_user.nama),
                style: const TextStyle(
                  color: AppColors.coffee,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _user.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(23, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  _user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.accentSoft.withValues(alpha: 0.55),
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _user.roleLabel.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: AppColors.accentSoft,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: (_user.isActive ? AppColors.hijau : AppColors.merah)
                            .withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _user.isActive ? 'AKTIF' : 'NONAKTIF',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_memuat)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  void _buka(Widget halaman) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => halaman));
  }

  Widget _menuTile({
    required IconData icon,
    required String judul,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.coffee, size: 22),
      title: Text(
        judul,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColors.darkCoffee,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: AppColors.lightCoffee,
      ),
    );
  }

  String _inisial(String nama) {
    final bagian = nama.trim().split(' ').where((kata) => kata.isNotEmpty).toList();
    if (bagian.isEmpty) return 'B';
    if (bagian.length == 1) return bagian.first[0].toUpperCase();
    return (bagian.first[0] + bagian[1][0]).toUpperCase();
  }
}
