// =============================================================================
// File: lib/screens/order_history_screen.dart
// Fungsi: Layar Riwayat Pesanan. Menampilkan seluruh transaksi yang sudah
//         disimpan di database SQLite, lengkap dengan waktu transaksi, mode
//         pesanan/nomor meja, daftar item, rincian diskon, pajak, dan total.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/order_provider.dart';
import '../utils/formatters.dart';
import '../widgets/state_views.dart';

/// Layar daftar riwayat transaksi yang pernah diselesaikan.
class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
        actions: [
          // Tombol muat ulang daftar riwayat pesanan dari database.
          IconButton(
            onPressed: orderProvider.loadOrders,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
          ),
        ],
      ),
      body: _buildBody(context, orderProvider),
    );
  }

  /// Membangun isi layar sesuai state loading, error, empty, atau daftar pesanan.
  Widget _buildBody(BuildContext context, OrderProvider orderProvider) {
    // Tampilkan indikator loading saat data sedang diambil.
    if (orderProvider.isLoadingOrders) {
      return const LoadingView(message: 'Memuat riwayat pesanan...');
    }
    // Tampilkan tampilan error beserta tombol coba lagi jika gagal.
    if (orderProvider.ordersError != null) {
      return ErrorStateView(
        message: orderProvider.ordersError!,
        onRetry: orderProvider.loadOrders,
      );
    }

    final orders = orderProvider.orders;
    // Tampilkan tampilan kosong jika belum ada transaksi.
    if (orders.isEmpty) {
      return const EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: 'Belum Ada Transaksi',
        subtitle: 'Transaksi yang telah diselesaikan akan muncul di sini.',
      );
    }

    // Render daftar kartu riwayat pesanan.
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _OrderCard(order: orders[index]),
    );
  }
}

/// Kartu ringkasan satu transaksi pesanan pada daftar riwayat.
class _OrderCard extends StatelessWidget {
  final Order order;

  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    // Bentuk label mode pesanan; sertakan nomor meja jika mode Pesanan Meja.
    final isMeja = order.modePesanan == 'Pesanan Meja';
    final modeLabel = isMeja && order.nomorMeja != null
        ? 'Pesanan Meja • Meja ${order.nomorMeja}'
        : order.modePesanan;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header kartu: nomor order dan badge mode pesanan.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.id ?? '-'}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Chip(
                  label: Text(
                    modeLabel,
                    style: const TextStyle(fontSize: 11),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            // Waktu transaksi dalam format lokal.
            Text(
              AppFormatters.dateTime(order.waktuTransaksi),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            // Tampilkan nama customer jika tersedia.
            if (order.namaCustomer != null &&
                order.namaCustomer!.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Customer: ${order.namaCustomer}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
            const Divider(height: 16),
            // Daftar item yang dibeli pada transaksi ini.
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text('${item.namaMenu} x${item.qty}'),
                    ),
                    Text(AppFormatters.rupiah(item.subtotal)),
                  ],
                ),
              ),
            ),
            const Divider(height: 16),
            // Rincian perhitungan biaya: subtotal, diskon, pajak, dan total akhir.
            _summaryRow(
              'Subtotal Awal',
              AppFormatters.rupiah(order.subtotalAwal),
            ),
            if (order.diskonB2G1 > 0)
              _summaryRow(
                'Diskon Beli 2 Gratis 1',
                '- ${AppFormatters.rupiah(order.diskonB2G1)}',
                valueColor: Colors.deepOrange,
              ),
            if (order.diskonHappyHour > 0)
              _summaryRow(
                'Diskon Happy Hour',
                '- ${AppFormatters.rupiah(order.diskonHappyHour)}',
                valueColor: Colors.deepOrange,
              ),
            _summaryRow('Pajak (10%)', AppFormatters.rupiah(order.pajak)),
            const SizedBox(height: 4),
            _summaryRow(
              'Total Akhir',
              AppFormatters.rupiah(order.total),
              isBold: true,
            ),
            const Divider(height: 16),
            // Informasi metode pembayaran (Cash atau QRIS).
            _summaryRow('Metode Pembayaran', order.metodePembayaran),
            // Jika metode Cash dan data nominal tersedia, tampilkan uang bayar & kembalian.
            if (order.metodePembayaran == 'Cash' &&
                order.uangBayar != null) ...[
              _summaryRow(
                'Uang Bayar',
                AppFormatters.rupiah(order.uangBayar!),
              ),
              _summaryRow(
                'Kembalian',
                AppFormatters.rupiah(order.kembalian ?? 0),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Helper untuk membuat satu baris pasangan label dan nominal Rupiah.
  Widget _summaryRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    final style = TextStyle(
      fontSize: isBold ? 14 : 12,
      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style.copyWith(color: valueColor)),
        ],
      ),
    );
  }
}
