// =============================================================================
// File: lib/screens/best_seller_screen.dart
// Fungsi: Layar rekapitulasi Menu Terlaris (Best Seller). Menampilkan daftar
//         peringkat menu yang paling banyak terjual berdasarkan akumulasi
//         kuantitas dan total omzet dari riwayat transaksi di database SQLite.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/order_provider.dart';
import '../utils/formatters.dart';
import '../widgets/state_views.dart';

/// Layar tampilan daftar peringkat menu paling laku.
class BestSellerScreen extends StatelessWidget {
  const BestSellerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Terlaris'),
        actions: [
          // Tombol untuk memuat ulang data penjualan dari database.
          IconButton(
            onPressed: orderProvider.loadBestSellers,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
          ),
        ],
      ),
      body: _buildBody(context, orderProvider),
    );
  }

  /// Membangun isi layar sesuai state loading, error, empty, atau daftar data.
  Widget _buildBody(BuildContext context, OrderProvider orderProvider) {
    // Tampilkan indikator loading saat data sedang dihitung dari SQLite.
    if (orderProvider.isLoadingBestSellers) {
      return const LoadingView(message: 'Menghitung menu terlaris...');
    }
    // Tampilkan tampilan error beserta tombol coba lagi jika query gagal.
    if (orderProvider.bestSellersError != null) {
      return ErrorStateView(
        message: orderProvider.bestSellersError!,
        onRetry: orderProvider.loadBestSellers,
      );
    }

    final bestSellers = orderProvider.bestSellers;
    // Tampilkan tampilan kosong jika belum ada transaksi yang tercatat.
    if (bestSellers.isEmpty) {
      return const EmptyStateView(
        icon: Icons.leaderboard_outlined,
        title: 'Belum Ada Data Penjualan',
        subtitle:
            'Rekapitulasi menu terlaris akan tampil setelah ada transaksi.',
      );
    }

    // Render daftar peringkat menu terlaris.
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: bestSellers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = bestSellers[index];
        final rank = index + 1;
        return Card(
          child: ListTile(
            // Lencana peringkat (#1 - #3 diberi warna emas/amber).
            leading: CircleAvatar(
              backgroundColor: rank <= 3
                  ? Colors.amber.shade700
                  : Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: rank <= 3
                  ? Colors.white
                  : Theme.of(context).colorScheme.onPrimaryContainer,
              child: Text(
                '#$rank',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            // Nama menu dan ringkasan kategori serta total omzet.
            title: Text(
              item.namaMenu,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${item.kategori} • Omzet: ${AppFormatters.rupiah(item.totalPendapatan)}',
            ),
            // Kolom kanan: akumulasi jumlah porsi terjual.
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${item.totalQty}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                const Text('terjual', style: TextStyle(fontSize: 11)),
              ],
            ),
          ),
        );
      },
    );
  }
}
