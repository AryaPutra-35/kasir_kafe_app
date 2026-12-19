// =============================================================================
// File: lib/providers/cart_provider.dart
// Fungsi: State management (Provider) untuk keranjang belanja kasir, mode
//         pesanan (`Take Away` / `Pesanan Meja`), nomor meja, simulasi jam
//         transaksi (untuk demo Happy Hour), dan perhitungan harga real-time
//         menggunakan [PricingService].
// =============================================================================

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/menu_item.dart';
import '../services/pricing_service.dart';

/// Provider yang menyimpan state sementara transaksi sebelum disimpan ke database.
class CartProvider extends ChangeNotifier {
  /// Daftar item yang sedang berada di keranjang belanja.
  final List<CartItem> _items = [];

  /// Mode pesanan aktif: `'Take Away'` atau `'Pesanan Meja'`.
  String _modePesanan = 'Take Away';

  /// Nama customer/pelanggan pemesan (wajib untuk semua mode pesanan).
  String _namaCustomer = '';

  /// Nomor meja jika mode pesanan adalah `'Pesanan Meja'`.
  String _nomorMeja = '';

  /// Jam simulasi opsional untuk menguji promo Happy Hour (15:00 - 17:00).
  /// Jika null, aplikasi akan memakai waktu perangkat saat ini.
  DateTime? _simulatedTime;

  // --- Getter publik untuk dibaca oleh UI ---
  List<CartItem> get items => List.unmodifiable(_items);
  String get modePesanan => _modePesanan;
  String get namaCustomer => _namaCustomer;
  String get nomorMeja => _nomorMeja;
  DateTime? get simulatedTime => _simulatedTime;

  /// Waktu efektif transaksi (prioritaskan jam simulasi jika diatur).
  DateTime get effectiveTime => _simulatedTime ?? DateTime.now();

  /// Bernilai true jika keranjang belum berisi item apa pun.
  bool get isEmpty => _items.isEmpty;

  /// Total akumulasi jumlah seluruh item di keranjang.
  int get totalQty => _items.fold(0, (sum, item) => sum + item.qty);

  /// Hasil perhitungan harga real-time berdasarkan isi keranjang dan waktu efektif.
  PricingResult get pricing => PricingService.calculate(_items, effectiveTime);

  // ===========================================================================
  // PENGATURAN MODE PESANAN & SIMULASI WAKTU
  // ===========================================================================

  /// Mengubah mode pesanan. Jika bukan `Pesanan Meja`, nomor meja dikosongkan.
  void setModePesanan(String mode) {
    _modePesanan = mode;
    if (mode != 'Pesanan Meja') {
      _nomorMeja = '';
    }
    notifyListeners();
  }

  /// Memperbarui nilai nama customer yang diketik pengguna.
  void setNamaCustomer(String value) {
    _namaCustomer = value;
    notifyListeners();
  }

  /// Memperbarui nilai nomor meja yang diketik pengguna.
  void setNomorMeja(String value) {
    _nomorMeja = value;
    notifyListeners();
  }

  /// Mengatur jam transaksi simulasi (kirim null untuk kembali ke waktu perangkat).
  void setSimulatedTime(DateTime? time) {
    _simulatedTime = time;
    notifyListeners();
  }

  // ===========================================================================
  // MANIPULASI ITEM KERANJANG
  // ===========================================================================

  /// Menambahkan [menuItem] ke keranjang, atau menaikkan qty jika sudah ada.
  void addItem(MenuItem menuItem) {
    final index = _items.indexWhere((e) => e.menuItem.id == menuItem.id);
    if (index != -1) {
      _items[index] = _items[index].copyWith(qty: _items[index].qty + 1);
    } else {
      _items.add(CartItem(menuItem: menuItem, qty: 1));
    }
    notifyListeners();
  }

  /// Menambah jumlah (`qty + 1`) item berdasarkan [menuItemId].
  void incrementQty(int menuItemId) {
    final index = _items.indexWhere((e) => e.menuItem.id == menuItemId);
    if (index != -1) {
      _items[index] = _items[index].copyWith(qty: _items[index].qty + 1);
      notifyListeners();
    }
  }

  /// Mengurangi jumlah (`qty - 1`), atau menghapus item jika qty sudah 1.
  void decrementQty(int menuItemId) {
    final index = _items.indexWhere((e) => e.menuItem.id == menuItemId);
    if (index != -1) {
      if (_items[index].qty > 1) {
        _items[index] = _items[index].copyWith(qty: _items[index].qty - 1);
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  /// Menghapus seluruh porsi item tertentu dari keranjang.
  void removeItem(int menuItemId) {
    _items.removeWhere((e) => e.menuItem.id == menuItemId);
    notifyListeners();
  }

  /// Mengosongkan semua item di keranjang serta mereset nama customer dan nomor meja.
  void clearCart() {
    _items.clear();
    _namaCustomer = '';
    _nomorMeja = '';
    notifyListeners();
  }
}
