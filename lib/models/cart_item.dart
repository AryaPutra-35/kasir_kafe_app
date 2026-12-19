// =============================================================================
// File: lib/models/cart_item.dart
// Fungsi: Model data untuk merepresentasikan satu baris item di dalam keranjang
//         belanja kasir, yaitu pasangan antara [MenuItem] dan jumlahnya (qty).
// =============================================================================

import 'menu_item.dart';

/// Kelas model yang menyimpan menu yang dipilih beserta kuantitasnya di keranjang.
class CartItem {
  /// Objek menu kafe yang dimasukkan ke keranjang.
  final MenuItem menuItem;

  /// Jumlah porsi/item yang dipesan.
  final int qty;

  /// Konstruktor utama untuk membuat instance [CartItem].
  const CartItem({
    required this.menuItem,
    required this.qty,
  });

  /// Membuat salinan [CartItem] dengan nilai `menuItem` atau `qty` baru.
  CartItem copyWith({
    MenuItem? menuItem,
    int? qty,
  }) {
    return CartItem(
      menuItem: menuItem ?? this.menuItem,
      qty: qty ?? this.qty,
    );
  }

  /// Menghitung subtotal item sebelum diskon (harga satuan × jumlah).
  int get subtotal => menuItem.harga * qty;

  /// Mengonversi [CartItem] ke dalam [Map] (format penyimpanan/serialisasi).
  Map<String, dynamic> toMap() {
    return {
      'menu_item': menuItem.toMap(),
      'qty': qty,
    };
  }

  /// Membangun [CartItem] dari [Map].
  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      menuItem: MenuItem.fromMap(map['menu_item'] as Map<String, dynamic>),
      qty: (map['qty'] as num).toInt(),
    );
  }

  /// Mengonversi [CartItem] ke [Map] berformat JSON.
  Map<String, dynamic> toJson() => {
        'menuItem': menuItem.toJson(),
        'qty': qty,
      };

  /// Membangun [CartItem] dari data JSON.
  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        menuItem: MenuItem.fromJson(json['menuItem'] as Map<String, dynamic>),
        qty: (json['qty'] as num).toInt(),
      );
}
