import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../widgets/common.dart';
import 'main_nav.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  String _role = 'user';
  bool _memuat = false;
  bool _lihatPassword = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _memuat = true);

    try {
      final hasil = await ApiService.login(
        email: _email.text.trim(),
        password: _password.text,
        role: _role,
      );

      // Simpan token JWT + data user ke SharedPreferences
      await Session.simpan(hasil.user, hasil.token);

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => MainNav(user: hasil.user)),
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
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 26),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ticker(),
                  const SizedBox(height: 22),
                  _brandBar(),
                  const SizedBox(height: 26),
                  _judul(),
                  const SizedBox(height: 12),
                  const Text(
                    'Masuk untuk melanjutkan pesanan, mengelola menu, dan '
                    'mencatat transaksi harianmu.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.55,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'MASUK SEBAGAI',
                    style: AppText.label.copyWith(color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 4),
                  _pemilihRole(),
                  const SizedBox(height: 22),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      hintText: 'nama@email.com',
                      prefixIcon: Icon(Icons.alternate_email_rounded, size: 20),
                    ),
                    validator: (nilai) {
                      final email = (nilai ?? '').trim();
                      if (email.isEmpty) return 'Email wajib diisi';
                      if (!email.contains('@')) return 'Format email tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _password,
                    obscureText: !_lihatPassword,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.key_rounded, size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _lihatPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() => _lihatPassword = !_lihatPassword);
                        },
                      ),
                    ),
                    validator: (nilai) {
                      if ((nilai ?? '').isEmpty) return 'Password wajib diisi';
                      return null;
                    },
                    onFieldSubmitted: (_) => _memuat ? null : _login(),
                  ),
                  const SizedBox(height: 26),
                  ElevatedButton(
                    onPressed: _memuat ? null : _login,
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
                              Text('Masuk'),
                              SizedBox(width: 10),
                              Icon(Icons.arrow_forward_rounded, size: 17),
                            ],
                          ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Belum punya akun?',
                        style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
                      ),
                      TextButton(
                        onPressed: _memuat
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const RegisterScreen(),
                                  ),
                                );
                              },
                        child: const Text(
                          'Daftar sekarang',
                          style: TextStyle(
                            fontSize: 12.5,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (kDebugMode) ...[
                    const SizedBox(height: 14),
                    const DashedDivider(),
                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                        'SERVER  ·  ${ApiConfig.baseUrl}',
                        style: const TextStyle(
                          fontSize: 8.5,
                          letterSpacing: 1,
                          color: AppColors.lightCoffee,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ticker() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.darkCoffee,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          'FRESHLY ROASTED   ·   SMALL BATCH   ·   BREWED DAILY',
          style: TextStyle(
            fontSize: 8.5,
            letterSpacing: 2.4,
            fontWeight: FontWeight.w700,
            color: AppColors.cream,
          ),
        ),
      ),
    );
  }

  Widget _brandBar() {
    return Row(
      children: [
        const BrewlyMark(size: 44),
        const SizedBox(width: 11),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'COFFEE BAR',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkCoffee,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Small batch · Slow brew',
                style: TextStyle(fontSize: 10.5, color: AppColors.textGrey),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.latte, width: 1.2),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            'EST. 24',
            style: TextStyle(
              fontSize: 8.5,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w800,
              color: AppColors.textGrey,
            ),
          ),
        ),
      ],
    );
  }

  Widget _judul() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Brewly',
                style: AppText.display(
                  58,
                  height: 0.95,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Coffee, crafted with intention.',
                style: AppText.display(
                  19,
                  style: FontStyle.italic,
                  color: AppColors.accent,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Transform.rotate(
          angle: -0.14,
          child: Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.55),
                width: 1.2,
              ),
            ),
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.wb_sunny_outlined,
                    size: 14,
                    color: AppColors.accent,
                  ),
                  SizedBox(height: 3),
                  Text(
                    'DAILY\nBREW',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 7.5,
                      height: 1.15,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w800,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _pemilihRole() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.latte)),
      ),
      child: Row(
        children: [
          _tabRole('admin', 'Admin', Icons.workspace_premium_outlined),
          _tabRole('kasir', 'Kasir', Icons.storefront_outlined),
          _tabRole('user', 'User', Icons.person_outline_rounded),
        ],
      ),
    );
  }

  Widget _tabRole(String value, String label, IconData icon) {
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
