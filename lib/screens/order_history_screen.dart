// =============================================================================
// File: lib/screens/order_history_screen.dart
// Fungsi: Layar Riwayat Pesanan. Menampilkan seluruh transaksi yang sudah
//         disimpan di database SQLite, lengkap dengan waktu transaksi, nama
//         customer, mode pesanan/nomor meja, daftar item, rincian diskon,
//         pajak, total, metode pembayaran, serta filter waktu
//         (`Semua`, `Tanggal`, `Bulan`, `Tahun`).
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/order_provider.dart';
import '../utils/formatters.dart';
import '../widgets/state_views.dart';

/// Layar daftar riwayat transaksi yang pernah diselesaikan.
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  /// Mode filter waktu aktif: `'Semua'`, `'Tanggal'`, `'Bulan'`, atau `'Tahun'`.
  String _filterMode = 'Semua';

  /// Tanggal referensi yang digunakan saat filter `Tanggal` aktif.
  DateTime _selectedDate = DateTime.now();

  /// Bulan terpilih (1–12) saat filter `Bulan` aktif.
  int _selectedMonth = DateTime.now().month;

  /// Tahun terpilih saat filter `Bulan` atau `Tahun` aktif.
  int _selectedYear = DateTime.now().year;

  /// Daftar nama bulan dalam bahasa Indonesia untuk dropdown filter bulan.
  static const List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  /// Membuka pemilih tanggal (DatePicker) untuk memilih tanggal filter.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Pilih Tanggal Transaksi',
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedMonth = picked.month;
        _selectedYear = picked.year;
      });
    }
  }

  /// Menyaring daftar pesanan sesuai mode filter waktu yang dipilih.
  List<Order> _applyTimeFilter(List<Order> orders) {
    if (_filterMode == 'Semua') return orders;

    return orders.where((order) {
      final dt = order.waktuTransaksi;
      if (_filterMode == 'Tanggal') {
        return dt.year == _selectedDate.year &&
            dt.month == _selectedDate.month &&
            dt.day == _selectedDate.day;
      }
      if (_filterMode == 'Bulan') {
        return dt.year == _selectedYear && dt.month == _selectedMonth;
      }
      // Mode 'Tahun'.
      return dt.year == _selectedYear;
    }).toList();
  }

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

    final allOrders = orderProvider.orders;
    final filteredOrders = _applyTimeFilter(allOrders);

    // Kumpulkan daftar tahun unik dari data transaksi + tahun saat ini.
    final years = <int>{
      DateTime.now().year,
      ...allOrders.map((o) => o.waktuTransaksi.year),
    }.toList()
      ..sort((a, b) => b.compareTo(a));

    return Column(
      children: [
        // Bar pilihan mode filter waktu: Semua, Tanggal, Bulan, Tahun.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: Row(
            children: ['Semua', 'Tanggal', 'Bulan', 'Tahun'].map((mode) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(mode),
                  selected: _filterMode == mode,
                  onSelected: (_) {
                    setState(() => _filterMode = mode);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        // Kontrol tambahan sesuai mode filter waktu yang aktif.
        if (_filterMode == 'Tanggal')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today, size: 16),
              label: Text(
                '${_selectedDate.day} ${_monthNames[_selectedDate.month - 1]} ${_selectedDate.year}',
              ),
            ),
          ),
        if (_filterMode == 'Bulan' || _filterMode == 'Tahun')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                if (_filterMode == 'Bulan') ...[
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _selectedMonth,
                      decoration: const InputDecoration(
                        labelText: 'Bulan',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: List.generate(
                        12,
                        (i) => DropdownMenuItem(
                          value: i + 1,
                          child: Text(_monthNames[i]),
                        ),
                      ),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedMonth = val);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: years.contains(_selectedYear)
                        ? _selectedYear
                        : years.first,
                    decoration: const InputDecoration(
                      labelText: 'Tahun',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: years
                        .map(
                          (y) => DropdownMenuItem(
                            value: y,
                            child: Text('$y'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedYear = val);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        // Daftar riwayat pesanan atau empty state jika kosong.
        Expanded(
          child: filteredOrders.isEmpty
              ? EmptyStateView(
                  icon: Icons.receipt_long_outlined,
                  title: allOrders.isEmpty
                      ? 'Belum Ada Transaksi'
                      : 'Tidak Ada Transaksi',
                  subtitle: allOrders.isEmpty
                      ? 'Transaksi yang telah diselesaikan akan muncul di sini.'
                      : 'Tidak ditemukan transaksi pada periode filter yang dipilih.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: filteredOrders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _OrderCard(order: filteredOrders[index]),
                ),
        ),
      ],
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
