import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../widgets/common.dart';

class AdminProductFormScreen extends StatefulWidget {
  final Product? produk;

  const AdminProductFormScreen({super.key, this.produk});

  @override
  State<AdminProductFormScreen> createState() => _AdminProductFormScreenState();
}

class _AdminProductFormScreenState extends State<AdminProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _harga = TextEditingController();
  final _stok = TextEditingController();
  final _deskripsi = TextEditingController();

  List<Category> _kategori = [];
  int? _idKategori;
  bool _tersedia = true;
  bool _memuat = true;
  bool _menyimpan = false;
  String? _error;

  Uint8List? _gambarBytes;
  String? _gambarNama;
  String? _gambarMime;

  bool get _modeUbah => widget.produk != null;

  @override
  void initState() {
    super.initState();

    final produk = widget.produk;
    if (produk != null) {
      _nama.text = produk.nama;
      _harga.text = produk.harga.toStringAsFixed(0);
      _stok.text = '${produk.stok}';
      _deskripsi.text = produk.deskripsi ?? '';
      _tersedia = produk.tersedia;
      _idKategori = produk.idCategory;
    }

    _muatKategori();
  }

  @override
  void dispose() {
    _nama.dispose();
    _harga.dispose();
    _stok.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  Future<void> _muatKategori() async {
    try {
      final kategori = await ApiService.getCategories();

      if (!mounted) return;
      setState(() {
        _kategori = kategori;
        _idKategori ??= kategori.isEmpty ? null : kategori.first.id;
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

  Future<void> _pilihGambar() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 80,
      );

      if (picked == null) return;

      final bytes = await picked.readAsBytes();

      if (!mounted) return;

      if (bytes.length > 2 * 1024 * 1024) {
        tampilkanPesan(context, 'Ukuran gambar maksimal 2 MB', error: true);
        return;
      }

      setState(() {
        _gambarBytes = bytes;
        _gambarNama = picked.name;
        _gambarMime = picked.mimeType;
      });
    } catch (_) {
      if (!mounted) return;
      tampilkanPesan(
        context,
        'Gagal memilih gambar di perangkat ini.',
        error: true,
      );
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_idKategori == null) {
      tampilkanPesan(context, 'Pilih kategori produk dulu', error: true);
      return;
    }

    setState(() => _menyimpan = true);

    try {
      final token = await Session.token();

      if (token == null) {
        if (!mounted) return;
        tampilkanPesan(context, 'Sesi berakhir, silakan login ulang.', error: true);
        return;
      }

      await ApiService.saveProduct(
        token: token,
        id: widget.produk?.id,
        idCategory: _idKategori!,
        nama: _nama.text.trim(),
        deskripsi:
            _deskripsi.text.trim().isEmpty ? null : _deskripsi.text.trim(),
        harga: double.parse(_harga.text.trim()),
        stok: int.parse(_stok.text.trim()),
        tersedia: _tersedia,
        gambarBytes: _gambarBytes,
        gambarNama: _gambarNama,
        gambarMimeType: _gambarMime,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      tampilkanPesan(context, error.message, error: true);
    } catch (_) {
      if (!mounted) return;
      tampilkanPesan(context, 'Gagal menyimpan produk.', error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Produk' : 'Tambah Produk'),
      ),
      body: AppBackground(
        child: _memuat
            ? const LoadingView()
            : _error != null
                ? ErrorView(pesan: _error!, onRetry: _muatKategori)
                : _form(),
      ),
      bottomNavigationBar: _memuat || _error != null
          ? null
          : Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.latte)),
              ),
              child: SafeArea(
                top: false,
                child: ElevatedButton(
                  onPressed: _menyimpan ? null : _simpan,
                  child: _menyimpan
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(_modeUbah ? 'Simpan Perubahan' : 'Tambah Produk'),
                ),
              ),
            ),
    );
  }

  Widget _form() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          _previewGambar(),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nama,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nama produk'),
            validator: (nilai) {
              if ((nilai ?? '').trim().isEmpty) return 'Nama produk wajib diisi';
              return null;
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
            initialValue: _idKategori,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: _kategori
                .map(
                  (kategori) => DropdownMenuItem<int>(
                    value: kategori.id,
                    child: Text(kategori.nama),
                  ),
                )
                .toList(),
            onChanged: (nilai) => setState(() => _idKategori = nilai),
            validator: (nilai) =>
                nilai == null ? 'Kategori wajib dipilih' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _harga,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Harga',
              prefixText: 'Rp ',
            ),
            validator: (nilai) {
              final harga = double.tryParse((nilai ?? '').trim());
              if (harga == null) return 'Harga wajib berupa angka';
              if (harga < 0) return 'Harga tidak boleh negatif';
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _stok,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Stok'),
            validator: (nilai) {
              final stok = int.tryParse((nilai ?? '').trim());
              if (stok == null) return 'Stok wajib berupa angka';
              if (stok < 0) return 'Stok tidak boleh negatif';
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _deskripsi,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Deskripsi (opsional)',
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            value: _tersedia,
            onChanged: (nilai) => setState(() => _tersedia = nilai),
            title: const Text(
              'Produk tersedia',
              style: TextStyle(fontSize: 13.5, color: AppColors.darkCoffee),
            ),
            subtitle: const Text(
              'Jika dimatikan, produk tidak bisa dipesan.',
              style: TextStyle(fontSize: 11.5, color: AppColors.textGrey),
            ),
            contentPadding: EdgeInsets.zero,
            activeThumbColor: AppColors.coffee,
          ),
        ],
      ),
    );
  }

  Widget _previewGambar() {
    Widget gambar;

    if (_gambarBytes != null) {
      gambar = ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.memory(
          _gambarBytes!,
          height: 170,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    } else {
      gambar = ProductImage(
        gambar: widget.produk?.gambar,
        height: 170,
        width: double.infinity,
        radius: 16,
      );
    }

    return Column(
      children: [
        gambar,
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _pilihGambar,
          icon: const Icon(Icons.image_outlined, size: 18),
          label: Text(
            _gambarBytes == null ? 'Pilih Gambar (opsional)' : 'Ganti Gambar',
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.coffee,
            side: const BorderSide(color: AppColors.coffee),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        if (_modeUbah && _gambarBytes == null)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Gambar lama tetap dipakai jika tidak memilih gambar baru.',
              style: TextStyle(fontSize: 11, color: AppColors.textGrey),
            ),
          ),
      ],
    );
  }
}
