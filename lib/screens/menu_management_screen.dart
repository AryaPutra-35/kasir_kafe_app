// =============================================================================
// File: lib/screens/menu_management_screen.dart
// Fungsi: Layar Manajemen Menu (CRUD). Memungkinkan pengguna untuk melihat
//         daftar seluruh menu, menambah menu baru, mengubah data menu, serta
//         menghapus menu dengan dialog konfirmasi dan validasi form input.
// =============================================================================

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../models/menu_item.dart';
import '../providers/menu_provider.dart';
import '../utils/formatters.dart';
import '../widgets/state_views.dart';

/// Layar pengelolaan data katalog menu kafe (Create, Read, Update, Delete).
class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  /// Kategori filter aktif pada halaman manajemen menu (`Semua`, `Makanan`, `Minuman`).
  String _selectedCategory = 'Semua';

  /// Memilih gambar dari galeri lalu menyalinnya ke direktori internal aplikasi
  /// agar path gambar tetap permanen saat aplikasi ditutup/dibuka ulang.
  Future<String?> _pickAndSaveImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final appDir = await getApplicationDocumentsDirectory();
    final ext = p.extension(picked.path);
    final fileName = 'menu_${DateTime.now().millisecondsSinceEpoch}$ext';
    final savedFile = await File(picked.path).copy(p.join(appDir.path, fileName));
    return savedFile.path;
  }

  /// Menampilkan dialog form tambah menu baru (jika [existing] null) atau edit menu.
  Future<void> _showMenuForm(BuildContext context, {MenuItem? existing}) async {
    final formKey = GlobalKey<FormState>();
    final namaController = TextEditingController(text: existing?.nama ?? '');
    final hargaController = TextEditingController(
      text: existing != null ? existing.harga.toString() : '',
    );
    String? fotoPath = existing?.fotoUrl;
    String kategori = existing?.kategori ?? 'Makanan';
    bool isPromo = existing?.isPromo ?? false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Tambah Menu' : 'Edit Menu'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Input nama menu (wajib diisi).
                  TextFormField(
                    controller: namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Menu *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama menu wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  // Pilihan kategori: Makanan atau Minuman.
                  DropdownButtonFormField<String>(
                    initialValue: kategori,
                    decoration: const InputDecoration(
                      labelText: 'Kategori *',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Makanan', child: Text('Makanan')),
                      DropdownMenuItem(value: 'Minuman', child: Text('Minuman')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => kategori = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  // Input harga dalam Rupiah (wajib angka bulat > 0).
                  TextFormField(
                    controller: hargaController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga (Rp) *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Harga wajib diisi';
                      }
                      final parsed = int.tryParse(value.trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Harga harus berupa angka lebih dari 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  // Pilihan gambar dari galeri perangkat (opsional) dengan preview.
                  if (fotoPath != null &&
                      fotoPath!.isNotEmpty &&
                      File(fotoPath!).existsSync()) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(fotoPath!),
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final savedPath = await _pickAndSaveImage();
                          if (savedPath != null) {
                            setState(() => fotoPath = savedPath);
                          }
                        },
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Pilih Gambar dari Galeri'),
                      ),
                      if (fotoPath != null && fotoPath!.isNotEmpty)
                        TextButton.icon(
                          onPressed: () => setState(() => fotoPath = null),
                          icon: Icon(
                            Icons.delete_outline,
                            color: Theme.of(ctx).colorScheme.error,
                          ),
                          label: Text(
                            'Hapus Gambar',
                            style: TextStyle(
                              color: Theme.of(ctx).colorScheme.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Switch untuk mengaktifkan promo Beli 2 Gratis 1.
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Promo Beli 2 Gratis 1'),
                    value: isPromo,
                    onChanged: (val) => setState(() => isPromo = val),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            // Tombol batal menutup dialog tanpa menyimpan.
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            // Tombol simpan memvalidasi form lalu memanggil addMenu/updateMenu.
            FilledButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;

                final menu = MenuItem(
                  id: existing?.id,
                  nama: namaController.text.trim(),
                  kategori: kategori,
                  harga: int.parse(hargaController.text.trim()),
                  isPromo: isPromo,
                  fotoUrl: fotoPath,
                );

                final provider = context.read<MenuProvider>();
                if (existing == null) {
                  await provider.addMenu(menu);
                } else {
                  await provider.updateMenu(menu);
                }

                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  /// Menampilkan dialog konfirmasi sebelum menghapus [item] dari database.
  Future<void> _confirmDelete(BuildContext context, MenuItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Menu'),
        content: Text('Yakin ingin menghapus "${item.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && item.id != null && context.mounted) {
      await context.read<MenuProvider>().deleteMenu(item.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = context.watch<MenuProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Menu'),
      ),
      // Tombol melayang untuk membuka form tambah menu baru.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showMenuForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Menu'),
      ),
      body: _buildBody(context, menuProvider),
    );
  }

  /// Membangun isi layar sesuai state loading, error, empty, atau daftar menu.
  Widget _buildBody(BuildContext context, MenuProvider menuProvider) {
    if (menuProvider.isLoading) {
      return const LoadingView(message: 'Memuat daftar menu...');
    }
    if (menuProvider.error != null) {
      return ErrorStateView(
        message: menuProvider.error!,
        onRetry: menuProvider.loadMenus,
      );
    }

    final allItems = menuProvider.allItems;
    // Terapkan filter kategori lokal pada halaman manajemen menu.
    final items = _selectedCategory == 'Semua'
        ? allItems
        : allItems.where((item) => item.kategori == _selectedCategory).toList();

    // Tampilkan bar filter kategori di atas daftar menu.
    return Column(
      children: [
        // Deretan ChoiceChip untuk memilih filter kategori.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: Row(
            children: ['Semua', 'Makanan', 'Minuman'].map((cat) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: _selectedCategory == cat,
                  onSelected: (_) {
                    setState(() => _selectedCategory = cat);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? EmptyStateView(
                  icon: Icons.restaurant_menu,
                  title: allItems.isEmpty
                      ? 'Belum Ada Menu'
                      : 'Menu Tidak Ditemukan',
                  subtitle: allItems.isEmpty
                      ? 'Tambahkan menu makanan atau minuman pertama Anda.'
                      : 'Belum ada menu pada kategori $_selectedCategory.',
                  action: allItems.isEmpty
                      ? FilledButton.icon(
                          onPressed: () => _showMenuForm(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah Menu'),
                        )
                      : null,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isMinuman = item.kategori.toLowerCase() == 'minuman';
                    final hasLocalImage = item.fotoUrl != null &&
                        item.fotoUrl!.trim().isNotEmpty &&
                        File(item.fotoUrl!.trim()).existsSync();
                    return Card(
                      child: ListTile(
                        leading: hasLocalImage
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.file(
                                  File(item.fotoUrl!.trim()),
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => CircleAvatar(
                                    child: Icon(
                                      isMinuman
                                          ? Icons.local_cafe
                                          : Icons.restaurant,
                                    ),
                                  ),
                                ),
                              )
                            : CircleAvatar(
                                child: Icon(
                                  isMinuman
                                      ? Icons.local_cafe
                                      : Icons.restaurant,
                                ),
                              ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            // Tampilkan badge B2G1 jika item sedang promo.
                            if (item.isPromo)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.deepOrange,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'B2G1',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Text(
                          '${item.kategori} • ${AppFormatters.rupiah(item.harga)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () =>
                                  _showMenuForm(context, existing: item),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              onPressed: () => _confirmDelete(context, item),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
