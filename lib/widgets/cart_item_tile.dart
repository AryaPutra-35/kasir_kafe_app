// =============================================================================
// File: lib/widgets/cart_item_tile.dart
// Fungsi: Komponen baris reusable untuk menampilkan satu item di dalam daftar
//         keranjang belanja, lengkap dengan label B2G1, subtotal baris, serta
//         tombol tambah (+), kurang (-), dan hapus item.
// =============================================================================

import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../utils/formatters.dart';

/// Widget [ListTile] yang mewakili satu baris [CartItem] di panel keranjang.
class CartItemTile extends StatelessWidget {
  /// Data item keranjang (menu dan kuantitas).
  final CartItem item;

  /// Callback untuk menambah jumlah porsi (`+`).
  final VoidCallback onIncrement;

  /// Callback untuk mengurangi jumlah porsi (`-`).
  final VoidCallback onDecrement;

  /// Callback untuk menghapus item dari keranjang.
  final VoidCallback onRemove;

  /// Konstruktor [CartItemTile].
  const CartItemTile({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final menu = item.menuItem;
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      // Baris judul: nama menu dan badge kecil B2G1 jika berstatus promo.
      title: Row(
        children: [
          Expanded(
            child: Text(
              menu.nama,
              style: const TextStyle(fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (menu.isPromo)
            Container(
              margin: const EdgeInsets.only(left: 6),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.deepOrange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.deepOrange.shade200),
              ),
              child: Text(
                'B2G1',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange.shade700,
                ),
              ),
            ),
        ],
      ),
      // Subjudul menampilkan rincian perkalian harga satuan × qty = subtotal.
      subtitle: Text(
        '${AppFormatters.rupiah(menu.harga)} x ${item.qty} = ${AppFormatters.rupiah(item.subtotal)}',
      ),
      // Kontrol kanan: tombol kurang, angka qty, tombol tambah, dan tombol hapus.
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove_circle_outline, size: 20),
            onPressed: onDecrement,
            visualDensity: VisualDensity.compact,
          ),
          Text(
            '${item.qty}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 20),
            onPressed: onIncrement,
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outline,
              size: 20,
              color: Theme.of(context).colorScheme.error,
            ),
            onPressed: onRemove,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
