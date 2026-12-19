// =============================================================================
// File: lib/screens/menu_management_screen.dart
// Fungsi: Layar Manajemen Menu (CRUD). Memungkinkan pengguna untuk melihat
//         daftar seluruh menu, menambah menu baru, mengubah data menu, serta
//         menghapus menu dengan dialog konfirmasi dan validasi form input.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/menu_item.dart';
import '../providers/menu_provider.dart';
import '../utils/formatters.dart';
import '../widgets/state_views.dart';

/// Layar pengelolaan data katalog menu kafe (Create, Read, Update, Delete).
class MenuManagementScreen extends StatelessWidget {
  const MenuManagementScreen({super.key});

  /// Menampilkan dialog form tambah menu baru (jika [existing] null) atau edit menu.
  Future<void> _showMenuForm(BuildContext context, {MenuItem? existing}) async {
    final formKey = GlobalKey<FormState>();
    final namaController = TextEditingController(text: existing?.nama ?? '');
    final hargaController = TextEditingController(
      text: existing != null ? existing.harga.toString() : '',
    );
    final fotoController = TextEditingController(text: existing?.fotoUrl ?? '');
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
                  // Input URL foto opsional.
                  TextFormField(
                    controller: fotoController,
                    decoration: const InputDecoration(
                      labelText: 'URL Foto (Opsional)',
                      border: OutlineInputBorder(),
                    ),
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
                  fotoUrl: fotoController.text.trim().isEmpty
                      ? null
                      : fotoController.text.trim(),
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

    final items = menuProvider.allItems;
    if (items.isEmpty) {
      return EmptyStateView(
        icon: Icons.restaurant_menu,
        title: 'Belum Ada Menu',
        subtitle: 'Tambahkan menu makanan atau minuman pertama Anda.',
        action: FilledButton.icon(
          onPressed: () => _showMenuForm(context),
          icon: const Icon(Icons.add),
          label: const Text('Tambah Menu'),
        ),
      );
    }

    // Daftar kartu menu dengan tombol Edit dan Hapus di sisi kanan.
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = items[index];
        final isMinuman = item.kategori.toLowerCase() == 'minuman';
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              child: Icon(isMinuman ? Icons.local_cafe : Icons.restaurant),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    item.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold),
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
                  onPressed: () => _showMenuForm(context, existing: item),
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
    );
  }
}
