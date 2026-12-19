// =============================================================================
// File: lib/providers/order_provider.dart
// Fungsi: State management (Provider) untuk riwayat transaksi pesanan dan
//         rekapitulasi menu terlaris (Best Seller). Menangani penyimpanan
//         pesanan baru ke SQLite serta pemuatan ulang data setelah checkout.
// =============================================================================

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../services/database_service.dart';
import '../services/pricing_service.dart';

/// Provider yang mengelola daftar riwayat pesanan dan peringkat menu terlaris.
class OrderProvider extends ChangeNotifier {
  /// Instance layanan database lokal SQLite.
  final DatabaseService _db = DatabaseService.instance;

  /// Daftar seluruh pesanan yang pernah disimpan.
  List<Order> _orders = [];

  /// Daftar menu terlaris hasil agregasi dari `order_items`.
  List<BestSellerItem> _bestSellers = [];

  /// Penanda proses pemuatan riwayat pesanan sedang berlangsung.
  bool _isLoadingOrders = false;

  /// Penanda proses pemuatan data menu terlaris sedang berlangsung.
  bool _isLoadingBestSellers = false;

  /// Pesan error saat memuat riwayat pesanan (null jika tidak ada error).
  String? _ordersError;

  /// Pesan error saat memuat data menu terlaris (null jika tidak ada error).
  String? _bestSellersError;

  // --- Getter publik untuk dibaca oleh UI ---
  List<Order> get orders => _orders;
  List<BestSellerItem> get bestSellers => _bestSellers;
  bool get isLoadingOrders => _isLoadingOrders;
  bool get isLoadingBestSellers => _isLoadingBestSellers;
  String? get ordersError => _ordersError;
  String? get bestSellersError => _bestSellersError;

  // ===========================================================================
  // PEMUATAN DATA DARI DATABASE
  // ===========================================================================

  /// Mengambil seluruh riwayat pesanan dari database beserta status loading/error.
  Future<void> loadOrders() async {
    _isLoadingOrders = true;
    _ordersError = null;
    notifyListeners();

    try {
      _orders = await _db.getOrders();
    } catch (e) {
      _ordersError = 'Gagal memuat riwayat pesanan: $e';
    } finally {
      _isLoadingOrders = false;
      notifyListeners();
    }
  }

  /// Mengambil rekapitulasi menu terlaris dari database beserta status loading/error.
  Future<void> loadBestSellers() async {
    _isLoadingBestSellers = true;
    _bestSellersError = null;
    notifyListeners();

    try {
      _bestSellers = await _db.getBestSellers();
    } catch (e) {
      _bestSellersError = 'Gagal memuat data menu terlaris: $e';
    } finally {
      _isLoadingBestSellers = false;
      notifyListeners();
    }
  }

  // ===========================================================================
  // PENYIMPANAN TRANSAKSI BARU (CHECKOUT)
  // ===========================================================================

  /// Mengonversi isi keranjang menjadi objek [Order], menyimpannya ke SQLite,
  /// lalu memuat ulang riwayat pesanan dan daftar menu terlaris secara paralel.
  Future<Order> saveOrder({
    required List<CartItem> cartItems,
    required DateTime waktuTransaksi,
    required String modePesanan,
    String? namaCustomer,
    String? nomorMeja,
    required PricingResult pricing,
    required String metodePembayaran,
    int? uangBayar,
    int? kembalian,
  }) async {
    // Petakan setiap CartItem menjadi OrderItem sebagai snapshot transaksi.
    final orderItems = cartItems
        .map(
          (c) => OrderItem(
            menuItemId: c.menuItem.id ?? 0,
            namaMenu: c.menuItem.nama,
            kategori: c.menuItem.kategori,
            hargaSatuan: c.menuItem.harga,
            qty: c.qty,
            isPromo: c.menuItem.isPromo,
          ),
        )
        .toList();

    // Bentuk objek Order lengkap dengan hasil perhitungan harga.
    final order = Order(
      waktuTransaksi: waktuTransaksi,
      modePesanan: modePesanan,
      namaCustomer: namaCustomer?.trim(),
      nomorMeja: modePesanan == 'Pesanan Meja' ? nomorMeja?.trim() : null,
      subtotalAwal: pricing.subtotalAwal,
      diskonB2G1: pricing.diskonB2G1,
      diskonHappyHour: pricing.diskonHappyHour,
      subtotalSetelahDiskon: pricing.subtotalSetelahDiskon,
      pajak: pricing.pajak,
      total: pricing.total,
      metodePembayaran: metodePembayaran,
      uangBayar: uangBayar,
      kembalian: kembalian,
      items: orderItems,
    );

    // Simpan ke database lalu segarkan tampilan riwayat dan menu terlaris.
    final saved = await _db.insertOrder(order);
    await Future.wait([loadOrders(), loadBestSellers()]);
    return saved;
  }
}
