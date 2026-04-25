# Glowly BeautyMobile

Glowly Beauty adalah aplikasi e-commerce produk kecantikan yang dikembangkan sebagai pemenuhan tugas Mata Kuliah PABP. Aplikasi ini dibangun menggunakan Flutter dengan fokus pada performa, keamanan komunikasi data, dan pengalaman pengguna.
Aplikasi mobile e-commerce kecantikan dengan role-based access (Admin & User).

**Framework**: Flutter (Android Platform).
**Data Source**: Integrasi REST API (Backend UTS) dengan implementasi **JWT (JSON Web Token)** untuk keamanan.
**State Management**: Implementasi penuh menggunakan **Provider**.
**UI/UX**: Mengimplementasikan *Three-State UI* (Loading, Error, dan Success) pada setiap halaman.

## Fitur Tambahan (Implementasi CRUD)
Aplikasi ini telah mengimplementasikan fitur tambahan untuk meningkatkan kualitas:
- **Manajemen Keranjang (CRUD)**: Pengguna dapat menambah, melihat, mengupdate jumlah, hingga menghapus item dari keranjang yang tersinkronisasi dengan API.
- **Responsive Layout**: Antarmuka yang dioptimalkan untuk berbagai ukuran layar perangkat mobile.
- **Autentikasi Aman**: Login dan registrasi yang tersinkronisasi dengan backend menggunakan token JWT.

## Tech Stack
- **Framework**: Flutter (Dart)
- **State Management**: Provider
- **Networking**: HTTP Package (dengan JWT interceptor)
- **Backend API**: Laravel (RESTful API)
- **Version Control**: Git & GitHub

## Fitur Utama
- **Authentication**: Login dan registrasi pengguna.
- **Product Catalog**: Menampilkan daftar produk dengan detail.
- **Cart System**: Menambah, mengurangi, dan menghapus barang dari keranjang.
- **Responsive UI**: Tampilan yang nyaman untuk mobile.

## Cara Menjalankan
1. Clone repository ini:
   `git clone https://github.com/ailoys10/glowly-beauty-mobile.git`
2. Masuk ke folder proyek:
   `cd glowly-beauty-mobile`
3. Jalankan aplikasi:
   `flutter run`

Sipa Nurul Azizah - 
