double _toDouble(dynamic value) => double.parse('${value ?? 0}');

String? _teks(dynamic value) {
  final teks = '${value ?? ''}'.trim();
  return teks.isEmpty ? null : teks;
}

class OrderItem {
  final int id;
  final int idProduct;
  final String namaProduk;
  final int jumlah;
  final double hargaSatuan;
  final double subtotal;
  final String? gambar;

  const OrderItem({
    required this.id,
    required this.idProduct,
    required this.namaProduk,
    required this.jumlah,
    required this.hargaSatuan,
    required this.subtotal,
    this.gambar,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id_detail'] ?? 0,
      idProduct: json['id_product'],
      namaProduk: json['nama_produk'] ?? '',
      jumlah: int.parse('${json['jumlah']}'),
      hargaSatuan: _toDouble(json['harga_satuan']),
      subtotal: _toDouble(json['subtotal']),
      // `gambar_url` adalah URL lengkap dari backend; `gambar` path relatif.
      gambar: _teks(json['gambar_url']) ?? _teks(json['gambar']),
    );
  }
}

class Order {
  final int id;
  final int idUser;
  final String orderNumber;
  final String? customerName;
  final double totalHarga;
  final String paymentMethod;
  final String status;
  final String? catatan;
  final DateTime createdAt;
  final String namaUser;
  final String rolePembuat;
  final List<OrderItem> items;

  const Order({
    required this.id,
    this.idUser = 0,
    required this.orderNumber,
    this.customerName,
    required this.totalHarga,
    required this.paymentMethod,
    required this.status,
    this.catatan,
    required this.createdAt,
    required this.namaUser,
    this.rolePembuat = '',
    required this.items,
  });

  bool get lunas => status == 'paid';
  bool get menunggu => status == 'pending';

  factory Order.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>? ?? [];

    return Order(
      id: json['id_order'],
      idUser: json['id_user'] ?? 0,
      orderNumber: json['order_number'] ?? '',
      customerName: json['customer_name'],
      totalHarga: _toDouble(json['total_harga']),
      paymentMethod: json['payment_method'] ?? 'cash',
      status: json['status'] ?? 'pending',
      catatan: json['catatan'],
      createdAt: json['created_at'] != null
          ? DateTime.parse('${json['created_at']}')
          : DateTime.now(),
      namaUser: json['nama_user'] ?? '',
      rolePembuat: json['role_pembuat'] ?? '',
      items: itemsJson
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
