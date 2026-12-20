# Kasir Kafe App (Pemesanan Menu Kafe)

**Nama:** I Nyoman Arya Putra Yasa  
**NIM:** 2401020066

## Deskripsi Fitur
Aplikasi **Kasir Kafe** adalah aplikasi Point of Sale (POS) berbasis Flutter untuk pemesanan menu makanan dan minuman kafe dengan penyimpanan lokal persisten (`sqflite`) dan manajemen state menggunakan `Provider`.

### Fitur Utama
1. **Layar Kasir / Katalog & Keranjang:**
   - Filter kategori (`Semua`, `Makanan`, `Minuman`).
   - Indikator visual promo **Beli 2 Gratis 1**.
   - Keranjang belanja dengan kontrol tambah/kurang (`+`/`-`) dan hapus item.
   - Mode pesanan **Take Away** dan **Pesanan Meja** (dengan input nomor meja tervalidasi).
   - Simulasi jam transaksi (opsional) untuk menguji promo **Happy Hour (15.00–17.00)**.
   - Rincian pembayaran real-time (Subtotal Awal, Diskon B2G1, Diskon Happy Hour, Subtotal Setelah Diskon, Pajak 10%, Total Akhir).
2. **Layar Manajemen Menu (CRUD):**
   - Tambah, lihat, ubah, dan hapus data menu dengan validasi form.
   - Dilengkapi *initial seed data* saat database pertama kali dibuat.
3. **Layar Riwayat Pesanan:**
   - Menampilkan seluruh transaksi tersimpan lengkap dengan waktu transaksi, mode pesanan / nomor meja, daftar item, rincian diskon, pajak, dan total.
4. **Layar Menu Terlaris (Best Seller):**
   - Rekapitulasi peringkat menu paling laku berdasarkan akumulasi kuantitas terjual dan total omzet.

### Aturan Bisnis Perhitungan Harga (`PricingService`)
1. **Promo Beli 2 Gratis 1 (Dihitung Lebih Dulu):** Setiap kelipatan 3 porsi dari item bertanda promo mendapatkan 1 porsi gratis.
2. **Promo Happy Hour (Dihitung Setelah B2G1):** Berlaku pukul `15:00`–`17:00`, memberikan diskon **20%** khusus kategori **Minuman** dari nilai setelah diskon B2G1.
3. **Pajak 10%:** Dihitung 10% dari subtotal setelah semua diskon dan dibulatkan ke rupiah terdekat (`.round()`).
4. **Total Akhir:** `subtotalSetelahDiskon + pajak`.

## Cara Menjalankan Aplikasi
1. Pastikan Flutter SDK stable terbaru sudah terpasang.
2. Masuk ke direktori proyek dan unduh dependensi:
   ```bash
   flutter pub get
   ```
3. Jalankan unit test:
   ```bash
   flutter test
   ```
4. Jalankan analisis kode:
   ```bash
   flutter analyze
   ```
5. Jalankan aplikasi di emulator atau perangkat:
   ```bash
   flutter run
   ```

## Screenshot Aplikasi

1. **Layar Kasir / Katalog & Keranjang**  
   <img width="220" height="489" alt="Screenshot_20261220_172001" src="https://github.com/user-attachments/assets/2ff45a79-772b-4604-81d8-1c335d527544" />

3. **Layar Manajemen Menu (CRUD)**  
   <img width="220" height="489" alt="Screenshot_20261220_172021" src="https://github.com/user-attachments/assets/ef2435d7-5a48-4c64-a2b4-b5972cff61ce" />

4. **Layar Riwayat Pesanan**  
   <img width="220" height="489" alt="Screenshot_20261220_172030" src="https://github.com/user-attachments/assets/5a8b3ed4-363e-40ad-a8a7-8cada992e310" />

5. **Layar Menu Terlaris (Best Seller)**  
   <img width="220" height="489" alt="Screenshot_20261220_172045" src="https://github.com/user-attachments/assets/31a980b4-7ab3-41f0-a341-ca1500d24f44" />

