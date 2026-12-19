// =============================================================================
// File: lib/main.dart
// Fungsi: Titik masuk (entry point) utama aplikasi Kasir Kafe. Menginisialisasi
//         seluruh Provider (`MenuProvider`, `CartProvider`, `OrderProvider`,
//         `ThemeProvider`), mengonfigurasi tema warna hijau toska beserta
//         dukungan Dark Mode, serta mengatur navigasi bawah antar 4 layar utama.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/menu_provider.dart';
import 'providers/order_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/best_seller_screen.dart';
import 'screens/cashier_screen.dart';
import 'screens/menu_management_screen.dart';
import 'screens/order_history_screen.dart';

/// Fungsi utama yang dijalankan pertama kali oleh Dart/Flutter.
void main() {
  // Pastikan binding Flutter siap sebelum mengakses plugin native (misal sqflite).
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KasirKafeApp());
}

/// Widget root aplikasi yang membungkus pohon widget dengan [MultiProvider] dan [MaterialApp].
class KasirKafeApp extends StatelessWidget {
  const KasirKafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // Daftarkan seluruh state provider yang digunakan di aplikasi.
      providers: [
        ChangeNotifierProvider(create: (_) => MenuProvider()..loadMenus()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(
          create: (_) => OrderProvider()
            ..loadOrders()
            ..loadBestSellers(),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      // Dengarkan perubahan tema (Light/Dark Mode) dari ThemeProvider.
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) => MaterialApp(
          title: 'Kasir Kafe',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          // Konfigurasi tema terang (Light Mode) dominan hijau toska.
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF00897B),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          // Konfigurasi tema gelap (Dark Mode) dominan hijau toska.
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF00897B),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: const MainNavigationShell(),
        ),
      ),
    );
  }
}

/// Kerangka navigasi utama dengan [NavigationBar] di bagian bawah layar.
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  /// Indeks tab navigasi yang sedang aktif (0 = Kasir, 1 = Menu, 2 = Riwayat, 3 = Terlaris).
  int _currentIndex = 0;

  /// Daftar 4 layar utama aplikasi yang dijaga state-nya menggunakan [IndexedStack].
  static const List<Widget> _screens = [
    CashierScreen(),
    MenuManagementScreen(),
    OrderHistoryScreen(),
    BestSellerScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack mempertahankan state setiap layar saat pengguna berpindah tab.
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      // Bar navigasi bawah untuk berpindah antar 4 layar utama.
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.point_of_sale_outlined),
            selectedIcon: Icon(Icons.point_of_sale),
            label: 'Kasir',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard),
            label: 'Terlaris',
          ),
        ],
      ),
    );
  }
}
