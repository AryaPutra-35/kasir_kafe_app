// =============================================================================
// File: lib/utils/formatters.dart
// Fungsi: Kumpulan helper utilitas untuk memformat angka ke mata uang Rupiah
//         serta memformat tanggal dan waktu agar konsisten di seluruh layar.
// =============================================================================

import 'package:intl/intl.dart';

/// Kelas utilitas pemformatan tampilan angka dan waktu berbasis package `intl`.
class AppFormatters {
  /// Formatter mata uang Rupiah tanpa angka desimal (contoh: `Rp20.000`).
  static final NumberFormat _rupiahFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  /// Formatter tanggal dan waktu lengkap (contoh: `15 Dec 2026, 16:30`).
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, HH:mm');

  /// Formatter jam dan menit saja (contoh: `16:30`).
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  /// Mengubah nilai numerik menjadi string berformat Rupiah.
  static String rupiah(num amount) {
    return _rupiahFormat.format(amount);
  }

  /// Mengubah [DateTime] menjadi string tanggal dan jam lengkap.
  static String dateTime(DateTime dt) {
    return _dateTimeFormat.format(dt);
  }

  /// Mengubah [DateTime] menjadi string jam:menit saja.
  static String timeOnly(DateTime dt) {
    return _timeFormat.format(dt);
  }
}
