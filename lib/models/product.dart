class Product {
  final int id;
  final int idCategory;
  final String nama;
  final String? deskripsi;

  /// Harga decimal MySQL dikirim sebagai teks, contoh "15000.00".
  /// Karena itu dibaca dengan double.parse().
  final double harga;
  final int stok;
  final String? gambar;
  final bool tersedia;
  final String namaKategori;

  const Product({
    required this.id,
    required this.idCategory,
    required this.nama,
    this.deskripsi,
    required this.harga,
    required this.stok,
    this.gambar,
    required this.tersedia,
    required this.namaKategori,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id_product'],
      idCategory: json['id_category'],
      nama: json['nama_produk'] ?? '',
      deskripsi: json['deskripsi'],
      harga: double.parse('${json['harga']}'),
      stok: int.parse('${json['stok']}'),
      gambar: _bacaGambar(json),
      tersedia: '${json['is_available']}' == '1' || json['is_available'] == true,
      namaKategori: json['nama_kategori'] ?? '',
    );
  }

  /// Backend mengirim gambar dalam dua bentuk:
  /// - `gambar_url` : URL lengkap sesuai host yang dipakai client (diutamakan)
  /// - `gambar`     : path relatif, contoh `/uploads/produk-123.jpg`
  /// Memakai `gambar_url` lebih aman karena otomatis menyesuaikan localhost
  /// (web), 10.0.2.2 (emulator), atau IP LAN (HP fisik).
  static String? _bacaGambar(Map<String, dynamic> json) {
    return _teks(json['gambar_url']) ?? _teks(json['gambar']);
  }

  static String? _teks(dynamic nilai) {
    final teks = '${nilai ?? ''}'.trim();
    return teks.isEmpty ? null : teks;
  }

  Map<String, dynamic> toJson() {
    return {
      'id_product': id,
      'id_category': idCategory,
      'nama_produk': nama,
      'deskripsi': deskripsi,
      'harga': harga,
      'stok': stok,
      'gambar': gambar,
      'is_available': tersedia ? 1 : 0,
      'nama_kategori': namaKategori,
    };
  }
}
