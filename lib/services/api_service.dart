import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config/api_config.dart';
import '../models/auth_result.dart';
import '../models/category.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user.dart';

/// Error yang dilempar ApiService supaya bisa ditampilkan di SnackBar.
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

/// Tipe gambar yang diterima backend (`middleware/upload.js`).
const _tipeGambarDidukung = <String>[
  'image/jpeg',
  'image/jpg',
  'image/png',
  'image/webp',
];

const _ekstensiGambar = <String>['jpg', 'jpeg', 'png', 'webp'];

/// Menentukan Content-Type part multipart untuk file gambar.
///
/// Tanpa ini `package:http` memakai `application/octet-stream`, sehingga
/// multer di backend menolak upload dengan pesan
/// "Format gambar harus JPG, JPEG, PNG, atau WEBP" dan gambar tidak pernah
/// tersimpan.
MediaType mediaTypeGambar(String? namaFile, String? mimeType) {
  final mime = (mimeType ?? '').trim().toLowerCase();
  if (_tipeGambarDidukung.contains(mime)) {
    return mime == 'image/jpg'
        ? MediaType('image', 'jpeg')
        : MediaType.parse(mime);
  }

  final ekstensi = _ekstensi(namaFile);
  switch (ekstensi) {
    case 'png':
      return MediaType('image', 'png');
    case 'webp':
      return MediaType('image', 'webp');
    default:
      return MediaType('image', 'jpeg');
  }
}

String _ekstensi(String? namaFile) {
  final nama = (namaFile ?? '').trim().toLowerCase();
  if (!nama.contains('.')) return '';
  final ekstensi = nama.split('.').last;
  return _ekstensiGambar.contains(ekstensi) ? ekstensi : '';
}

/// Memastikan nama file yang dikirim punya ekstensi gambar, karena backend
/// memakai ekstensi nama file untuk menyimpan gambar di folder `uploads/`.
String namaFileGambar(String? namaFile, String? mimeType) {
  final mentah = (namaFile ?? '').trim();
  final tanpaPath = mentah.isEmpty
      ? 'produk'
      : mentah.split(RegExp(r'[\\/]')).last.trim();
  final bersih = tanpaPath.isEmpty ? 'produk' : tanpaPath;

  final ekstensi = _ekstensi(bersih);
  if (ekstensi.isNotEmpty) return bersih;

  return '$bersih.${mediaTypeGambar(bersih, mimeType).subtype}';
}

/// Kumpulan fungsi untuk memanggil REST API Brewly.
class ApiService {
  static String get _base => ApiConfig.baseUrl;

