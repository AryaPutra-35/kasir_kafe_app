// =============================================================================
// File: lib/providers/theme_provider.dart
// Fungsi: State management (Provider) untuk mengatur tema tampilan aplikasi
//         antara mode terang (Light Mode) dan mode gelap (Dark Mode).
// =============================================================================

import 'package:flutter/material.dart';

/// Provider penyimpan status [ThemeMode] aplikasi saat ini.
class ThemeProvider extends ChangeNotifier {
  /// Mode tema aktif (default: mode terang).
  ThemeMode _themeMode = ThemeMode.light;

  /// Getter untuk mendapatkan [ThemeMode] aktif.
  ThemeMode get themeMode => _themeMode;

  /// Mengembalikan true apabila aplikasi sedang berada dalam Dark Mode.
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// Mengganti tema secara bergantian antara Light Mode dan Dark Mode.
  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}
