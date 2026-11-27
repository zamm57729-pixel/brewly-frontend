import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:brewly_app/config/api_config.dart';
import 'package:brewly_app/models/product.dart';
import 'package:brewly_app/screens/login_screen.dart';
import 'package:brewly_app/services/api_service.dart';
import 'package:brewly_app/utils/format.dart';

void main() {
  testWidgets('Halaman login tampil dengan field email dan password',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Brewly'), findsOneWidget);
    expect(find.text('Masuk'), findsWidgets);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  test('Format rupiah memakai titik ribuan', () {
    expect(rupiah(24000), contains('24.000'));
    expect(labelPembayaran('qris'), 'QRIS');
    expect(labelStatus('pending'), 'Menunggu');
  });

  group('URL gambar produk', () {
    const lengkap = 'http://10.0.2.2:5000/uploads/produk-1.jpg';

    test('memakai gambar_url dari backend apa adanya', () {
      expect(
        ApiConfig.urlGambar('/uploads/produk-1.jpg', urlLengkap: lengkap),
        lengkap,
      );
    });

    test('path relatif digabung tanpa garis miring ganda', () {
      expect(
        ApiConfig.urlGambar('/uploads/produk-1.jpg'),
        '${ApiConfig.baseUrl}/uploads/produk-1.jpg',
      );
      expect(
        ApiConfig.urlGambar('uploads/produk-1.jpg'),
        '${ApiConfig.baseUrl}/uploads/produk-1.jpg',
      );
    });

    test('gambar kosong menghasilkan null', () {
      expect(ApiConfig.urlGambar(null), isNull);
      expect(ApiConfig.urlGambar('   '), isNull);
      expect(ApiConfig.urlGambar('', urlLengkap: ''), isNull);
    });
  });

  test('Product membaca gambar_url lebih dulu daripada gambar', () {
    final produk = Product.fromJson({
      'id_product': 1,
      'id_category': 1,
      'nama_produk': 'Americano',
      'harga': '15000.00',
      'stok': 10,
      'gambar': '/uploads/produk-1.jpg',
      'gambar_url': 'http://localhost:5000/uploads/produk-1.jpg',
      'is_available': 1,
      'nama_kategori': 'Coffee',
    });

    expect(produk.gambar, 'http://localhost:5000/uploads/produk-1.jpg');
  });

  group('Upload gambar ke backend', () {
    test('gambar tanpa ekstensi diberi ekstensi yang benar', () {
      expect(namaFileGambar('kopi', null), 'kopi.jpeg');
    });

    test('tidak mengirim application/octet-stream', () {
      expect(mediaTypeGambar('kopi.jpg', null).toString(), 'image/jpeg');
      expect(mediaTypeGambar('kopi.png', null).toString(), 'image/png');
    });

    test('mimeType dari image_picker dipertahankan', () {
      final nama = namaFileGambar('screenshot.png', 'image/png');
      expect(nama, 'screenshot.png');
      expect(mediaTypeGambar(nama, 'image/png').toString(), 'image/png');
    });
  });

  test('Product dengan gambar kosong menjadi null', () {
    final produk = Product.fromJson({
      'id_product': 1,
      'id_category': 1,
      'nama_produk': 'Americano',
      'harga': '15000.00',
      'stok': 10,
      'gambar': null,
      'gambar_url': null,
      'is_available': 1,
      'nama_kategori': 'Coffee',
    });

    expect(produk.gambar, isNull);
  });
}
