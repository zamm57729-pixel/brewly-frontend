import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/main_nav.dart';
import 'services/api_service.dart';
import 'services/session.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BrewlyApp());
}

class BrewlyApp extends StatelessWidget {
  const BrewlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brewly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}

/// Mengecek token di SharedPreferences sebelum masuk ke halaman utama.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _cekSesi();
  }

  Future<void> _cekSesi() async {
    final token = await Session.token();
    final user = await Session.user();

    if (token == null || user == null) {
      _buka(const LoginScreen());
      return;
    }

    // Cek token masih berlaku dengan memanggil /api/auth/profile
    try {
      final profil = await ApiService.getProfile(token);
      await Session.simpan(profil, token);
      _buka(MainNav(user: profil));
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        // Token kedaluwarsa / akun dinonaktifkan -> hapus sesi, kembali ke login
        await Session.hapus();
        _buka(const LoginScreen());
      } else {
        // Server mati / tidak ada internet -> pakai data user yang tersimpan
        _buka(MainNav(user: user));
      }
    }
  }

  void _buka(Widget halaman) {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => halaman),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_cafe_rounded, size: 56, color: AppColors.coffee),
            SizedBox(height: 16),
            Text(
              'Brewly',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.darkCoffee,
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.coffee,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
