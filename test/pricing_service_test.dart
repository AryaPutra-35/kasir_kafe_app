import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_kafe_app/models/cart_item.dart';
import 'package:kasir_kafe_app/models/menu_item.dart';
import 'package:kasir_kafe_app/services/pricing_service.dart';

void main() {
  group('PricingService', () {
    test(
      'Test 1: 3 porsi item promo Rp20.000 di luar jam happy hour (10.00) -> subtotal 40.000, total 44.000',
      () {
        final item = const MenuItem(
          id: 1,
          nama: 'French Fries',
          kategori: 'Makanan',
          harga: 20000,
          isPromo: true,
        );
        final cart = [CartItem(menuItem: item, qty: 3)];
        final waktu = DateTime(2026, 12, 15, 10, 0);

        final result = PricingService.calculate(cart, waktu);

        expect(result.subtotalAwal, 60000);
        expect(result.diskonB2G1, 20000);
        expect(result.diskonHappyHour, 0);
        expect(result.subtotalSetelahDiskon, 40000);
        expect(result.pajak, 4000);
        expect(result.total, 44000);
      },
    );

    test(
      'Test 2: 2 minuman non-promo Rp25.000 pada pukul 16.00 (happy hour) -> subtotal 40.000, total 44.000',
      () {
        final item = const MenuItem(
          id: 2,
          nama: 'Caramel Macchiato',
          kategori: 'Minuman',
          harga: 25000,
          isPromo: false,
        );
        final cart = [CartItem(menuItem: item, qty: 2)];
        final waktu = DateTime(2026, 12, 15, 16, 0);

        final result = PricingService.calculate(cart, waktu);

        expect(result.subtotalAwal, 50000);
        expect(result.diskonB2G1, 0);
        expect(result.diskonHappyHour, 10000);
        expect(result.subtotalSetelahDiskon, 40000);
        expect(result.pajak, 4000);
        expect(result.total, 44000);
      },
    );

    test(
      'Test 3: 2 minuman non-promo Rp25.000 pada pukul 17.30 (di luar happy hour) -> subtotal 50.000, total 55.000',
      () {
        final item = const MenuItem(
          id: 2,
          nama: 'Caramel Macchiato',
          kategori: 'Minuman',
          harga: 25000,
          isPromo: false,
        );
        final cart = [CartItem(menuItem: item, qty: 2)];
        final waktu = DateTime(2026, 12, 15, 17, 30);

        final result = PricingService.calculate(cart, waktu);

        expect(result.subtotalAwal, 50000);
        expect(result.diskonB2G1, 0);
        expect(result.diskonHappyHour, 0);
        expect(result.subtotalSetelahDiskon, 50000);
        expect(result.pajak, 5000);
        expect(result.total, 55000);
      },
    );

    test(
      'Test 4: 3 minuman promo Rp30.000 pada pukul 15.30 -> B2G1 (60.000), Happy Hour 20% (48.000), pajak 10% -> total 52.800',
      () {
        final item = const MenuItem(
          id: 3,
          nama: 'Matcha Latte',
          kategori: 'Minuman',
          harga: 30000,
          isPromo: true,
        );
        final cart = [CartItem(menuItem: item, qty: 3)];
        final waktu = DateTime(2026, 12, 15, 15, 30);

        final result = PricingService.calculate(cart, waktu);

        expect(result.subtotalAwal, 90000);
        expect(result.diskonB2G1, 30000);
        expect(result.diskonHappyHour, 12000);
        expect(result.subtotalSetelahDiskon, 48000);
        expect(result.pajak, 4800);
        expect(result.total, 52800);
      },
    );

    test(
      'Test 5: Keranjang campuran makanan dan minuman di jam happy hour hanya memotong minuman',
      () {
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

        final result = PricingService.calculate(cart, waktu);

        // Makanan: 40.000 (tidak kena happy hour)
        // Minuman: 50.000 -> diskon 20% = 10.000 -> 40.000
        // Subtotal setelah diskon = 80.000, pajak = 8.000, total = 88.000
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