  static Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$_base$path');
    return query == null ? uri : uri.replace(queryParameters: query);
  }

  static Map<String, String> _headers({String? token}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Mengubah response menjadi data, atau melempar ApiException jika gagal.
  static dynamic _process(http.Response response) {
    dynamic body;

    try {
      body = jsonDecode(response.body);
    } catch (_) {
      body = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    var pesan = 'Terjadi kesalahan (${response.statusCode})';
    if (body is Map && body['message'] != null) {
      pesan = '${body['message']}';
    }

    throw ApiException(pesan, response.statusCode);
  }

  /// Membungkus request agar error jaringan jadi pesan yang mudah dipahami.
  static Future<dynamic> _kirim(Future<http.Response> Function() aksi) async {
    try {
      return _process(await aksi());
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Tidak bisa terhubung ke server Brewly.\nPastikan backend berjalan di $_base',
        0,
      );
    }
  }

  // ================= AUTENTIKASI =================

  /// Login membutuhkan role yang dipilih di halaman login.
  /// Backend membandingkannya dengan role asli di database.
  static Future<AuthResult> login({
    required String email,
    required String password,
    required String role,
  }) async {
    final body = await _kirim(
      () => http.post(
        _uri('/api/auth/login'),
        headers: _headers(),
        body: jsonEncode({
          'email': email,
          'password': password,
          'role': role,
        }),
      ),
    );

    return AuthResult.fromJson(body['data']);
  }

  /// Register dengan role "user" atau "kasir".
  /// Kasir belum aktif dan tidak mendapatkan token (menunggu persetujuan admin).
  static Future<RegisterResult> register({
    required String nama,
    required String email,
    required String password,
    required String role,
  }) async {
    final body = await _kirim(
      () => http.post(
        _uri('/api/auth/register'),
        headers: _headers(),
        body: jsonEncode({
          'nama': nama,
          'email': email,
          'password': password,
          'role': role,
        }),
      ),
    );

    return RegisterResult.fromJson(Map<String, dynamic>.from(body['data']));
  }

  static Future<User> getProfile(String token) async {
    final body = await _kirim(
      () => http.get(_uri('/api/auth/profile'), headers: _headers(token: token)),
    );

    return User.fromJson(body['data']);
  }

  static Future<void> logout(String token) async {
    await _kirim(
      () => http.post(_uri('/api/auth/logout'), headers: _headers(token: token)),
    );
  }

  static Future<User> updateProfile({
    required String token,
    required String nama,
    required String email,
  }) async {
    final body = await _kirim(
      () => http.put(
        _uri('/api/auth/profile'),
        headers: _headers(token: token),
        body: jsonEncode({'nama': nama, 'email': email}),
      ),
    );

    return User.fromJson(Map<String, dynamic>.from(body['data']));
  }

  static Future<void> changePassword({
    required String token,
    required String passwordLama,
    required String passwordBaru,
  }) async {
    await _kirim(
      () => http.put(
        _uri('/api/auth/password'),
        headers: _headers(token: token),
        body: jsonEncode({
          'password_lama': passwordLama,
          'password_baru': passwordBaru,
        }),
      ),
    );
  }

  // ================= KATEGORI =================

  static Future<List<Category>> getCategories() async {
    final body = await _kirim(() => http.get(_uri('/api/categories')));

    return (body['data'] as List<dynamic>)
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<Category> createCategory({
    required String token,
    required String nama,
    String? deskripsi,
  }) async {
    final body = await _kirim(
      () => http.post(
        _uri('/api/categories'),
        headers: _headers(token: token),
        body: jsonEncode({'nama_kategori': nama, 'deskripsi': deskripsi}),
      ),
    );

    return Category.fromJson(body['data']);
  }

  static Future<Category> updateCategory({
    required String token,
    required int id,
    required String nama,
    String? deskripsi,
  }) async {
    final body = await _kirim(
      () => http.put(
        _uri('/api/categories/$id'),
        headers: _headers(token: token),
        body: jsonEncode({'nama_kategori': nama, 'deskripsi': deskripsi}),
      ),
    );

    return Category.fromJson(body['data']);
  }

  static Future<void> deleteCategory({
    required String token,
    required int id,
  }) async {
    await _kirim(
      () => http.delete(
        _uri('/api/categories/$id'),
        headers: _headers(token: token),
      ),
    );
  }

  // ================= PRODUK =================

  static Future<List<Product>> getProducts({
    String? search,
    int? idCategory,
  }) async {
    final query = <String, String>{};

    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }

    if (idCategory != null) {
      query['id_category'] = '$idCategory';
    }

    final body = await _kirim(
      () => http.get(_uri('/api/products', query.isEmpty ? null : query)),
    );

    return (body['data'] as List<dynamic>)
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<Product> getProduct(int id) async {
    final body = await _kirim(() => http.get(_uri('/api/products/$id')));

    return Product.fromJson(body['data']);
  }

  /// Menambah (id null) atau mengubah produk dengan multipart/form-data
  /// karena endpoint admin menerima field teks + file gambar.
  static Future<Product> saveProduct({
    required String token,
    int? id,
    required int idCategory,
    required String nama,
    String? deskripsi,
    required double harga,
    required int stok,
    required bool tersedia,
    Uint8List? gambarBytes,
    String? gambarNama,
    String? gambarMimeType,
  }) async {
    final method = id == null ? 'POST' : 'PUT';
    final path = id == null ? '/api/products' : '/api/products/$id';

    final request = http.MultipartRequest(method, _uri(path));
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';
    request.fields['id_category'] = '$idCategory';
    request.fields['nama_produk'] = nama;
    request.fields['deskripsi'] = deskripsi ?? '';
    request.fields['harga'] = harga.toStringAsFixed(0);
    request.fields['stok'] = '$stok';
    request.fields['is_available'] = tersedia ? '1' : '0';

    if (gambarBytes != null) {
      final namaFile = namaFileGambar(gambarNama, gambarMimeType);

      request.files.add(
        http.MultipartFile.fromBytes(
          'gambar',
          gambarBytes,
          filename: namaFile,
          contentType: mediaTypeGambar(namaFile, gambarMimeType),
        ),
      );
    }

    final body = await _kirim(() async {
      final streamed = await request.send();
      return http.Response.fromStream(streamed);
    });

    return Product.fromJson(body['data']);
  }

  static Future<void> deleteProduct({
    required String token,
    required int id,
  }) async {
    await _kirim(
      () => http.delete(
        _uri('/api/products/$id'),
        headers: _headers(token: token),
      ),
    );
  }

  // ================= TRANSAKSI =================

  /// items berisi daftar { 'id_product': 1, 'jumlah': 2 }
  /// Harga TIDAK dikirim karena dihitung backend dari database.
  static Future<Order> createOrder({
    required String token,
    required String paymentMethod,
    String? customerName,
    String? catatan,
    required List<Map<String, dynamic>> items,
  }) async {
    final body = await _kirim(
      () => http.post(
        _uri('/api/orders'),
        headers: _headers(token: token),
        body: jsonEncode({
          'customer_name': customerName,
          'payment_method': paymentMethod,
          'catatan': catatan,
          'items': items,
        }),
      ),
    );

    return Order.fromJson(Map<String, dynamic>.from(body['data']));
  }

  static Future<List<Order>> getOrders(String token, {String? status}) async {
    final query = (status != null && status.isNotEmpty) ? {'status': status} : null;

    final body = await _kirim(
      () => http.get(_uri('/api/orders', query), headers: _headers(token: token)),
    );

    return (body['data'] as List<dynamic>)
        .map((item) => Order.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Proses pembayaran (paid) atau pembatalan (cancelled).
  /// Hanya admin & kasir yang diizinkan backend.
  static Future<void> updateOrderStatus({
    required String token,
    required int id,
    required String status,
    String? paymentMethod,
  }) async {
    await _kirim(
      () => http.patch(
        _uri('/api/orders/$id/status'),
        headers: _headers(token: token),
        body: jsonEncode({
          'status': status,
          'payment_method': ?paymentMethod,
        }),
      ),
    );
  }

  static Future<Order> getOrder(String token, int id) async {
    final body = await _kirim(
      () => http.get(_uri('/api/orders/$id'), headers: _headers(token: token)),
    );

    return Order.fromJson(Map<String, dynamic>.from(body['data']));
  }

  // ================= DASHBOARD =================

  static Future<Map<String, dynamic>> getAdminDashboard(String token) async {
    final body = await _kirim(
      () => http.get(
        _uri('/api/dashboard/admin'),
        headers: _headers(token: token),
      ),
    );

    return Map<String, dynamic>.from(body['data']);
  }

  static Future<Map<String, dynamic>> getKasirDashboard(String token) async {
    final body = await _kirim(
      () => http.get(
        _uri('/api/dashboard/kasir'),
        headers: _headers(token: token),
      ),
    );

    return Map<String, dynamic>.from(body['data']);
  }

  static Future<Map<String, dynamic>> getUserDashboard(String token) async {
    final body = await _kirim(
      () => http.get(
        _uri('/api/dashboard/user'),
        headers: _headers(token: token),
      ),
    );

    return Map<String, dynamic>.from(body['data']);
  }

  // ================= PENGELOLAAN AKUN (ADMIN) =================

  static Future<List<User>> getUsers(
    String token, {
    String? role,
    bool? isActive,
    String? search,
  }) async {
    final query = <String, String>{};

    if (role != null && role.isNotEmpty) query['role'] = role;
    if (isActive != null) query['is_active'] = isActive ? '1' : '0';
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }

    final body = await _kirim(
      () => http.get(
        _uri('/api/users', query.isEmpty ? null : query),
        headers: _headers(token: token),
      ),
    );

    return (body['data'] as List<dynamic>)
        .map((item) => User.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<User> createKasir({
    required String token,
    required String nama,
    required String email,
    required String password,
  }) async {
    final body = await _kirim(
      () => http.post(
        _uri('/api/users'),
        headers: _headers(token: token),
        body: jsonEncode({
          'nama': nama,
          'email': email,
          'password': password,
          'role': 'kasir',
        }),
      ),
    );

    return User.fromJson(Map<String, dynamic>.from(body['data']));
  }

  static Future<User> updateUserStatus({
    required String token,
    required int id,
    required bool aktif,
  }) async {
    final body = await _kirim(
      () => http.patch(
        _uri('/api/users/$id/status'),
        headers: _headers(token: token),
        body: jsonEncode({'is_active': aktif ? 1 : 0}),
      ),
    );

    return User.fromJson(Map<String, dynamic>.from(body['data']));
  }

  // ================= LAPORAN =================

  static Future<Map<String, dynamic>> getSalesReport(
    String token, {
    String? startDate,
    String? endDate,
  }) async {
    final query = <String, String>{};
    if (startDate != null) query['start_date'] = startDate;
    if (endDate != null) query['end_date'] = endDate;

    final body = await _kirim(
      () => http.get(
        _uri('/api/reports/sales', query.isEmpty ? null : query),
        headers: _headers(token: token),
      ),
    );

    return Map<String, dynamic>.from(body['data']);
  }
}
