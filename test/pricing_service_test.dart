// =============================================================================
// File: test/pricing_service_test.dart
// Fungsi: Kumpulan unit test untuk memverifikasi logika perhitungan harga pada
//         [PricingService], meliputi promo Beli 2 Gratis 1 (B2G1), promo Happy
//         Hour (20% khusus Minuman pukul 15:00-17:00), pajak 10%, dan total akhir.
// =============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_kafe_app/models/cart_item.dart';
import 'package:kasir_kafe_app/models/menu_item.dart';
import 'package:kasir_kafe_app/services/pricing_service.dart';

/// Titik masuk eksekusi seluruh skenario unit test.
void main() {
  // Mengelompokkan seluruh pengujian yang berkaitan dengan kelas PricingService.
  group('PricingService', () {
    // -------------------------------------------------------------------------
    // Test 1: Menguji promo Beli 2 Gratis 1 di luar jam Happy Hour.
    // Ekspektasi: 3 x Rp20.000 = Rp60.000 -> gratis 1 (Rp20.000) -> Rp40.000
    //             -> pajak 10% (Rp4.000) -> Total = Rp44.000.
    // -------------------------------------------------------------------------
    test(
      'Test 1: 3 porsi item promo Rp20.000 di luar jam happy hour (10.00) -> subtotal 40.000, total 44.000',
      () {
        // Arrange: siapkan data menu makanan promo, keranjang, dan waktu transaksi.
        final item = const MenuItem(
          id: 1,
          nama: 'French Fries',
          kategori: 'Makanan',
          harga: 20000,
          isPromo: true,
        );
        final cart = [CartItem(menuItem: item, qty: 3)];
        final waktu = DateTime(2026, 12, 15, 10, 0);

        // Act: jalankan fungsi perhitungan harga.
        final result = PricingService.calculate(cart, waktu);

        // Assert: verifikasi setiap komponen rincian pembayaran.
        expect(result.subtotalAwal, 60000);
        expect(result.diskonB2G1, 20000);
        expect(result.diskonHappyHour, 0);
        expect(result.subtotalSetelahDiskon, 40000);
        expect(result.pajak, 4000);
        expect(result.total, 44000);
      },
    );

    // -------------------------------------------------------------------------
    // Test 2: Menguji diskon Happy Hour 20% pada minuman non-promo pukul 16:00.
    // Ekspektasi: 2 x Rp25.000 = Rp50.000 -> diskon 20% (Rp10.000) -> Rp40.000
    //             -> pajak 10% (Rp4.000) -> Total = Rp44.000.
    // -------------------------------------------------------------------------
    test(
      'Test 2: 2 minuman non-promo Rp25.000 pada pukul 16.00 (happy hour) -> subtotal 40.000, total 44.000',
      () {
        // Arrange: siapkan minuman non-promo pada jam aktif Happy Hour (16:00).
        final item = const MenuItem(
          id: 2,
          nama: 'Caramel Macchiato',
          kategori: 'Minuman',
          harga: 25000,
          isPromo: false,
        );
        final cart = [CartItem(menuItem: item, qty: 2)];
        final waktu = DateTime(2026, 12, 15, 16, 0);

        // Act: jalankan fungsi perhitungan harga.
        final result = PricingService.calculate(cart, waktu);

        // Assert: pastikan diskon Happy Hour aktif dan tidak ada diskon B2G1.
        expect(result.subtotalAwal, 50000);
        expect(result.diskonB2G1, 0);
        expect(result.diskonHappyHour, 10000);
        expect(result.subtotalSetelahDiskon, 40000);
        expect(result.pajak, 4000);
        expect(result.total, 44000);
      },
    );

    // -------------------------------------------------------------------------
    // Test 3: Memastikan diskon Happy Hour TIDAK berlaku di luar jam 15:00-17:00.
    // Ekspektasi: 2 x Rp25.000 = Rp50.000 -> tanpa diskon -> pajak 10% (Rp5.000)
    //             -> Total = Rp55.000.
    // -------------------------------------------------------------------------
    test(
      'Test 3: 2 minuman non-promo Rp25.000 pada pukul 17.30 (di luar happy hour) -> subtotal 50.000, total 55.000',
      () {
        // Arrange: siapkan minuman non-promo pada pukul 17:30 (di luar Happy Hour).
        final item = const MenuItem(
          id: 2,
          nama: 'Caramel Macchiato',
          kategori: 'Minuman',
          harga: 25000,
          isPromo: false,
        );
        final cart = [CartItem(menuItem: item, qty: 2)];
        final waktu = DateTime(2026, 12, 15, 17, 30);

        // Act: jalankan fungsi perhitungan harga.
        final result = PricingService.calculate(cart, waktu);

        // Assert: pastikan tidak ada potongan diskon apa pun.
        expect(result.subtotalAwal, 50000);
        expect(result.diskonB2G1, 0);
        expect(result.diskonHappyHour, 0);
        expect(result.subtotalSetelahDiskon, 50000);
        expect(result.pajak, 5000);
        expect(result.total, 55000);
      },
    );

    // -------------------------------------------------------------------------
    // Test 4: Menguji urutan perhitungan kombinasi B2G1 + Happy Hour + Pajak.
    // Ekspektasi:
    //   1. Subtotal awal: 3 x Rp30.000 = Rp90.000
    //   2. Diskon B2G1 dulu: -Rp30.000 -> sisa Rp60.000
    //   3. Diskon Happy Hour 20%: 20% x Rp60.000 = -Rp12.000 -> sisa Rp48.000
    //   4. Pajak 10%: 10% x Rp48.000 = Rp4.800
    //   5. Total akhir: Rp48.000 + Rp4.800 = Rp52.800
    // -------------------------------------------------------------------------
    test(
      'Test 4: 3 minuman promo Rp30.000 pada pukul 15.30 -> B2G1 (60.000), Happy Hour 20% (48.000), pajak 10% -> total 52.800',
      () {
        // Arrange: siapkan 3 minuman bertanda promo pada jam aktif Happy Hour (15:30).
        final item = const MenuItem(
          id: 3,
          nama: 'Matcha Latte',
          kategori: 'Minuman',
          harga: 30000,
          isPromo: true,
        );
        final cart = [CartItem(menuItem: item, qty: 3)];
        final waktu = DateTime(2026, 12, 15, 15, 30);

        // Act: jalankan fungsi perhitungan harga.
        final result = PricingService.calculate(cart, waktu);

        // Assert: verifikasi urutan penerapan diskon dan hasil akhir.
        expect(result.subtotalAwal, 90000);
        expect(result.diskonB2G1, 30000);
        expect(result.diskonHappyHour, 12000);
        expect(result.subtotalSetelahDiskon, 48000);
        expect(result.pajak, 4800);
        expect(result.total, 52800);
      },
    );

    // -------------------------------------------------------------------------
    // Test 5: Memastikan diskon Happy Hour 20% hanya memotong kategori Minuman
    //         dan tidak memotong kategori Makanan.
    // -------------------------------------------------------------------------
    test(
      'Test 5: Keranjang campuran makanan dan minuman di jam happy hour hanya memotong minuman',
      () {
        // Arrange: siapkan 1 item makanan dan 2 item minuman pada jam 16:15.
        final makanan = const MenuItem(
          id: 4,
          nama: 'Nasi Goreng Kafe',
          kategori: 'Makanan',
          harga: 40000,
          isPromo: false,
        );
        final minuman = const MenuItem(
          id: 5,
          nama: 'Lychee Tea',
          kategori: 'Minuman',
          harga: 25000,
          isPromo: false,
        );
        final cart = [
          CartItem(menuItem: makanan, qty: 1),
          CartItem(menuItem: minuman, qty: 2),
        ];
        final waktu = DateTime(2026, 12, 15, 16, 15);

        // Act: jalankan fungsi perhitungan harga.
        final result = PricingService.calculate(cart, waktu);

        // Assert:
        // - Makanan: Rp40.000 (tidak kena diskon Happy Hour)
        // - Minuman: Rp50.000 -> diskon 20% = Rp10.000 -> Rp40.000
        // - Subtotal setelah diskon = Rp80.000, pajak 10% = Rp8.000, total = Rp88.000
        expect(result.subtotalAwal, 90000);
        expect(result.diskonB2G1, 0);
        expect(result.diskonHappyHour, 10000);
        expect(result.subtotalSetelahDiskon, 80000);
        expect(result.pajak, 8000);
        expect(result.total, 88000);
      },
    );
  });
}
