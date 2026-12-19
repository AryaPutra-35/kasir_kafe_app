// =============================================================================
// File: lib/providers/menu_provider.dart
// Fungsi: State management (Provider) untuk katalog menu kafe. Mengelola
//         daftar menu, filter kategori (`Semua`, `Makanan`, `Minuman`), status
//         loading/error, serta aksi CRUD (tambah, ubah, hapus) ke SQLite.
// =============================================================================

import 'package:flutter/foundation.dart';

import '../models/menu_item.dart';
import '../services/database_service.dart';

/// Provider yang mengelola state daftar menu dan sinkronisasi dengan [DatabaseService].
class MenuProvider extends ChangeNotifier {
  /// Instance layanan database lokal SQLite.
  final DatabaseService _db = DatabaseService.instance;

  /// Seluruh data menu yang dimuat dari database.
  List<MenuItem> _items = [];

  /// Kategori filter aktif saat ini di layar kasir.
  String _selectedCategory = 'Semua';

  /// Penanda proses pengambilan data menu sedang berlangsung.
  bool _isLoading = false;

  /// Pesan error terakhir jika operasi database gagal.
  String? _error;

  // --- Getter publik untuk dibaca oleh UI ---
  List<MenuItem> get allItems => _items;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Mengembalikan daftar menu yang sudah difilter sesuai [_selectedCategory].
  List<MenuItem> get filteredItems {
    if (_selectedCategory == 'Semua') {
      return _items;
    }
    return _items
        .where((item) => item.kategori == _selectedCategory)
        .toList();
  }

  /// Mengubah filter kategori aktif lalu memberi tahu UI untuk rebuild.
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // ===========================================================================
  // OPERASI DATA MENU (READ / CREATE / UPDATE / DELETE)
  // ===========================================================================

  /// Memuat seluruh data menu dari SQLite dan memperbarui status loading/error.
  Future<void> loadMenus() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _db.getMenuItems();
    } catch (e) {
      _error = 'Gagal memuat data menu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menambahkan menu baru ke database, memasukkan ke list memori, lalu mengurutkan.
  Future<void> addMenu(MenuItem item) async {
    try {
      final created = await _db.insertMenuItem(item);
      _items.add(created);
      _items.sort((a, b) {
        final catCmp = a.kategori.compareTo(b.kategori);
        return catCmp != 0 ? catCmp : a.nama.compareTo(b.nama);
      });
      notifyListeners();
    } catch (e) {
      _error = 'Gagal menambah menu: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Memperbarui data menu di database dan di list memori, lalu mengurutkan ulang.
  Future<void> updateMenu(MenuItem item) async {
    try {
      await _db.updateMenuItem(item);
      final index = _items.indexWhere((e) => e.id == item.id);
      if (index != -1) {
        _items[index] = item;
        _items.sort((a, b) {
          final catCmp = a.kategori.compareTo(b.kategori);
          return catCmp != 0 ? catCmp : a.nama.compareTo(b.nama);
        });
        notifyListeners();
      }
    } catch (e) {
      _error = 'Gagal memperbarui menu: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Menghapus menu dari database dan menghapusnya dari list memori.
  Future<void> deleteMenu(int id) async {
    try {
      await _db.deleteMenuItem(id);
      _items.removeWhere((e) => e.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Gagal menghapus menu: $e';
      notifyListeners();
      rethrow;
    }
  }
}
