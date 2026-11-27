import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/api_service.dart';
import '../services/session.dart';
import '../utils/app_theme.dart';
import '../widgets/common.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  List<Category> _kategori = [];
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      final kategori = await ApiService.getCategories();

      if (!mounted) return;
      setState(() {
        _kategori = kategori;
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

  Future<void> _formKategori({Category? kategori}) async {
    final nama = TextEditingController(text: kategori?.nama ?? '');
    final deskripsi = TextEditingController(text: kategori?.deskripsi ?? '');

    final hasil = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(kategori == null ? 'Tambah Kategori' : 'Ubah Kategori'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nama,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama kategori',
                  hintText: 'Contoh: Tea',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: deskripsi,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                if (nama.text.trim().isEmpty) return;
                Navigator.of(dialogContext).pop({
                  'nama': nama.text.trim(),
                  'deskripsi': deskripsi.text.trim(),
                });
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    nama.dispose();
    deskripsi.dispose();

    if (hasil == null || !mounted) return;

    try {
      final token = await Session.token();
      if (!mounted) return;

      if (token == null) {
        tampilkanPesan(context, 'Sesi berakhir, silakan login ulang.', error: true);
        return;
      }

      final deskripsiBaru =
          hasil['deskripsi']!.isEmpty ? null : hasil['deskripsi'];

      if (kategori == null) {
        await ApiService.createCategory(
          token: token,
          nama: hasil['nama']!,
          deskripsi: deskripsiBaru,
        );
      } else {
        await ApiService.updateCategory(
          token: token,
          id: kategori.id,
          nama: hasil['nama']!,
          deskripsi: deskripsiBaru,
        );
      }

      if (!mounted) return;
      tampilkanPesan(
        context,
        kategori == null ? 'Kategori ditambahkan' : 'Kategori diperbarui',
      );
      await _muat();
    } on ApiException catch (error) {
      if (!mounted) return;
      tampilkanPesan(context, error.message, error: true);
    }
  }

  Future<void> _hapus(Category kategori) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Hapus kategori?'),
          content: Text(
            'Kategori "${kategori.nama}" akan dihapus.',
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Hapus', style: TextStyle(color: AppColors.merah)),
            ),
          ],
        );
      },
    );

    if (setuju != true || !mounted) return;

    try {
      final token = await Session.token();
      if (!mounted) return;

      if (token == null) {
        tampilkanPesan(context, 'Sesi berakhir, silakan login ulang.', error: true);
        return;
      }

      await ApiService.deleteCategory(token: token, id: kategori.id);

      if (!mounted) return;
      tampilkanPesan(context, 'Kategori dihapus');
      await _muat();
    } on ApiException catch (error) {
      if (!mounted) return;
      tampilkanPesan(context, error.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _formKategori(),
        backgroundColor: AppColors.coffee,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: AppBackground(child: _isi()),
    );
  }

  Widget _isi() {
    if (_memuat) return const LoadingView();
    if (_error != null) return ErrorView(pesan: _error!, onRetry: _muat);

    if (_kategori.isEmpty) {
      return const EmptyView(
        icon: Icons.category_outlined,
        judul: 'Belum ada kategori',
        pesan: 'Tambahkan kategori pertama lewat tombol di bawah.',
      );
    }

    return RefreshIndicator(
      color: AppColors.coffee,
      onRefresh: _muat,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
        itemCount: _kategori.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final kategori = _kategori[index];

          return AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.latte,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.category_outlined,
                    size: 20,
                    color: AppColors.coffee,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kategori.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkCoffee,
                        ),
                      ),
                      if (kategori.deskripsi != null &&
                          kategori.deskripsi!.isNotEmpty)
                        Text(
                          kategori.deskripsi!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textGrey,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Ubah',
                  onPressed: () => _formKategori(kategori: kategori),
                  icon: const Icon(Icons.edit_outlined,
                      size: 19, color: AppColors.coffee),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  onPressed: () => _hapus(kategori),
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 19, color: AppColors.merah),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
