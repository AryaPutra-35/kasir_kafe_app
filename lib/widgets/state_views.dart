// =============================================================================
// File: lib/widgets/state_views.dart
// Fungsi: Kumpulan widget reusable untuk menampilkan 3 kondisi umum data UI:
//         1. [LoadingView]    -> saat data sedang dimuat.
//         2. [EmptyStateView] -> saat data kosong / belum tersedia.
//         3. [ErrorStateView] -> saat terjadi kegagalan memuat data.
// =============================================================================

import 'package:flutter/material.dart';

/// Widget indikator loading terpusat dengan pesan singkat.
class LoadingView extends StatelessWidget {
  /// Teks keterangan yang ditampilkan di bawah indikator putar.
  final String message;

  /// Konstruktor [LoadingView].
  const LoadingView({
    super.key,
    this.message = 'Memuat data...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Indikator progres melingkar bawaan Material.
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          // Pesan status pemuatan.
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

/// Widget tampilan kosong (empty state) dengan ikon, judul, subjudul, dan aksi opsional.
class EmptyStateView extends StatelessWidget {
  /// Ikon besar representasi kondisi kosong.
  final IconData icon;

  /// Judul utama kondisi kosong.
  final String title;

  /// Penjelasan singkat atau arahan untuk pengguna.
  final String subtitle;

  /// Tombol aksi opsional (misalnya tombol tambah menu).
  final Widget? action;

  /// Konstruktor [EmptyStateView].
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            // Tampilkan tombol aksi jika disediakan oleh pemanggil.
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Widget tampilan error (error state) dengan pesan kesalahan dan tombol coba lagi.
class ErrorStateView extends StatelessWidget {
  /// Deskripsi pesan error yang akan ditampilkan.
  final String message;

  /// Callback opsional ketika pengguna menekan tombol "Coba Lagi".
  final VoidCallback? onRetry;

  /// Konstruktor [ErrorStateView].
  const ErrorStateView({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 64, color: colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'Terjadi Kesalahan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            // Tampilkan tombol muat ulang jika callback onRetry diberikan.
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
