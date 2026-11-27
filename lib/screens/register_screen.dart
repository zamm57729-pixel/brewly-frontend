import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../widgets/common.dart';
import 'main_nav.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  String _role = 'user';
  bool _memuat = false;
  bool _lihatPassword = false;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _memuat = true);

    try {
      final hasil = await ApiService.register(
        nama: _nama.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        role: _role,
      );

      if (hasil.menungguPersetujuan || hasil.token == null) {
        if (!mounted) return;

        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Row(
                children: [
                  Icon(Icons.hourglass_top_rounded, color: AppColors.kuning),
                  SizedBox(width: 8),
                  Text('Menunggu Persetujuan'),
                ],
              ),
              content: const Text(
                'Pendaftaran kasir berhasil. Akun kamu harus disetujui admin '
                'sebelum bisa login. Silakan hubungi admin Brewly.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: AppColors.textGrey,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Mengerti'),
                ),
              ],
            );
          },
        );

        if (!mounted) return;
        Navigator.of(context).pop();
        return;
      }

      await Session.simpan(hasil.user, hasil.token!);

      if (!mounted) return;

      // User langsung masuk ke halaman utama
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => MainNav(user: hasil.user)),
        (route) => false,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      tampilkanPesan(context, error.message, error: true);
    } catch (_) {
      if (!mounted) return;
      tampilkanPesan(context, 'Terjadi kesalahan. Coba lagi.', error: true);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Akun')),
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Gabung ke '),
                        TextSpan(
                          text: 'Brewly',
                          style: AppText.display(
                            34,
                            style: FontStyle.italic,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                    style: AppText.display(34),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Satu akun untuk memesan kopi, atau bergabung sebagai '
                    'kasir dan bantu melayani pelanggan.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.5,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'JENIS AKUN',
                    style: AppText.label.copyWith(fontSize: 8.5),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.latte),
                      ),
                    ),
                    child: Row(
                      children: [
                        _kartuRole(
                          value: 'user',
                          label: 'User',
                          icon: Icons.person_outline_rounded,
                        ),
                        _kartuRole(
                          value: 'kasir',
                          label: 'Kasir',
                          icon: Icons.storefront_outlined,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _role == 'kasir'
                        ? 'Akun kasir perlu disetujui admin sebelum bisa login.'
                        : 'Akun user langsung aktif dan siap memesan.',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.lightCoffee,
                    ),
                  ),
                  const SizedBox(height: 22),
                  TextFormField(
                    controller: _nama,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nama lengkap',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (nilai) {
                      if ((nilai ?? '').trim().isEmpty) return 'Nama wajib diisi';
                      if ((nilai ?? '').trim().length < 2) {
                        return 'Nama minimal 2 karakter';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      hintText: 'nama@email.com',
                      prefixIcon: Icon(Icons.mail_outline_rounded),
                    ),
                    validator: (nilai) {
                      final email = (nilai ?? '').trim();
                      if (email.isEmpty) return 'Email wajib diisi';
                      if (!email.contains('@')) return 'Format email tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _password,
                    obscureText: !_lihatPassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      helperText: 'Minimal 6 karakter',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _lihatPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () {
                          setState(() => _lihatPassword = !_lihatPassword);
                        },
                      ),
                    ),
                    validator: (nilai) {
                      final password = nilai ?? '';
                      if (password.isEmpty) return 'Password wajib diisi';
                      if (password.length < 6) {
                        return 'Password minimal 6 karakter';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _memuat ? null : _daftar,
                    child: _memuat
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.paper,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Daftar Sekarang'),
                              SizedBox(width: 10),
                              Icon(Icons.arrow_upward_rounded, size: 16),
                            ],
                          ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed:
                          _memuat ? null : () => Navigator.of(context).pop(),
                      child: const Text('Sudah punya akun? Masuk'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _kartuRole({
    required String value,
    required String label,
    required IconData icon,
  }) {
    final dipilih = _role == value;

    return Expanded(
      child: InkWell(
        onTap: _memuat ? null : () => setState(() => _role = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: dipilih ? AppColors.accent : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: dipilih ? AppColors.accent : AppColors.lightCoffee,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: dipilih ? FontWeight.w800 : FontWeight.w600,
                  color: dipilih ? AppColors.darkCoffee : AppColors.textGrey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
