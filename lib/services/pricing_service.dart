// =============================================================================
// File: lib/services/pricing_service.dart
// Fungsi: Layanan logika bisnis murni (pure Dart, tanpa import Flutter/widget)
//         untuk menghitung total harga pesanan berdasarkan urutan aturan bisnis:
//         1. Promo Beli 2 Gratis 1 (item berstatus isPromo == true)
//         2. Promo Happy Hour 20% khusus kategori Minuman (15:00 - 17:00)
//         3. Pajak 10% dari subtotal setelah semua diskon (dibulatkan .round())
//         4. Total akhir = subtotalSetelahDiskon + pajak
// =============================================================================

import '../models/cart_item.dart';

/// Objek hasil perhitungan harga yang dikembalikan oleh [PricingService].
class PricingResult {
  /// Total harga seluruh item sebelum diskon.
  final int subtotalAwal;

  /// Total potongan harga dari promo Beli 2 Gratis 1.
  final int diskonB2G1;

  /// Total potongan harga dari promo Happy Hour (20% khusus Minuman).
  final int diskonHappyHour;

  /// Subtotal setelah dikurangi diskon B2G1 dan diskon Happy Hour.
  final int subtotalSetelahDiskon;

  /// Nilai pajak 10% yang sudah dibulatkan ke Rupiah terdekat.
  final int pajak;

  /// Total akhir yang harus dibayar pelanggan.
  final int total;

  /// Status apakah waktu transaksi berada dalam rentang jam Happy Hour.
  final bool isHappyHour;

  /// Konstruktor utama [PricingResult].
  const PricingResult({
    required this.subtotalAwal,
    required this.diskonB2G1,
    required this.diskonHappyHour,
    required this.subtotalSetelahDiskon,
    required this.pajak,
    required this.total,
    required this.isHappyHour,
  });
}

/// Kelas layanan kalkulasi harga pesanan dalam pure Dart.
class PricingService {
  /// Mengecek apakah [waktuTransaksi] berada pada jam Happy Hour (15:00–17:00 inklusif).
  static bool isHappyHourTime(DateTime waktuTransaksi) {
    final totalMinutes = waktuTransaksi.hour * 60 + waktuTransaksi.minute;
    return totalMinutes >= 15 * 60 && totalMinutes <= 17 * 60;
  }

  /// Menghitung rincian pembayaran dari daftar [items] keranjang dan [waktuTransaksi].
  static PricingResult calculate(
    List<CartItem> items,
    DateTime waktuTransaksi,
  ) {
    int subtotalAwal = 0;
    int diskonB2G1 = 0;
    int totalMinumanSetelahB2G1 = 0;

    // -------------------------------------------------------------------------
    // Langkah 1: Hitung subtotal awal & promo Beli 2 Gratis 1 per item.
    // -------------------------------------------------------------------------
    for (final item in items) {
      final itemSubtotal = item.subtotal;
      subtotalAwal += itemSubtotal;

      // Hitung diskon B2G1 jika item bertanda promo dan jumlah >= 3.
      int itemDiskonB2G1 = 0;
      if (item.menuItem.isPromo && item.qty >= 3) {
        final jumlahGratis = item.qty ~/ 3;
        itemDiskonB2G1 = jumlahGratis * item.menuItem.harga;
        diskonB2G1 += itemDiskonB2G1;
      }

      // Akumulasi nilai bersih khusus kategori Minuman setelah diskon B2G1
      // sebagai dasar perhitungan promo Happy Hour.
      if (item.menuItem.kategori.toLowerCase() == 'minuman') {
        totalMinumanSetelahB2G1 += (itemSubtotal - itemDiskonB2G1);
      }
    }

    // -------------------------------------------------------------------------
    // Langkah 2: Hitung diskon Happy Hour (20% khusus Minuman, jam 15:00-17:00).
    // -------------------------------------------------------------------------
    final happyHour = isHappyHourTime(waktuTransaksi);
    final int diskonHappyHour =
        happyHour ? (totalMinumanSetelahB2G1 * 0.20).round() : 0;

    // -------------------------------------------------------------------------
    // Langkah 3 & 4: Hitung subtotal setelah diskon, pajak 10%, dan total akhir.
    // -------------------------------------------------------------------------
    final int subtotalSetelahDiskon =
        subtotalAwal - diskonB2G1 - diskonHappyHour;
    final int pajak = (subtotalSetelahDiskon * 0.10).round();
    final int total = subtotalSetelahDiskon + pajak;

    return PricingResult(
      subtotalAwal: subtotalAwal,
      diskonB2G1: diskonB2G1,
      diskonHappyHour: diskonHappyHour,
      subtotalSetelahDiskon: subtotalSetelahDiskon,
      pajak: pajak,
      total: total,
      isHappyHour: happyHour,
    );
  }
}
