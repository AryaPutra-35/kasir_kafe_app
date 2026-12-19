// =============================================================================
// File: lib/widgets/menu_card.dart
// Fungsi: Komponen kartu reusable untuk menampilkan satu item menu pada grid
//         katalog di Layar Kasir, lengkap dengan foto (fallback ikon kategori),
//         badge promo "Beli 2 Gratis 1", label kategori, harga, dan tombol tambah.
// =============================================================================

import 'dart:io';

import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import '../utils/formatters.dart';

/// Kartu tampilan satu produk menu pada katalog kasir.
class MenuCard extends StatelessWidget {
  /// Data menu yang ditampilkan di kartu ini.
  final MenuItem item;

  /// Callback yang dipanggil saat tombol tambah ke keranjang ditekan.
  final VoidCallback onAdd;

  /// Konstruktor [MenuCard].
  const MenuCard({
    super.key,
    required this.item,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isMinuman = item.kategori.toLowerCase() == 'minuman';

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Bagian atas kartu: gambar menu beserta badge promo dan kategori.
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildThumbnail(colorScheme, isMinuman),
                // Badge promo di pojok kiri atas (hanya jika item berstatus promo).
                if (item.isPromo)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.deepOrange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Beli 2 Gratis 1',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                // Label kategori (Makanan/Minuman) di pojok kanan atas.
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      item.kategori,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Bagian bawah kartu: nama menu, harga Rupiah, dan tombol tambah.
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppFormatters.rupiah(item.harga),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    IconButton.filledTonal(
                      onPressed: onAdd,
                      icon: const Icon(Icons.add_shopping_cart, size: 18),
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Tambah ke Keranjang',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Menampilkan gambar menu dari file lokal jika tersedia dan ada di perangkat,
  /// atau ikon kategori sebagai fallback jika kosong / file tidak ditemukan.
  Widget _buildThumbnail(ColorScheme colorScheme, bool isMinuman) {
    final fallback = Container(
      color: isMinuman
          ? colorScheme.primaryContainer.withValues(alpha: 0.5)
          : colorScheme.secondaryContainer.withValues(alpha: 0.5),
      child: Icon(
        isMinuman ? Icons.local_cafe : Icons.restaurant,
        size: 44,
        color: isMinuman ? colorScheme.primary : colorScheme.secondary,
      ),
    );

    final path = item.fotoUrl?.trim();
    if (path == null || path.isEmpty) {
      return fallback;
    }

    final file = File(path);
    if (!file.existsSync()) {
      return fallback;
    }

    return Image.file(
      file,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
