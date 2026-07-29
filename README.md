# Neakers Mobile (Flutter Client)

Aplikasi mobile transaksi penjualan sepatu modern yang dibangun menggunakan **Flutter (Dart)**. Aplikasi ini dirancang untuk memenuhi standar sertifikasi kompetensi **BNSP Junior Mobile Programmer** dan terhubung secara real-time ke Laravel RESTful API backend.

---

## 🛠️ Tech Stack & Dependencies

*   **Framework:** Flutter SDK (Dart)
*   **State Management:** Provider (`provider`)
*   **API Client:** HTTP Client (`http`, `http_parser`)
*   **Sensor & Perangkat:** 
    *   Geolocator (`geolocator`) - Untuk melacak koordinat GPS pengiriman.
    *   Image Picker (`image_picker`) - Untuk mengambil foto bukti transfer dari kamera/galeri.

---

## 🌟 Fitur Utama (8 Unsur Sertifikasi)

1.  **Splash Screen:** Pemuatan awal aplikasi berlogo dengan transisi otomatis.
2.  **Login & Register (Guest Mode):** Pelanggan dapat masuk sebagai Tamu (*Guest*) untuk melihat katalog produk. Pembelian dan transaksi mewajibkan login akun.
3.  **Katalog Sepatu Dinamis:** Menampilkan produk sepatu lengkap dengan pencarian (*search*) dan filter kategori (*Running, Casual, Sneakers, Basketball*).
4.  **Detail Produk:** Menampilkan info deskripsi sepatu, harga, dan fitur **pilihan ukuran (size)** sebelum masuk keranjang.
5.  **Keranjang Belanja (Cart):** Mengelola item belanjaan secara dinamis (tambah kuantitas, kurangi kuantitas, atau hapus item).
6.  **Form Alamat Pengiriman:** Form input data pembeli (Nama, No HP, Alamat, dan Kurir).
7.  **Deteksi Geolocation (GPS):** Mengambil titik koordinat *latitude* dan *longitude* presisi lokasi rumah pengguna secara otomatis menggunakan GPS perangkat.
8.  **Unggah Bukti Transfer:** Kamera/galeri terintegrasi untuk mengunggah foto resi pembayaran saat checkout.

---

