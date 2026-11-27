class Category {
  final int id;
  final String nama;
  final String? deskripsi;

  const Category({
    required this.id,
    required this.nama,
    this.deskripsi,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id_category'],
      nama: json['nama_kategori'] ?? '',
      deskripsi: json['deskripsi'],
    );
  }
}
