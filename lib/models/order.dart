// =============================================================================
// File: lib/models/order.dart
// Fungsi: Model data untuk merepresentasikan satu transaksi pesanan lengkap,
//         termasuk waktu transaksi, mode pesanan, nomor meja (jika ada),
//         rincian perhitungan diskon/pajak/total, dan daftar [OrderItem].
// =============================================================================

import 'order_item.dart';

/// Kelas model untuk tabel `orders` di database lokal SQLite.
class Order {
  /// ID unik pesanan (auto-increment di SQLite).
  final int? id;

  /// Waktu transaksi saat pesanan disimpan.
  final DateTime waktuTransaksi;

  /// Mode pesanan: `'Take Away'` atau `'Pesanan Meja'`.
  final String modePesanan;

  /// Nama customer/pelanggan pemesan (wajib untuk semua mode pesanan).
  final String? namaCustomer;

  /// Nomor meja pelanggan (terisi jika `modePesanan == 'Pesanan Meja'`).
  final String? nomorMeja;

  /// Total harga seluruh item sebelum diskon.
  final int subtotalAwal;

  /// Total potongan dari promo Beli 2 Gratis 1.
  final int diskonB2G1;

  /// Total potongan dari promo Happy Hour (20% khusus Minuman).
  final int diskonHappyHour;

  /// Nilai subtotal setelah dikurangi seluruh diskon.
  final int subtotalSetelahDiskon;

  /// Nilai pajak 10% yang sudah dibulatkan ke Rupiah terdekat.
  final int pajak;

  /// Total akhir yang harus dibayar (subtotalSetelahDiskon + pajak).
  final int total;

  /// Metode pembayaran yang digunakan: `'Cash'` atau `'QRIS'`.
  final String metodePembayaran;

  /// Nominal uang tunai yang dibayarkan customer (khusus metode `'Cash'`).
  final int? uangBayar;

  /// Nominal uang kembalian (khusus metode `'Cash'`: uangBayar - total).
  final int? kembalian;

  /// Daftar detail item menu yang termasuk dalam pesanan ini.
  final List<OrderItem> items;

  /// Konstruktor utama untuk membuat instance [Order].
  const Order({
    this.id,
    required this.waktuTransaksi,
    required this.modePesanan,
    this.namaCustomer,
    this.nomorMeja,
    required this.subtotalAwal,
    required this.diskonB2G1,
    required this.diskonHappyHour,
    required this.subtotalSetelahDiskon,
    required this.pajak,
    required this.total,
    this.metodePembayaran = 'Cash',
    this.uangBayar,
    this.kembalian,
    this.items = const [],
  });

  /// Membuat salinan [Order] dengan beberapa atribut yang diperbarui.
  Order copyWith({
    int? id,
    DateTime? waktuTransaksi,
    String? modePesanan,
    String? namaCustomer,
    String? nomorMeja,
    int? subtotalAwal,
    int? diskonB2G1,
    int? diskonHappyHour,
    int? subtotalSetelahDiskon,
    int? pajak,
    int? total,
    String? metodePembayaran,
    int? uangBayar,
    int? kembalian,
    List<OrderItem>? items,
  }) {
    return Order(
      id: id ?? this.id,
      waktuTransaksi: waktuTransaksi ?? this.waktuTransaksi,
      modePesanan: modePesanan ?? this.modePesanan,
      namaCustomer: namaCustomer ?? this.namaCustomer,
      nomorMeja: nomorMeja ?? this.nomorMeja,
      subtotalAwal: subtotalAwal ?? this.subtotalAwal,
      diskonB2G1: diskonB2G1 ?? this.diskonB2G1,
      diskonHappyHour: diskonHappyHour ?? this.diskonHappyHour,
      subtotalSetelahDiskon:
          subtotalSetelahDiskon ?? this.subtotalSetelahDiskon,
      pajak: pajak ?? this.pajak,
      total: total ?? this.total,
      metodePembayaran: metodePembayaran ?? this.metodePembayaran,
      uangBayar: uangBayar ?? this.uangBayar,
      kembalian: kembalian ?? this.kembalian,
      items: items ?? this.items,
    );
  }

