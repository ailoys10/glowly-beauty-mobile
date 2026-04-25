# Glowly Beauty - Flutter App (v2.0)

Aplikasi mobile e-commerce kecantikan dengan role-based access (Admin & User).

## Struktur Project (24 file)

```
lib/
├── main.dart
├── config/
│   ├── app_config.dart       ← URL backend (EDIT INI)
│   └── app_theme.dart        ← Tema warna pink
├── models/
│   ├── user_model.dart
│   ├── product_model.dart
│   ├── cart_model.dart       ← Model keranjang
│   └── api_exception.dart
├── services/
│   ├── auth_service.dart     ← Login + JWT storage
│   └── product_service.dart  ← CRUD + image upload
├── providers/
│   ├── auth_provider.dart    ← State auth
│   ├── product_provider.dart ← State produk
│   └── cart_provider.dart    ← State keranjang (NEW)
├── screens/
│   ├── splash_screen.dart    ← Auto cek JWT
│   ├── login_screen.dart     ← Form login
│   ├── main_screen.dart      ← Bottom nav (NEW)
│   ├── home_screen.dart      ← Daftar produk
│   ├── product_detail_screen.dart
│   ├── product_form_screen.dart  ← Image picker (NEW)
│   ├── cart_screen.dart      ← Keranjang (NEW)
│   └── profile_screen.dart   ← Profil (NEW)
├── widgets/
│   ├── product_card.dart     ← Card + cart button
│   ├── state_widgets.dart    ← Loading/error/empty
│   └── custom_text_field.dart
└── utils/
    └── snackbar_helper.dart
```

## Fitur per Role

### 👑 Admin (admin@glowly.com / admin123)
- Lihat semua produk
- Tambah produk (foto dari Galeri / Kamera / URL)
- Edit produk
- Hapus produk
- Halaman Profil

### 👤 User (user@glowly.com / user123)
- Lihat semua produk
- Tambah ke Keranjang langsung dari card produk
- Halaman Keranjang (qty +/-, hapus, checkout)
- Halaman Profil

## Setup

1. Edit `lib/config/app_config.dart`:
   - HP fisik: `http://192.168.x.x:3000` (IP laptop kamu)
2. `flutter pub get`
3. Jalankan backend: `node index.js`
4. `flutter run -d <device_id>`

## Permission Android (image_picker)
Otomatis ditambahkan oleh package image_picker.
