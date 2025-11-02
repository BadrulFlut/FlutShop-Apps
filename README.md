# Base Project - Product Management Mobile App

Aplikasi mobile Flutter untuk manajemen produk dan user dengan fitur authentication, CRUD produk, dan manajemen user (admin).

## 📋 Prerequisites

Sebelum menjalankan project ini, pastikan sudah terinstall:

- ✅ **Flutter SDK** (3.x atau lebih baru)
  ```bash
  flutter --version
  ```
- ✅ **Dart SDK** (terinstall bersama Flutter)
- ✅ **Android Studio** atau **VS Code** dengan Flutter extension
- ✅ **Backend API** sudah berjalan (lihat dokumentasi API di [GitHub Repository](https://github.com/BadrulFlut/Product-Management-Test))

## 🚀 Setup Project

### 1. Clone atau Masuk ke Folder Project

```bash
cd base_project
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Konfigurasi API Endpoint

Buka file `lib/config/env_config.dart` dan sesuaikan `baseUrl` dengan URL backend API Anda:

```dart
class EnvConfig {
  static const String _baseUrlDev = 'http://10.175.61.73:32112';  // Ganti dengan URL backend Anda
}
```

**Catatan:**

- Jika menggunakan **Android Emulator**: gunakan `http://10.0.2.2:32112`
- Jika menggunakan **iOS Simulator**: gunakan `http://localhost:32112` atau `http://127.0.0.1:32112`
- Jika menggunakan **Device fisik**: gunakan IP komputer Anda (contoh: `http://192.168.1.100:32112`)
- Pastikan backend API sudah berjalan di port yang sesuai

### 4. Setup Backend API

Pastikan backend API sudah berjalan. Untuk dokumentasi lengkap setup backend, lihat:

- 📖 [Backend API Documentation](https://github.com/BadrulFlut/Product-Management-Test)

**Quick Setup Backend:**

```bash
# Clone repository backend
git clone https://github.com/BadrulFlut/Product-Management-Test.git
cd Product-Management-Test

# Ikuti instruksi di README.md backend untuk setup
# Pastikan MongoDB sudah running
# Jalankan backend API (biasanya di port 32112)
```

## ▶️ Menjalankan Project

### Run di Android

```bash
flutter run
```

Atau jalankan device spesifik:

```bash
# List available devices
flutter devices

# Run di device tertentu
flutter run -d <device-id>
```

### Run di iOS (macOS only)

```bash
flutter run
```

### Build APK (Android)

```bash
flutter build apk --release
```

APK akan tersimpan di `build/app/outputs/flutter-apk/app-release.apk`

## 📱 Fitur Aplikasi

### Authentication

- Login
- Register
- Auto-login dengan token
- Logout

### User Features

- Beranda dengan daftar produk
- Pencarian produk
- Detail produk
- Daftar produk dengan filter dan sort

### Admin Features

- Manajemen produk (CRUD)
- Manajemen user (CRUD)
- Upload gambar produk
- Filter dan sort produk/user

## 🏗️ Struktur Project

```
lib/
├── config/           # Konfigurasi (API endpoint, env)
├── models/           # Data models
├── services/         # API services
├── repositories/     # Data repositories
├── providers/        # State management (Provider)
├── views/            # UI Screens
│   ├── auth/        # Authentication screens
│   ├── home/        # Home screen
│   ├── product/     # Product screens
│   ├── user/        # User management screens
│   ├── settings/    # Settings screen
│   └── widgets/     # Reusable widgets
├── routes/           # Navigation routing
├── theme/            # Theme configuration
└── utils/            # Utility functions
```

## ⚙️ Konfigurasi Tambahan

### Android Permissions

File `android/app/src/main/AndroidManifest.xml` sudah dikonfigurasi untuk:

- Internet access
- Camera access
- Storage access (untuk upload gambar)

## 🔧 Troubleshooting

### Error: Connection timeout

- Pastikan backend API sudah berjalan
- Cek URL di `env_config.dart` sudah benar
- Untuk Android emulator, gunakan `10.0.2.2` bukan `localhost`

### Error: PlatformException (ImagePicker)

- Pastikan permission sudah diberikan di AndroidManifest.xml
- Restart aplikasi setelah mengubah permissions

### Error: Build failed

- Jalankan `flutter clean`
- Jalankan `flutter pub get` lagi
- Pastikan Flutter SDK version compatible

## 📚 Dependencies Utama

- `provider` - State management
- `go_router` - Navigation
- `http` - HTTP client
- `shared_preferences` - Local storage
- `image_picker` - Image selection
- `flutter_markdown` - Markdown rendering
- `intl` - Internationalization & formatting
- `phosphor_flutter` - Icons

## 📝 Catatan Penting

1. **API Endpoint**: Pastikan backend API berjalan sebelum menjalankan aplikasi
2. **Token Storage**: Token disimpan di `SharedPreferences`, akan otomatis digunakan untuk request API
3. **Image Upload**: Endpoint upload image di konfigurasi di `env_config.dart`
4. **Admin Access**: Fitur admin hanya bisa diakses oleh user dengan role `admin` atau `super_admin`

## 🔗 Referensi

- Backend API: [https://github.com/BadrulFlut/Product-Management-Test](https://github.com/BadrulFlut/Product-Management-Test)
- Flutter Documentation: [https://flutter.dev/docs](https://flutter.dev/docs)

---
