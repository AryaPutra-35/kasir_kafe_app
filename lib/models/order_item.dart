// =============================================================================
// File: lib/models/order_item.dart
// Fungsi: Model data untuk merepresentasikan detail satu item menu di dalam
//         sebuah transaksi/pesanan yang sudah disimpan ke database SQLite.
//         Menyimpan snapshot nama dan harga saat transaksi berlangsung.
// =============================================================================

/// Kelas model untuk tabel `order_items` di database lokal.
class OrderItem {
  /// ID unik baris item pesanan (auto-increment di SQLite).
  final int? id;

  /// ID relasi (foreign key) ke pesanan induk pada tabel `orders`.
  final int? orderId;

  /// ID menu asli pada tabel `menu_items`.
  final int menuItemId;

  /// Nama menu saat transaksi terjadi (snapshot agar tetap konsisten jika menu diubah).
  final String namaMenu;

  /// Kategori menu (`'Makanan'` atau `'Minuman'`).
  final String kategori;

  /// Harga satuan menu saat transaksi terjadi.
  final int hargaSatuan;

  /// Jumlah porsi yang dibeli.
  final int qty;

  /// Penanda apakah menu berstatus promo Beli 2 Gratis 1 saat transaksi.
  final bool isPromo;

  /// Konstruktor utama untuk membuat instance [OrderItem].
  const OrderItem({
    this.id,
    this.orderId,
    required this.menuItemId,
    required this.namaMenu,
    required this.kategori,
    required this.hargaSatuan,
    required this.qty,
    this.isPromo = false,
  });

  /// Menghitung subtotal harga item sebelum diskon.
  int get subtotal => hargaSatuan * qty;

  /// Mengonversi [OrderItem] menjadi [Map] untuk disimpan ke SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'menu_item_id': menuItemId,
      'nama_menu': namaMenu,
      'kategori': kategori,
      'harga_satuan': hargaSatuan,
      'qty': qty,
      'is_promo': isPromo ? 1 : 0,
    };
  }

  /// Membangun [OrderItem] dari [Map] hasil query database SQLite.
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'] as int?,
      orderId: map['order_id'] as int?,
      menuItemId: (map['menu_item_id'] as num).toInt(),
      namaMenu: map['nama_menu'] as String,
      kategori: map['kategori'] as String,
      hargaSatuan: (map['harga_satuan'] as num).toInt(),
      qty: (map['qty'] as num).toInt(),
      isPromo: (map['is_promo'] == 1 || map['is_promo'] == true),
    );
  }

  /// Mengonversi [OrderItem] menjadi [Map] berformat JSON (camelCase).
  Map<String, dynamic> toJson() => {
        'id': id,
        'orderId': orderId,
        'menuItemId': menuItemId,
        'namaMenu': namaMenu,
        'kategori': kategori,
        'hargaSatuan': hargaSatuan,
        'qty': qty,
        'isPromo': isPromo,
      };

  /// Membangun [OrderItem] dari data JSON (camelCase).
  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        id: json['id'] as int?,
        orderId: json['orderId'] as int?,
        menuItemId: (json['menuItemId'] as num).toInt(),
        namaMenu: json['namaMenu'] as String,
        kategori: json['kategori'] as String,
        hargaSatuan: (json['hargaSatuan'] as num).toInt(),
        qty: (json['qty'] as num).toInt(),
        isPromo: json['isPromo'] as bool? ?? false,
      );
}
