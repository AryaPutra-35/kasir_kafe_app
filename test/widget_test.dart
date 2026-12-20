// =============================================================================
// File: test/widget_test.dart
// Fungsi: Pengujian widget dasar (smoke test) untuk memastikan aplikasi
//         [KasirKafeApp] dapat dirender tanpa error dan menampilkan judul utama
//         "Kasir Kafe" di layar.
// =============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_kafe_app/main.dart';

/// Titik masuk eksekusi widget test.
void main() {
  // Smoke test untuk memverifikasi halaman awal aplikasi berhasil ditampilkan.
  testWidgets('KasirKafeApp smoke test', (WidgetTester tester) async {
    // Bangun dan render widget root aplikasi.
    await tester.pumpWidget(const KasirKafeApp());

    // Pastikan teks judul 'Kasir Kafe' muncul tepat satu kali di pohon widget.
    expect(find.text('Kasir Kafe'), findsOneWidget);
  });
}
