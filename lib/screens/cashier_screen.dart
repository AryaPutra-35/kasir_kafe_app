// =============================================================================
// File: lib/screens/cashier_screen.dart
// Fungsi: Layar utama Kasir / Katalog & Keranjang. Menampilkan katalog menu
//         dengan filter kategori, banner status Happy Hour, toggle Dark Mode,
//         simulasi jam transaksi, keranjang belanja responsif (side panel di
//         layar lebar / bottom sheet di layar kecil), pilihan mode pesanan
//         (Take Away / Pesanan Meja), rincian pembayaran real-time, dan proses
//         checkout ke database SQLite.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/menu_provider.dart';
import '../providers/order_provider.dart';
import '../providers/theme_provider.dart';
import '../services/pricing_service.dart';
import '../utils/formatters.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/menu_card.dart';
import '../widgets/state_views.dart';

/// Layar kasir tempat pengguna memilih menu, mengatur keranjang, dan melakukan pembayaran.
class CashierScreen extends StatefulWidget {
  const CashierScreen({super.key});

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  /// Key validasi form nama customer dan nomor meja.
  final _formKey = GlobalKey<FormState>();

  /// Controller untuk kolom input nama customer (wajib untuk semua mode pesanan).
  final _customerController = TextEditingController();

  /// Controller untuk kolom input nomor meja.
  final _tableController = TextEditingController();

  /// Penanda proses penyimpanan pesanan sedang berlangsung agar tidak double-submit.
  bool _isCheckingOut = false;

  @override
  void dispose() {
    _customerController.dispose();
    _tableController.dispose();
    super.dispose();
  }

