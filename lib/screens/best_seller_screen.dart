// =============================================================================
// File: lib/screens/best_seller_screen.dart
// Fungsi: Layar rekapitulasi Menu Terlaris (Best Seller). Menampilkan daftar
//         peringkat menu yang paling banyak terjual berdasarkan akumulasi
//         kuantitas dan total omzet dari riwayat transaksi di database SQLite,
//         dilengkapi filter kategori (`Semua`, `Makanan`, `Minuman`).
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/order_provider.dart';
import '../utils/formatters.dart';
import '../widgets/state_views.dart';

/// Layar tampilan daftar peringkat menu paling laku.
class BestSellerScreen extends StatefulWidget {
  const BestSellerScreen({super.key});

  @override
  State<BestSellerScreen> createState() => _BestSellerScreenState();
}

class _BestSellerScreenState extends State<BestSellerScreen> {
  /// Kategori filter aktif pada halaman menu terlaris (`Semua`, `Makanan`, `Minuman`).
  String _selectedCategory = 'Semua';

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

    final allBestSellers = orderProvider.bestSellers;
    // Terapkan filter kategori lokal pada daftar menu terlaris.
    final bestSellers = _selectedCategory == 'Semua'
        ? allBestSellers
        : allBestSellers
            .where((item) => item.kategori == _selectedCategory)
            .toList();

    return Column(
      children: [
        // Deretan ChoiceChip untuk memilih filter kategori menu terlaris.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: Row(
            children: ['Semua', 'Makanan', 'Minuman'].map((cat) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: _selectedCategory == cat,
                  onSelected: (_) {
                    setState(() => _selectedCategory = cat);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          // Tampilkan tampilan kosong jika belum ada transaksi / hasil filter kosong.
          child: bestSellers.isEmpty
              ? EmptyStateView(
                  icon: Icons.leaderboard_outlined,
                  title: allBestSellers.isEmpty
                      ? 'Belum Ada Data Penjualan'
                      : 'Tidak Ada Data',
                  subtitle: allBestSellers.isEmpty
                      ? 'Rekapitulasi menu terlaris akan tampil setelah ada transaksi.'
                      : 'Belum ada penjualan pada kategori $_selectedCategory.',
                )
              : ListView.separated(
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
                              : Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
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
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                            const Text('terjual', style: TextStyle(fontSize: 11)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