  /// Mengonversi [Order] menjadi [Map] untuk disimpan ke tabel `orders` SQLite.
  /// Field `items` disimpan terpisah di tabel `order_items`.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'waktu_transaksi': waktuTransaksi.toIso8601String(),
      'mode_pesanan': modePesanan,
      'nama_customer': namaCustomer,
      'nomor_meja': nomorMeja,
      'subtotal_awal': subtotalAwal,
      'diskon_b2g1': diskonB2G1,
      'diskon_happy_hour': diskonHappyHour,
      'subtotal_setelah_diskon': subtotalSetelahDiskon,
      'pajak': pajak,
      'total': total,
      'metode_pembayaran': metodePembayaran,
      'uang_bayar': uangBayar,
      'kembalian': kembalian,
    };
  }

  /// Membangun [Order] dari [Map] hasil query database SQLite.
  /// Parameter opsional [items] dapat diisi dari hasil query tabel `order_items`.
  factory Order.fromMap(Map<String, dynamic> map, {List<OrderItem>? items}) {
    return Order(
      id: map['id'] as int?,
      waktuTransaksi: DateTime.parse(map['waktu_transaksi'] as String),
      modePesanan: map['mode_pesanan'] as String,
      namaCustomer: map['nama_customer'] as String?,
      nomorMeja: map['nomor_meja'] as String?,
      subtotalAwal: (map['subtotal_awal'] as num).toInt(),
      diskonB2G1: (map['diskon_b2g1'] as num).toInt(),
      diskonHappyHour: (map['diskon_happy_hour'] as num).toInt(),
      subtotalSetelahDiskon: (map['subtotal_setelah_diskon'] as num).toInt(),
      pajak: (map['pajak'] as num).toInt(),
      total: (map['total'] as num).toInt(),
      metodePembayaran: (map['metode_pembayaran'] as String?) ?? 'Cash',
      uangBayar: (map['uang_bayar'] as num?)?.toInt(),
      kembalian: (map['kembalian'] as num?)?.toInt(),
      items: items ?? const [],
    );
  }

  /// Mengonversi [Order] beserta daftar itemnya menjadi [Map] berformat JSON.
  Map<String, dynamic> toJson() => {
        'id': id,
        'waktuTransaksi': waktuTransaksi.toIso8601String(),
        'modePesanan': modePesanan,
        'namaCustomer': namaCustomer,
        'nomorMeja': nomorMeja,
        'subtotalAwal': subtotalAwal,
        'diskonB2G1': diskonB2G1,
        'diskonHappyHour': diskonHappyHour,
        'subtotalSetelahDiskon': subtotalSetelahDiskon,
        'pajak': pajak,
        'total': total,
        'metodePembayaran': metodePembayaran,
        'uangBayar': uangBayar,
        'kembalian': kembalian,
        'items': items.map((e) => e.toJson()).toList(),
      };

  /// Membangun [Order] beserta daftar itemnya dari data JSON.
  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as int?,
        waktuTransaksi: DateTime.parse(json['waktuTransaksi'] as String),
        modePesanan: json['modePesanan'] as String,
        namaCustomer: json['namaCustomer'] as String?,
        nomorMeja: json['nomorMeja'] as String?,
        subtotalAwal: (json['subtotalAwal'] as num).toInt(),
        diskonB2G1: (json['diskonB2G1'] as num).toInt(),
        diskonHappyHour: (json['diskonHappyHour'] as num).toInt(),
        subtotalSetelahDiskon: (json['subtotalSetelahDiskon'] as num).toInt(),
        pajak: (json['pajak'] as num).toInt(),
        total: (json['total'] as num).toInt(),
        metodePembayaran: (json['metodePembayaran'] as String?) ?? 'Cash',
        uangBayar: (json['uangBayar'] as num?)?.toInt(),
        kembalian: (json['kembalian'] as num?)?.toInt(),
        items: (json['items'] as List<dynamic>?)
                ?.map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}