  /// Membuka pemilih waktu (TimePicker) untuk mensimulasikan jam transaksi Happy Hour.
  Future<void> _pickSimulatedTime(CartProvider cart) async {
    final now = cart.effectiveTime;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
      helpText: 'Simulasi Jam Transaksi (Happy Hour 15:00 - 17:00)',
    );
    if (picked != null) {
      final simulated = DateTime(
        now.year,
        now.month,
        now.day,
        picked.hour,
        picked.minute,
      );
      cart.setSimulatedTime(simulated);
    }
  }

  /// Memvalidasi input meja, membuka alur pilihan pembayaran (Cash / QRIS),
  /// lalu menyimpan pesanan ke database via [OrderProvider] dan mengosongkan keranjang.
  Future<void> _handleCheckout() async {
    final cart = context.read<CartProvider>();
    if (cart.isEmpty) return;

    // Validasi wajib isi nama customer (semua mode) dan nomor meja (mode Pesanan Meja).
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    // Langkah 1: Minta kasir memilih metode pembayaran (Cash atau QRIS).
    final metode = await _showPaymentMethodDialog(cart.pricing.total);
    if (metode == null || !mounted) return;

    int? uangBayar;
    int? kembalian;

    // Langkah 2: Jalankan dialog pembayaran sesuai metode yang dipilih.
    if (metode == 'Cash') {
      final result = await _showCashPaymentDialog(cart.pricing.total);
      if (result == null || !mounted) return;
      uangBayar = result['uangBayar'];
      kembalian = result['kembalian'];
    } else if (metode == 'QRIS') {
      final confirmed = await _showQrisPaymentDialog(cart.pricing.total);
      if (confirmed != true || !mounted) return;
    }

    // Langkah 3: Simpan pesanan beserta info pembayaran ke database lokal.
    setState(() => _isCheckingOut = true);
    try {
      final orderProvider = context.read<OrderProvider>();
      final saved = await orderProvider.saveOrder(
        cartItems: cart.items,
        waktuTransaksi: cart.effectiveTime,
        modePesanan: cart.modePesanan,
        namaCustomer: cart.namaCustomer,
        nomorMeja: cart.nomorMeja,
        pricing: cart.pricing,
        metodePembayaran: metode,
        uangBayar: uangBayar,
        kembalian: kembalian,
      );

      // Bersihkan keranjang, nama customer, dan kolom nomor meja setelah transaksi berhasil.
      cart.clearCart();
      _customerController.clear();
      _tableController.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pesanan #${saved.id} ($metode) berhasil disimpan! Total: ${AppFormatters.rupiah(saved.total)}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pesanan: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCheckingOut = false);
      }
    }
  }

  /// Dialog pilihan metode pembayaran antara Cash dan QRIS.
  Future<String?> _showPaymentMethodDialog(int totalBayar) {
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pilih Metode Pembayaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Total Tagihan: ${AppFormatters.rupiah(totalBayar)}',
              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(ctx).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 16),
            // Opsi pembayaran tunai (Cash).
            FilledButton.icon(
              onPressed: () => Navigator.of(ctx).pop('Cash'),
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Cash (Tunai)'),
            ),
            const SizedBox(height: 10),
            // Opsi pembayaran non-tunai (QRIS).
            OutlinedButton.icon(
              onPressed: () => Navigator.of(ctx).pop('QRIS'),
              icon: const Icon(Icons.qr_code_2),
              label: const Text('QRIS'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  /// Dialog pembayaran Cash dengan input uang tunai, validasi, dan hitung kembalian real-time.
  Future<Map<String, int>?> _showCashPaymentDialog(int totalBayar) {
    final formKey = GlobalKey<FormState>();
    final cashController = TextEditingController();
    int? uangInput;

    return showDialog<Map<String, int>>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          // Hitung kembalian secara real-time setiap kali nominal input berubah.
          final kembalian =
              (uangInput != null && uangInput! >= totalBayar)
                  ? uangInput! - totalBayar
                  : null;

          return AlertDialog(
            title: const Text('Pembayaran Cash'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Tampilkan total harga bayar secara otomatis.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Harga Bayar:'),
                      Text(
                        AppFormatters.rupiah(totalBayar),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Kolom input uang tunai dari customer dengan validasi.
                  TextFormField(
                    controller: cashController,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Uang Tunai Customer (Rp) *',
                      hintText: 'Masukkan nominal uang',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setDialogState(() {
                        uangInput = int.tryParse(value.trim());
                      });
                    },
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nominal uang tunai wajib diisi';
                      }
                      final parsed = int.tryParse(value.trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Masukkan angka nominal yang valid';
                      }
                      if (parsed < totalBayar) {
                        return 'Uang tunai kurang dari total bayar';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  // Tampilkan kembalian real-time.
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(ctx)
                          .colorScheme
                          .primaryContainer
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kembalian:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          kembalian != null
                              ? AppFormatters.rupiah(kembalian)
                              : '-',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(ctx).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  final bayar = int.parse(cashController.text.trim());
                  Navigator.of(ctx).pop({
                    'uangBayar': bayar,
                    'kembalian': bayar - totalBayar,
                  });
                },
                child: const Text('Konfirmasi & Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Dialog pembayaran QRIS dengan total tagihan dan peringatan verifikasi kasir.
  Future<bool?> _showQrisPaymentDialog(int totalBayar) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Pembayaran QRIS'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Total tagihan yang harus dibayar customer.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Dibayar:'),
                Text(
                  AppFormatters.rupiah(totalBayar),
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(ctx).colorScheme.primary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Peringatan verifikasi pembayaran QRIS untuk kasir.
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.amber.shade900,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pastikan Anda telah memverifikasi bahwa customer sudah berhasil melakukan pembayaran QRIS sebelum menyimpan pesanan.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.amber.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sudah Dibayar & Simpan Pesanan'),
          ),
        ],
      ),
    );
  }

  /// Membuka keranjang sebagai modal bottom sheet (digunakan pada layar sempit/mobile).
  void _openCartSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scrollController) => _CartPanel(
          formKey: _formKey,
          customerController: _customerController,
          tableController: _tableController,
          isCheckingOut: _isCheckingOut,
          scrollController: scrollController,
          onCheckout: () async {
            final cart = context.read<CartProvider>();
            await _handleCheckout();
            if (ctx.mounted && cart.isEmpty) {
              Navigator.of(ctx).pop();
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = context.watch<MenuProvider>();
    final cartProvider = context.watch<CartProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final pricing = cartProvider.pricing;

    // Responsif: tampilkan panel keranjang berdampingan jika lebar layar >= 900px.
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir Kafe'),
        // Nonaktifkan perubahan warna/tint AppBar bawaan Material 3 saat halaman digulir.
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          // Tombol toggle antara Light Mode dan Dark Mode.
          IconButton(
            onPressed: themeProvider.toggleTheme,
            icon: Icon(
              themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            tooltip: themeProvider.isDarkMode
                ? 'Ubah ke Light Mode'
                : 'Ubah ke Dark Mode',
          ),
          // Tombol untuk membuka pemilih jam simulasi Happy Hour.
          IconButton(
            onPressed: () => _pickSimulatedTime(cartProvider),
            icon: Icon(
              Icons.access_time,
              color: pricing.isHappyHour ? Colors.deepOrange : null,
            ),
            tooltip: 'Simulasi Jam Transaksi',
          ),
          // Tombol reset ke waktu perangkat (muncul hanya saat mode simulasi aktif).
          if (cartProvider.simulatedTime != null)
            IconButton(
              onPressed: () => cartProvider.setSimulatedTime(null),
              icon: const Icon(Icons.restore),
              tooltip: 'Reset ke Jam Perangkat',
            ),
        ],
      ),
      body: Column(
        children: [
          // Banner indikator status promo Happy Hour.
          _HappyHourBanner(
            effectiveTime: cartProvider.effectiveTime,
            isHappyHour: pricing.isHappyHour,
            isSimulated: cartProvider.simulatedTime != null,
          ),
          Expanded(
            child: Row(
              children: [
                // Area kiri/utama: filter kategori dan grid katalog menu.
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      _CategoryFilterBar(
                        selected: menuProvider.selectedCategory,
                        onSelect: menuProvider.setCategory,
                      ),
                      Expanded(child: _buildMenuGrid(menuProvider, cartProvider)),
                    ],
                  ),
                ),
                // Area kanan (khusus layar lebar): panel keranjang permanen.
                if (isWide)
                  SizedBox(
                    width: 380,
                    child: Card(
                      margin: const EdgeInsets.fromLTRB(0, 8, 12, 12),
                      child: _CartPanel(
                        formKey: _formKey,
                        customerController: _customerController,
                        tableController: _tableController,
                        isCheckingOut: _isCheckingOut,
                        onCheckout: _handleCheckout,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      // Bar ringkasan keranjang di bagian bawah khusus layar sempit/mobile.
      bottomNavigationBar: isWide
          ? null
          : _MobileCartBar(
              totalQty: cartProvider.totalQty,
              totalAmount: pricing.total,
              onTap: _openCartSheet,
            ),
    );
  }

  /// Membangun grid menu dengan penanganan kondisi loading, error, dan empty.
  Widget _buildMenuGrid(MenuProvider menuProvider, CartProvider cartProvider) {
    if (menuProvider.isLoading) {
      return const LoadingView(message: 'Memuat katalog menu...');
    }
    if (menuProvider.error != null) {
      return ErrorStateView(
        message: menuProvider.error!,
        onRetry: menuProvider.loadMenus,
      );
    }

    final items = menuProvider.filteredItems;
    if (items.isEmpty) {
      return const EmptyStateView(
        icon: Icons.restaurant_menu,
        title: 'Menu Kosong',
        subtitle: 'Belum ada menu pada kategori ini.',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 210,
        childAspectRatio: 0.78,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return MenuCard(
          item: item,
          onAdd: () => cartProvider.addItem(item),
        );
      },
    );
  }
}

/// Banner informasi di bagian atas katalog yang menunjukkan status Happy Hour.
class _HappyHourBanner extends StatelessWidget {
  final DateTime effectiveTime;
  final bool isHappyHour;
  final bool isSimulated;

  const _HappyHourBanner({
    required this.effectiveTime,
    required this.isHappyHour,
    required this.isSimulated,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // Sesuaikan warna latar & teks agar tetap kontras di Light Mode maupun Dark Mode.
    final bgColor = isHappyHour
        ? Colors.deepOrange.shade50
        : colorScheme.surfaceContainerHighest;
    final textColor = isHappyHour
        ? Colors.deepOrange.shade900
        : colorScheme.onSurfaceVariant;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      color: bgColor,
      child: Row(
        children: [
          Icon(
            isHappyHour ? Icons.local_offer : Icons.schedule,
            size: 18,
            color: textColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isHappyHour
                  ? 'Happy Hour Aktif (15:00-17:00): Diskon 20% semua Minuman!'
                  : 'Jam Transaksi: ${AppFormatters.timeOnly(effectiveTime)} (Happy Hour: 15:00-17:00)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: isHappyHour ? FontWeight.bold : FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
          // Penanda kecil jika waktu transaksi sedang disimulasikan.
          if (isSimulated)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: textColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Simulasi',
                style: TextStyle(fontSize: 10, color: textColor),
              ),
            ),
        ],
      ),
    );
  }
}

/// Deretan [ChoiceChip] untuk memfilter katalog berdasarkan kategori menu.
class _CategoryFilterBar extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;

  const _CategoryFilterBar({
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    const categories = ['Semua', 'Makanan', 'Minuman'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Row(
        children: categories.map((cat) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(cat),
              selected: selected == cat,
              onSelected: (_) => onSelect(cat),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Bar ringkasan keranjang di bagian bawah layar untuk tampilan mobile/sempit.
class _MobileCartBar extends StatelessWidget {
  final int totalQty;
  final int totalAmount;
  final VoidCallback onTap;

  const _MobileCartBar({
    required this.totalQty,
    required this.totalAmount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.shopping_cart_outlined),
                  const SizedBox(width: 8),
                  Text('Keranjang ($totalQty item)'),
                ],
              ),
              Text(
                AppFormatters.rupiah(totalAmount),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Panel keranjang lengkap berisi daftar item, mode pesanan, rincian harga, dan tombol bayar.
class _CartPanel extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController customerController;
  final TextEditingController tableController;
  final bool isCheckingOut;
  final ScrollController? scrollController;
  final VoidCallback onCheckout;

  const _CartPanel({
    required this.formKey,
    required this.customerController,
    required this.tableController,
    required this.isCheckingOut,
    required this.onCheckout,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final pricing = cart.pricing;

    return Column(
      children: [
        // Header keranjang: jumlah item dan tombol kosongkan.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Keranjang (${cart.totalQty})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              if (!cart.isEmpty)
                TextButton.icon(
                  onPressed: cart.clearCart,
                  icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                  label: const Text('Kosongkan'),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        // Daftar item yang sedang ada di keranjang (atau empty state).
        Expanded(
          child: cart.isEmpty
              ? const EmptyStateView(
                  icon: Icons.shopping_cart_outlined,
                  title: 'Keranjang Kosong',
                  subtitle: 'Pilih menu dari katalog untuk mulai memesan.',
                )
              : ListView.separated(
                  controller: scrollController,
                  itemCount: cart.items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    final id = item.menuItem.id ?? 0;
                    return CartItemTile(
                      item: item,
                      onIncrement: () => cart.incrementQty(id),
                      onDecrement: () => cart.decrementQty(id),
                      onRemove: () => cart.removeItem(id),
                    );
                  },
                ),
        ),
        const Divider(height: 1),
        // Bagian bawah panel: mode pesanan, input nomor meja, rincian pembayaran, tombol bayar.
        Padding(
          padding: const EdgeInsets.all(12),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Pilihan mode pesanan: Take Away, Dine In, atau Pesanan Meja.
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'Take Away',
                      label: Text('Take Away'),
                      icon: Icon(Icons.takeout_dining_outlined),
                    ),
                    ButtonSegment(
                      value: 'Dine In',
                      label: Text('Dine In'),
                      icon: Icon(Icons.restaurant_outlined),
                    ),
                    ButtonSegment(
                      value: 'Pesanan Meja',
                      label: Text('Meja'),
                      icon: Icon(Icons.table_restaurant_outlined),
                    ),
                  ],
                  selected: {cart.modePesanan},
                  onSelectionChanged: (selection) {
                    cart.setModePesanan(selection.first);
                  },
                ),
                // Input Nama Customer (wajib diisi untuk semua mode pesanan).
                const SizedBox(height: 10),
                TextFormField(
                  controller: customerController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Customer *',
                    hintText: 'Contoh: Budi',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: cart.setNamaCustomer,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama customer wajib diisi';
                    }
                    return null;
                  },
                ),
                // Input Nomor Meja hanya tampil ketika mode Pesanan Meja aktif.
                if (cart.modePesanan == 'Pesanan Meja') ...[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: tableController,
                    decoration: const InputDecoration(
                      labelText: 'Nomor Meja *',
                      hintText: 'Contoh: 05 atau A2',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: cart.setNomorMeja,
                    validator: (value) {
                      if (cart.modePesanan == 'Pesanan Meja' &&
                          (value == null || value.trim().isEmpty)) {
                        return 'Nomor meja wajib diisi';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 12),
                // Rincian perhitungan harga real-time.
                _PricingBreakdown(pricing: pricing),
                const SizedBox(height: 12),
                // Tombol utama untuk menyimpan transaksi.
                FilledButton.icon(
                  onPressed: (cart.isEmpty || isCheckingOut) ? null : onCheckout,
                  icon: isCheckingOut
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.point_of_sale),
                  label: Text(
                    isCheckingOut ? 'Menyimpan...' : 'Bayar & Simpan Pesanan',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Komponen ringkasan rincian pembayaran (subtotal, diskon, pajak, dan total akhir).
class _PricingBreakdown extends StatelessWidget {
  final PricingResult pricing;

  const _PricingBreakdown({required this.pricing});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _row('Subtotal Awal', AppFormatters.rupiah(pricing.subtotalAwal)),
        if (pricing.diskonB2G1 > 0)
          _row(
            'Diskon Beli 2 Gratis 1',
            '- ${AppFormatters.rupiah(pricing.diskonB2G1)}',
            valueColor: Colors.deepOrange,
          ),
        if (pricing.diskonHappyHour > 0)
          _row(
            'Diskon Happy Hour (20%)',
            '- ${AppFormatters.rupiah(pricing.diskonHappyHour)}',
            valueColor: Colors.deepOrange,
          ),
        _row(
          'Subtotal Setelah Diskon',
          AppFormatters.rupiah(pricing.subtotalSetelahDiskon),
        ),
        _row('Pajak (10%)', AppFormatters.rupiah(pricing.pajak)),
        const Divider(height: 12),
        _row(
          'Total Akhir',
          AppFormatters.rupiah(pricing.total),
          isBold: true,
        ),
      ],
    );
  }

  /// Helper untuk menampilkan satu baris label dan nominal pada rincian harga.
  Widget _row(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    final style = TextStyle(
      fontSize: isBold ? 15 : 13,
      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(
            value,
            style: style.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}
