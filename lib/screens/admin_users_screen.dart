import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// Pengelolaan akun kasir oleh admin.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _filter = 'pending';
  List<User> _users = [];
  bool _memuat = true;
  String? _error;
  int? _idDiproses;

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

      final users = await ApiService.getUsers(
        token,
        role: 'kasir',
        isActive: _filter == 'pending'
            ? false
            : _filter == 'aktif'
                ? true
                : null,
      );

      if (!mounted) return;
      setState(() {
        _users = users;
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

  Future<void> _ubahStatus(User user, bool aktif) async {
    if (!aktif) {
      final setuju = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Nonaktifkan kasir?'),
          content: Text(
            '${user.nama} tidak akan bisa login sampai diaktifkan kembali.',
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Nonaktifkan',
                style: TextStyle(color: AppColors.merah),
              ),
            ),
          ],
        ),
      );

      if (setuju != true || !mounted) return;
    }

    setState(() => _idDiproses = user.id);

    try {
      final token = await Session.token();
      if (token == null) throw ApiException('Sesi berakhir.', 401);

      await ApiService.updateUserStatus(token: token, id: user.id, aktif: aktif);

      if (!mounted) return;
      tampilkanPesan(
        context,
        aktif ? '${user.nama} berhasil diaktifkan' : '${user.nama} dinonaktifkan',
      );
      await _muat();
    } on ApiException catch (error) {
      if (!mounted) return;
      tampilkanPesan(context, error.message, error: true);
    } finally {
      if (mounted) setState(() => _idDiproses = null);
    }
  }

  Future<void> _tambahKasir() async {
    final formKey = GlobalKey<FormState>();
    final nama = TextEditingController();
    final email = TextEditingController();
    final password = TextEditingController();

    final hasil = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Tambah Akun Kasir'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nama,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nama'),
                    validator: (nilai) => (nilai ?? '').trim().isEmpty
                        ? 'Nama wajib diisi'
                        : null,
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
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      helperText: 'Minimal 6 karakter',
                    ),
                    validator: (nilai) {
                      final teks = nilai ?? '';
                      if (teks.isEmpty) return 'Password wajib diisi';
                      if (teks.length < 6) return 'Minimal 6 karakter';
                      return null;
                    },
                  ),
                ],
              ),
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
                  'password': password.text,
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
    password.dispose();

    if (hasil == null || !mounted) return;

    setState(() => _memuat = true);

    try {
      final token = await Session.token();
      if (token == null) throw ApiException('Sesi berakhir.', 401);

      await ApiService.createKasir(
        token: token,
        nama: hasil['nama']!,
        email: hasil['email']!,
        password: hasil['password']!,
      );

      if (!mounted) return;
      tampilkanPesan(context, 'Akun kasir berhasil dibuat dan langsung aktif');
      _filter = 'aktif';
      await _muat();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _memuat = false);
      tampilkanPesan(context, error.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kasir')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambahKasir,
        backgroundColor: AppColors.coffee,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Tambah Kasir'),
      ),
      body: AppBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
              child: Row(
                children: [
                  _chip('Menunggu', 'pending'),
                  const SizedBox(width: 8),
                  _chip('Aktif', 'aktif'),
                  const SizedBox(width: 8),
                  _chip('Semua', 'semua'),
                ],
              ),
            ),
            Expanded(child: _isi()),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, String nilai) {
    final dipilih = _filter == nilai;

    return GestureDetector(
      onTap: () {
        if (_filter == nilai) return;
        setState(() => _filter = nilai);
        _muat();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: dipilih ? Colors.white : AppColors.darkCoffee,
          ),
        ),
      ),
    );
  }

  Widget _isi() {
    if (_memuat) return const LoadingView(pesan: 'Memuat akun kasir...');
    if (_error != null) return ErrorView(pesan: _error!, onRetry: _muat);

    if (_users.isEmpty) {
      return EmptyView(
        icon: Icons.badge_outlined,
        judul: _filter == 'pending' ? 'Tidak ada kasir menunggu' : 'Belum ada kasir',
        pesan: _filter == 'pending'
            ? 'Pendaftaran kasir baru akan muncul di sini untuk disetujui.'
            : 'Tambahkan akun kasir lewat tombol di bawah.',
      );
    }

    return RefreshIndicator(
      color: AppColors.coffee,
      onRefresh: _muat,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 96),
        itemCount: _users.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final user = _users[index];
          final diproses = _idDiproses == user.id;

          return AppCard(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.latte,
                  child: Text(
                    _inisial(user.nama),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.coffee,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkCoffee,
                        ),
                      ),
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textGrey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          StatusChip(
                            status: user.isActive ? 'paid' : 'pending',
                            label: user.isActive ? 'Aktif' : 'Menunggu',
                          ),
                          if (user.createdAt != null) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Daftar ${tanggalSingkat(user.createdAt!)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textGrey,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (diproses)
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else if (user.isActive)
                  TextButton(
                    onPressed: () => _ubahStatus(user, false),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.merah,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const Text('Nonaktifkan', style: TextStyle(fontSize: 11)),
                  )
                else
                  TextButton(
                    onPressed: () => _ubahStatus(user, true),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.hijau,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const Text('Setujui', style: TextStyle(fontSize: 11)),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _inisial(String nama) {
    final bagian = nama.trim().split(' ').where((kata) => kata.isNotEmpty).toList();
    if (bagian.isEmpty) return 'K';
    if (bagian.length == 1) return bagian.first[0].toUpperCase();
    return (bagian.first[0] + bagian[1][0]).toUpperCase();
  }
}
