// =============================================================================
// File: lib/services/database_service.dart
// Fungsi: Layanan database lokal persisten menggunakan SQLite (`sqflite`).
//         Mengelola pembuatan skema tabel (`menu_items`, `orders`, `order_items`),
//         pengisian data awal (seed data), operasi CRUD menu, penyimpanan
//         riwayat transaksi, serta query agregasi menu terlaris (Best Seller).
// =============================================================================

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/order_item.dart';

/// Model hasil rekapitulasi penjualan untuk halaman Menu Terlaris (Best Seller).
class BestSellerItem {
  /// ID menu dari tabel `menu_items`.
  final int menuItemId;

  /// Nama menu yang terjual.
  final String namaMenu;

  /// Kategori menu (`'Makanan'` atau `'Minuman'`).
  final String kategori;

  /// Total kuantitas (porsi) terjual dari seluruh transaksi.
  final int totalQty;

  /// Total pendapatan kotor (harga satuan × total qty) sebelum diskon.
  final int totalPendapatan;

  /// Konstruktor utama [BestSellerItem].
  const BestSellerItem({
    required this.menuItemId,
    required this.namaMenu,
    required this.kategori,
    required this.totalQty,
    required this.totalPendapatan,
  });
}

/// Layanan singleton untuk mengakses database SQLite aplikasi Kasir Kafe.
class DatabaseService {
  /// Instance singleton global.
  static final DatabaseService instance = DatabaseService._internal();

  /// Cache objek koneksi [Database] agar tidak dibuka berulang kali.
  static Database? _database;

  /// Konstruktor privat untuk menerapkan pola singleton.
  DatabaseService._internal();

