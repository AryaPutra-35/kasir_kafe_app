// =============================================================================
// File: lib/models/menu_item.dart
// Fungsi: Model data untuk merepresentasikan satu item menu kafe (makanan atau
//         minuman), termasuk informasi harga, status promo, dan URL foto.
//         Menyediakan konversi ke/dari Map (SQLite) dan JSON.
// =============================================================================

import 'dart:convert';

/// Kelas model yang menyimpan atribut sebuah menu di katalog kafe.
class MenuItem {
  /// ID unik menu di database (null jika menu baru belum disimpan).
  final int? id;

  /// Nama menu yang ditampilkan ke kasir/pelanggan.
  final String nama;

  /// Kategori menu: `'Makanan'` atau `'Minuman'`.
  final String kategori;

  /// Harga satuan menu dalam Rupiah.
  final int harga;

  /// Penanda apakah menu mengikuti promo Beli 2 Gratis 1.
  final bool isPromo;

  /// URL gambar menu (opsional; fallback ke ikon kategori jika null/kosong).
  final String? fotoUrl;

  /// Konstruktor utama untuk membuat instance [MenuItem].
  const MenuItem({
    this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    this.isPromo = false,
    this.fotoUrl,
  });

  /// Membuat salinan [MenuItem] dengan beberapa field yang dapat diperbarui.
  MenuItem copyWith({
    int? id,
    String? nama,
    String? kategori,
    int? harga,
    bool? isPromo,
    String? fotoUrl,
  }) {
    return MenuItem(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      harga: harga ?? this.harga,
      isPromo: isPromo ?? this.isPromo,
      fotoUrl: fotoUrl ?? this.fotoUrl,
    );
  }

  /// Mengonversi objek [MenuItem] menjadi [Map] untuk disimpan ke SQLite.
  /// Nilai boolean `isPromo` diubah menjadi integer (1 atau 0).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'kategori': kategori,
      'harga': harga,
      'is_promo': isPromo ? 1 : 0,
      'foto_url': fotoUrl,
    };
  }

  /// Membangun objek [MenuItem] dari [Map] hasil query database SQLite.
  factory MenuItem.fromMap(Map<String, dynamic> map) {
    return MenuItem(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      kategori: map['kategori'] as String,
      harga: (map['harga'] as num).toInt(),
      isPromo: (map['is_promo'] == 1 || map['is_promo'] == true),
      fotoUrl: map['foto_url'] as String?,
    );
  }

  /// Mengonversi objek [MenuItem] menjadi [Map] berformat JSON (camelCase).
  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'kategori': kategori,
        'harga': harga,
        'isPromo': isPromo,
        'fotoUrl': fotoUrl,
      };

  /// Membangun objek [MenuItem] dari data JSON (camelCase).
  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as int?,
        nama: json['nama'] as String,
        kategori: json['kategori'] as String,
        harga: (json['harga'] as num).toInt(),
        isPromo: json['isPromo'] as bool? ?? false,
        fotoUrl: json['fotoUrl'] as String?,
      );

  /// Mengembalikan representasi string JSON untuk mempermudah debugging.
  @override
  String toString() => jsonEncode(toJson());
}
