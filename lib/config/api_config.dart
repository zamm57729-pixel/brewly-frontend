import 'package:flutter/foundation.dart';

/// Konfigurasi alamat backend Brewly.
///
/// Urutan penentuan [baseUrl]:
/// 1. `--dart-define=API_BASE_URL=...` (paling diutamakan)
/// 2. Android  -> [ipKomputer] bila diisi (HP fisik), jika kosong 10.0.2.2 (emulator)
/// 3. Platform lain (Chrome / Flutter Web, Windows, iOS simulator) -> localhost
///
/// Contoh menjalankan di HP Android fisik (WiFi sama dengan komputer):
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000
class ApiConfig {
  /// Nilai dari `flutter run/build --dart-define=API_BASE_URL=...`.
  /// Kosong berarti memakai alamat default sesuai platform.
  static const String _baseUrlDariEnv = String.fromEnvironment('API_BASE_URL');

  /// IP komputer untuk HP Android fisik.
  /// Biarkan kosong agar emulator tetap memakai 10.0.2.2, lalu isi lewat
  /// `--dart-define=API_BASE_URL=http://IP-KOMPUTER:5000`.
  static const String ipKomputer = '';

  static String get baseUrl {
    final dariEnv = _rapikan(_baseUrlDariEnv);
    if (dariEnv.isNotEmpty) return dariEnv;

    if (kIsWeb) return 'http://localhost:5000';

    if (defaultTargetPlatform == TargetPlatform.android) {
      // 10.0.2.2 adalah alamat komputer host dari dalam emulator Android
      final ip = _rapikan(ipKomputer);
      if (ip.isEmpty) return 'http://10.0.2.2:5000';
      return ip.contains(':') ? 'http://$ip' : 'http://$ip:5000';
    }

    return 'http://localhost:5000';
  }

  /// Mengubah field gambar dari backend menjadi URL lengkap yang bisa dimuat
  /// oleh `Image.network`.
  ///
  /// Backend mengirim dua field:
  /// - `gambar`     : path relatif, contoh `/uploads/produk-123.jpg`
  /// - `gambar_url` : URL lengkap, contoh `http://10.0.2.2:5000/uploads/produk-123.jpg`
  ///
  /// [urlLengkap] diutamakan karena sudah dibuat sesuai host yang dipakai
  /// client. [path] dipakai sebagai cadangan dan dinormalisasi supaya tidak
  /// menghasilkan URL rusak seperti `http://localhost:5000uploads/...`.
  static String? urlGambar(String? path, {String? urlLengkap}) {
    final dariBackend = _rapikan(urlLengkap ?? '');
    if (dariBackend.isNotEmpty) return _gabung(dariBackend);

    final mentah = _rapikan(path ?? '');
    if (mentah.isEmpty) return null;

    return _gabung(mentah);
  }

  /// Membersihkan spasi dan garis miring di akhir.
  static String _rapikan(String nilai) {
    var hasil = nilai.trim();
    while (hasil.endsWith('/')) {
      hasil = hasil.substring(0, hasil.length - 1);
    }
    return hasil;
  }

  /// Menyatukan URL/path gambar dengan [baseUrl] tanpa penggabungan ganda.
  static String _gabung(String nilai) {
    final uri = Uri.tryParse(nilai);

    // Sudah URL lengkap (misalnya dari field gambar_url) -> pakai apa adanya.
    if (uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty) {
      return uri.toString();
    }

    // Path relatif: samakan separator Windows dan buang garis miring awal
    // agar tidak menjadi "http://host:5000/uploads/..." yang salah.
    final jalur = nilai.replaceAll(r'\', '/');
    final relatif = jalur.startsWith('/') ? jalur.substring(1) : jalur;

    if (relatif.isEmpty) return '$baseUrl/';

    return '$baseUrl/$relatif';
  }
}