  /// Mengambil koneksi database aktif, atau menginisialisasi jika belum dibuka.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Membuka/membuat file database lokal `kasir_kafe.db`.
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'kasir_kafe.db');

    return openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Callback migrasi skema database ketika versi database dinaikkan.
  /// - v2: menambahkan kolom metode pembayaran, uang bayar, dan kembalian.
  /// - v3: menambahkan kolom nama_customer pada tabel `orders`.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE orders ADD COLUMN metode_pembayaran TEXT NOT NULL DEFAULT 'Cash'",
      );
      await db.execute(
        'ALTER TABLE orders ADD COLUMN uang_bayar INTEGER',
      );
      await db.execute(
        'ALTER TABLE orders ADD COLUMN kembalian INTEGER',
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE orders ADD COLUMN nama_customer TEXT',
      );
    }
  }

  /// Callback yang dijalankan sekali saat database pertama kali dibuat.
  /// Membuat seluruh tabel yang diperlukan lalu memasukkan seed data menu awal.
  Future<void> _onCreate(Database db, int version) async {
    // Tabel katalog menu kafe.
    await db.execute('''
      CREATE TABLE menu_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        harga INTEGER NOT NULL,
        is_promo INTEGER NOT NULL DEFAULT 0,
        foto_url TEXT
      )
    ''');

    // Tabel header transaksi pesanan.
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        waktu_transaksi TEXT NOT NULL,
        mode_pesanan TEXT NOT NULL,
        nama_customer TEXT,
        nomor_meja TEXT,
        subtotal_awal INTEGER NOT NULL,
        diskon_b2g1 INTEGER NOT NULL,
        diskon_happy_hour INTEGER NOT NULL,
        subtotal_setelah_diskon INTEGER NOT NULL,
        pajak INTEGER NOT NULL,
        total INTEGER NOT NULL,
        metode_pembayaran TEXT NOT NULL DEFAULT 'Cash',
        uang_bayar INTEGER,
        kembalian INTEGER
      )
    ''');

    // Tabel detail item per transaksi (berelasi dengan tabel orders).
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        menu_item_id INTEGER NOT NULL,
        nama_menu TEXT NOT NULL,
        kategori TEXT NOT NULL,
        harga_satuan INTEGER NOT NULL,
        qty INTEGER NOT NULL,
        is_promo INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');

    // Masukkan data awal menu kafe agar aplikasi langsung siap diuji.
    await _seedInitialMenus(db);
  }

  /// Mengisi 10 data menu awal (makanan & minuman, sebagian bertanda promo).
  Future<void> _seedInitialMenus(Database db) async {
    final seedMenus = [
      const MenuItem(
        nama: 'Espresso',
        kategori: 'Minuman',
        harga: 18000,
        isPromo: false,
      ),
      const MenuItem(
        nama: 'Caffe Latte',
        kategori: 'Minuman',
        harga: 28000,
        isPromo: true,
      ),
      const MenuItem(
        nama: 'Caramel Macchiato',
        kategori: 'Minuman',
        harga: 32000,
        isPromo: false,
      ),
      const MenuItem(
        nama: 'Matcha Latte',
        kategori: 'Minuman',
        harga: 30000,
        isPromo: true,
      ),
      const MenuItem(
        nama: 'Lychee Tea',
        kategori: 'Minuman',
        harga: 22000,
        isPromo: false,
      ),
      const MenuItem(
        nama: 'Croissant Butter',
        kategori: 'Makanan',
        harga: 24000,
        isPromo: true,
      ),
      const MenuItem(
        nama: 'Nasi Goreng Kafe',
        kategori: 'Makanan',
        harga: 35000,
        isPromo: false,
      ),
      const MenuItem(
        nama: 'Spaghetti Carbonara',
        kategori: 'Makanan',
        harga: 42000,
        isPromo: false,
      ),
      const MenuItem(
        nama: 'French Fries',
        kategori: 'Makanan',
        harga: 20000,
        isPromo: true,
      ),
      const MenuItem(
        nama: 'Chocolate Brownie',
        kategori: 'Makanan',
        harga: 26000,
        isPromo: false,
      ),
    ];

    for (final menu in seedMenus) {
      await db.insert('menu_items', menu.toMap()..remove('id'));
    }
  }

  // ===========================================================================
  // OPERASI CRUD MENU (`menu_items`)
  // ===========================================================================

  /// Mengambil seluruh daftar menu terurut berdasarkan kategori lalu nama.
  Future<List<MenuItem>> getMenuItems() async {
    final db = await database;
    final maps = await db.query('menu_items', orderBy: 'kategori ASC, nama ASC');
    return maps.map((m) => MenuItem.fromMap(m)).toList();
  }

  /// Menambahkan satu menu baru ke database dan mengembalikan objek beserta ID baru.
  Future<MenuItem> insertMenuItem(MenuItem item) async {
    final db = await database;
    final id = await db.insert('menu_items', item.toMap()..remove('id'));
    return item.copyWith(id: id);
  }

  /// Memperbarui data menu yang sudah ada berdasarkan `item.id`.
  Future<int> updateMenuItem(MenuItem item) async {
    final db = await database;
    return db.update(
      'menu_items',
      item.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Menghapus menu dari database berdasarkan [id].
  Future<int> deleteMenuItem(int id) async {
    final db = await database;
    return db.delete(
      'menu_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ===========================================================================
  // OPERASI TRANSAKSI PESANAN (`orders` & `order_items`)
  // ===========================================================================

  /// Menyimpan pesanan beserta seluruh itemnya secara atomik menggunakan transaksi DB.
  Future<Order> insertOrder(Order order) async {
    final db = await database;
    return db.transaction((txn) async {
      // Simpan header pesanan ke tabel `orders`.
      final orderId = await txn.insert('orders', order.toMap()..remove('id'));
      final savedItems = <OrderItem>[];

      // Simpan setiap baris detail item ke tabel `order_items`.
      for (final item in order.items) {
        final itemMap = item.toMap()
          ..remove('id')
          ..['order_id'] = orderId;
        final itemId = await txn.insert('order_items', itemMap);
        savedItems.add(OrderItem.fromMap({...itemMap, 'id': itemId}));
      }

      return order.copyWith(id: orderId, items: savedItems);
    });
  }

  /// Mengambil seluruh riwayat pesanan (terbaru di atas) beserta detail itemnya.
  Future<List<Order>> getOrders() async {
    final db = await database;
    final orderMaps = await db.query('orders', orderBy: 'waktu_transaksi DESC');
    final orders = <Order>[];

    for (final orderMap in orderMaps) {
      final orderId = orderMap['id'] as int;
      final itemMaps = await db.query(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [orderId],
      );
      final items = itemMaps.map((m) => OrderItem.fromMap(m)).toList();
      orders.add(Order.fromMap(orderMap, items: items));
    }

    return orders;
  }

  // ===========================================================================
  // REKAPITULASI MENU TERLARIS (BEST SELLER)
  // ===========================================================================

  /// Menghitung total kuantitas terjual & omzet tiap menu dari tabel `order_items`,
  /// diurutkan dari jumlah terjual terbanyak ke paling sedikit.
  Future<List<BestSellerItem>> getBestSellers() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT
        menu_item_id,
        nama_menu,
        kategori,
        SUM(qty) AS total_qty,
        SUM(harga_satuan * qty) AS total_pendapatan
      FROM order_items
      GROUP BY menu_item_id, nama_menu, kategori
      ORDER BY total_qty DESC, total_pendapatan DESC
    ''');

    return rows
        .map(
          (row) => BestSellerItem(
            menuItemId: (row['menu_item_id'] as num).toInt(),
            namaMenu: row['nama_menu'] as String,
            kategori: row['kategori'] as String,
            totalQty: (row['total_qty'] as num).toInt(),
            totalPendapatan: (row['total_pendapatan'] as num).toInt(),
          ),
        )
        .toList();
  }
}
