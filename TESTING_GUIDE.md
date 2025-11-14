# Panduan Testing Exambro Flutter

Dokumen ini berisi panduan lengkap untuk testing aplikasi Exambro Flutter di perangkat Android dan iOS.

---

## 📋 Daftar Isi

1. [Setup Awal](#setup-awal)
2. [Testing Android](#testing-android)
3. [Testing iOS](#testing-ios)
4. [Test Cases](#test-cases)
5. [Troubleshooting](#troubleshooting)
6. [Catatan Penting](#catatan-penting)

---

## Setup Awal

### Persyaratan

- **Android Device/Emulator** (untuk testing Android)
- **iPhone/iPad** (untuk testing iOS) — memerlukan Mac dengan Xcode
- **Firebase Account** dengan credential yang sudah dikonfigurasi
- **Shortlink s.id** yang sudah dibuat dan testing sudah siap

### Pre-Testing Checklist

- [ ] APK/IPA sudah dibangun
- [ ] Firebase credentials sudah tersimpan di `lib/firebase_options.dart`
- [ ] Shortlink URL sudah diupdate di `lib/exam_webview_page.dart` (ganti `https://s.id/REPLACE_ME`)
- [ ] Perangkat siap untuk testing (USB debugging on untuk Android)

---

## Testing Android

### 1. Build APK

**Development (untuk debugging):**

```powershell
flutter build apk --debug
```

**Release (untuk production/testing akhir):**

```powershell
flutter build apk --release
```

**Output:**

```
build/app/outputs/flutter-apk/app-debug.apk (debug)
build/app/outputs/flutter-apk/app-release.apk (release)
```

### 2. Install ke Perangkat

#### Via USB (Recommended)

**Persyaratan:**

- Perangkat Android terhubung via USB
- USB Debugging aktif di Settings → Developer Options → USB Debugging

**Langkah:**

```powershell
# 1. Cek perangkat terhubung
adb devices

# 2. Install APK
adb install -r build\app\outputs\flutter-apk\app-release.apk

# 3. Jalankan aplikasi
adb shell am start -n com.example.exambro_flutter/.MainActivity
```

#### Manual (tanpa USB)

1. Copy APK ke perangkat (email, cloud storage, USB flash drive, dll)
2. Buka file manager → cari file APK
3. Tap APK → Install
4. Allow installation from unknown sources (jika diminta)

### 3. Run & Test

```powershell
# Jalankan aplikasi di emulator
flutter run

# Atau if perangkat sudah terinstall, buka dari home screen
```

---

## Testing iOS

### Persyaratan

- **Mac dengan Xcode** (tidak bisa di Windows)
- **Apple Developer Account** (untuk signing)
- **Provisioning Profile** di Xcode
- **iPhone/iPad atau iOS Simulator**

### 1. Build IPA

**Di Mac:**

```bash
flutter build ipa --release
```

**Output:**

```
build/ios/ipa/exambro_flutter.ipa
```

### 2. Install ke Perangkat

#### Via Xcode (Paling Mudah)

1. Connect iPhone via USB ke Mac
2. Buka Xcode: `open ios/Runner.xcworkspace`
3. Select target device
4. Press Run (play button) atau `flutter run`

#### Via TestFlight (untuk distribution)

1. Upload IPA ke App Store Connect
2. Invite testers via TestFlight
3. Testers download via TestFlight app di iPhone

#### Via Direct Install (ios-app-installer)

```bash
# Install tool
brew install libimobiledevice

# Install IPA ke device
ideviceinstaller -i build/ios/ipa/exambro_flutter.ipa
```

---

## Test Cases

### Test Case 1: Login

**Objective:** Verifikasi sistem autentikasi Firebase berfungsi

**Steps:**

1. Buka aplikasi Exambro Flutter
2. Masuk ke halaman login
3. Input email peserta yang sudah terdaftar di Firebase
4. Input password yang benar
5. Tap tombol "MASUK UJIAN"

**Expected Result:**

- ✅ Loading indicator muncul
- ✅ Setelah login berhasil, aplikasi menampilkan WebView dengan shortlink
- ✅ Tidak ada error message

**Failure:**

- ❌ Error message: "Pengguna tidak ditemukan" → Check Firebase credentials
- ❌ Error message: "Kombinasi Email dan Kata Sandi salah" → Verify password
- ❌ Loading infinite → Check internet connection & Firebase connectivity

---

### Test Case 2: Kiosk Mode Activation

**Objective:** Verifikasi kiosk mode (lock task) aktif setelah login

**Steps:**

1. Login berhasil (lihat Test Case 1)
2. Coba tekan tombol **Back** di perangkat
3. Coba tekan tombol **Home** di perangkat
4. Coba swipe dari atas untuk buka notifications
5. Coba akses recent apps

**Expected Result:**

- ✅ Tombol Back tidak merespons (tidak keluar dari aplikasi)
- ✅ Tombol Home tidak merespons
- ✅ Gestur notifikasi tidak berfungsi
- ✅ Recent apps tidak bisa diakses
- ⚠️ Aplikasi "terkunci" dalam mode kiosk

**Failure:**

- ❌ Back button berfungsi normal → Native implementation error di MainActivity.kt
- ❌ Bisa keluar dari aplikasi → Check `KioskModeHandler.startKioskMode()`

---

### Test Case 3: Screenshot & Screen Recording Protection

**Objective:** Verifikasi FLAG_SECURE aktif (blokir screenshot/recording)

**Steps:**

1. Login berhasil
2. Coba ambil screenshot (Power + Volume Down di Android)
3. Coba record screen (Settings → Advanced → Screen Recording)

**Expected Result:**

- ✅ Screenshot gagal atau diminta permission (bergantung Android version)
- ✅ Screen recording diblokir
- ✅ Notifikasi: "Cannot take screenshot due to security policy"

**Failure:**

- ❌ Screenshot berhasil diambil → Check `KioskModeHandler.enableScreenSecurity()`
- ❌ Screen recording berfungsi → FLAG_SECURE tidak aktif

---

### Test Case 4: WebView & Shortlink Navigation

**Objective:** Verifikasi shortlink membuka dan navigasi terbatas hanya ke form

**Steps:**

1. Login berhasil
2. Tunggu WebView memuat halaman (dari `sIdUrl`)
3. Verifikasi halaman form terbuka dengan benar
4. Coba klik link eksternal (jika ada)
5. Coba input data di form

**Expected Result:**

- ✅ Shortlink s.id terbuka dan redirect ke Google Form (atau form lain sesuai konfigurasi)
- ✅ Form ditampilkan di WebView dengan baik
- ✅ Link eksternal tidak bisa dibuka (navigation blocked)
- ✅ Form bisa diisi dengan normal

**Failure:**

- ❌ WebView blank atau error → Check URL di `sIdUrl` constant
- ❌ Form tidak terbuka → Verify shortlink URL & network connection
- ❌ Link eksternal terbuka → Update `onNavigationRequest` di `exam_webview_page.dart`

---

### Test Case 5: Form Submission & Auto-Logout Dialog

**Objective:** Verifikasi dialog konfirmasi muncul saat form selesai

**Steps:**

1. Login & WebView sudah menampilkan form
2. Isi semua field form dengan data valid
3. Tap tombol "Submit" atau "Send"
4. Tunggu redirect ke halaman "Thank You" / "Terima Kasih"

**Expected Result:**

- ✅ Setelah submit, halaman redirect ke URL yang berisi `formResponse`
- ✅ Dialog muncul: "Ujian Selesai" dengan pesan "Form sudah dikirim. Keluar dari sesi ujian sekarang?"
- ✅ Dialog memiliki 2 tombol: "Batal" dan "Keluar"

**Failure:**

- ❌ Dialog tidak muncul → Check `onPageFinished` di `exam_webview_page.dart`
- ❌ URL tidak mengandung `formResponse` → Verify form redirect URL

---

### Test Case 6: Logout via Dialog

**Objective:** Verifikasi logout berfungsi setelah konfirmasi

**Sub-case A: Tap "Keluar"**

**Steps:**

1. Dialog sudah muncul (lihat Test Case 5)
2. Tap tombol "Keluar"

**Expected Result:**

- ✅ `KioskModeHandler.stopKioskMode()` dipanggil
- ✅ `KioskModeHandler.disableScreenSecurity()` dipanggil
- ✅ `FirebaseAuth.instance.signOut()` dipanggil
- ✅ Aplikasi kembali ke halaman Login
- ✅ Kiosk mode sudah dinonaktifkan (tombol Back & Home kembali berfungsi)

**Failure:**

- ❌ Aplikasi tidak kembali ke Login → Check `_logout()` method
- ❌ Kiosk mode masih aktif → Check `KioskModeHandler.stopKioskMode()`

**Sub-case B: Tap "Batal"**

**Steps:**

1. Dialog sudah muncul (lihat Test Case 5)
2. Tap tombol "Batal"

**Expected Result:**

- ✅ Dialog ditutup
- ✅ WebView masih menampilkan halaman sebelumnya (thank you page)
- ✅ Tidak ada logout yang terjadi
- ✅ Kiosk mode masih aktif

**Failure:**

- ❌ Aplikasi logout meski Batal ditekan → Check dialog handler logic

---

### Test Case 7: Manual Logout via AppBar Button

**Objective:** Verifikasi tombol exit di AppBar berfungsi

**Steps:**

1. Login berhasil & WebView terbuka
2. Tap tombol "Exit" (ikon X) di pojok kanan AppBar
3. Dialog logout akan muncul (jika form belum selesai)

**Expected Result:**

- ✅ Saat form belum selesai, tombol exit memanggil `_logout()` langsung
- ✅ Aplikasi kembali ke halaman Login
- ✅ Kiosk mode & screenshot protection dinonaktifkan

**Failure:**

- ❌ Tombol exit tidak berfungsi → Check `_logout()` method
- ❌ Kiosk mode masih aktif → Check `stopKioskMode()` implementation

---

### Test Case 8: Network Resilience

**Objective:** Verifikasi aplikasi handle network issues

**Steps:**

1. Login berhasil
2. Matikan WiFi/Mobile Data saat WebView loading
3. Buka browser settings → toggle airplane mode
4. Nyalakan kembali network

**Expected Result:**

- ✅ Aplikasi tidak crash
- ✅ Error message ditampilkan (atau loading indicator terus jalan)
- ✅ Saat network kembali, halaman bisa di-refresh

**Failure:**

- ❌ Aplikasi crash → Add error handling di WebView
- ❌ Halaman blank selamanya → Check network detection logic

---

## Troubleshooting

### Aplikasi tidak bisa install

**Error:** `INSTALL_FAILED_INVALID_APK`

**Solusi:**

```powershell
# Clear cache & rebuild
flutter clean
flutter build apk --release
```

**Error:** `INSTALL_FAILED_CONFLICTING_PACKAGE`

**Solusi:**

```powershell
# Uninstall versi lama terlebih dahulu
adb uninstall com.example.exambro_flutter
adb install build\app\outputs\flutter-apk\app-release.apk
```

---

### Kiosk mode tidak aktif

**Gejala:** Tombol Back & Home masih berfungsi

**Debug steps:**

1. Check logcat:
   ```powershell
   adb logcat | findstr flutter
   ```
2. Cari log: `Kiosk Mode (Lock Task) STARTED`
3. Jika tidak ada → Check `KioskModeHandler.startKioskMode()` di `initState`
4. Verifikasi `MainActivity.kt` method channel implementation

**Solusi:**

- Pastikan method channel name sama: `com.exambro.app/kiosk_mode`
- Verifikasi `startLockTask()` diimplementasikan di native code

---

### WebView blank atau tidak load

**Gejala:** WebView putih/blank setelah login

**Debug steps:**

1. Check JavaScript mode: harus `JavaScriptMode.unrestricted`
2. Check URL di constant `sIdUrl` — pastikan tidak placeholder
3. Check network connection ke URL

**Solusi:**

```dart
// Di lib/exam_webview_page.dart
const String sIdUrl = 'https://s.id/YOUR_ACTUAL_URL'; // Ganti dengan URL sebenarnya
```

---

### Dialog konfirmasi tidak muncul

**Gejala:** Form di-submit tapi dialog tidak muncul

**Debug steps:**

1. Check URL halaman setelah submit mengandung `formResponse`
2. Check `onPageFinished` callback dipanggil
3. Add debug log:
   ```dart
   onPageFinished: (String url) async {
     debugPrint('Page finished: $url'); // Add this
     if (url.contains('formResponse')) {
       // Dialog logic
     }
   },
   ```

**Solusi:**

- Jika form redirect ke URL lain yang tidak mengandung `formResponse`, update detection logic
- Atau gunakan form's actual thank you page URL

---

### Logout tidak bekerja

**Gejala:** Tap "Keluar" tapi tetap di halaman form

**Debug steps:**

1. Check logcat untuk error di `_logout()` method
2. Verifikasi `FirebaseAuth.instance.signOut()` berhasil
3. Check if mounted sebelum navigate

**Solusi:**

```dart
Future<void> _logout() async {
  try {
    await KioskModeHandler.stopKioskMode();
    KioskModeHandler.disableScreenSecurity();
    await FirebaseAuth.instance.signOut();
    if (mounted) { // Add check
      debugPrint('Logout successful');
    }
  } catch (e) {
    debugPrint('Logout error: $e');
  }
}
```

---

## Catatan Penting

### Sebelum Production

- [ ] Ganti `sIdUrl` dengan URL shortlink yang sebenarnya
- [ ] Test dengan kondisi network yang berbeda (WiFi, 3G, 4G, offline)
- [ ] Test dengan berbagai versi Android (API 29+) dan iOS (14+)
- [ ] Verifikasi Firebase credentials sudah benar
- [ ] Setup signing certificate untuk Android release

### Signing APK untuk Production

```powershell
# Buat keystore (jika belum ada)
keytool -genkey -v -keystore ~/key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias key

# Build signed APK
flutter build apk --release
```

### Logging & Debugging

**Enable verbose logging:**

```powershell
flutter run -v
```

**View logcat:**

```powershell
adb logcat | findstr flutter
```

**Check platform channel calls:**

```powershell
adb logcat | findstr com.exambro.app/kiosk_mode
```

---

## Kontak & Support

Jika ada masalah atau pertanyaan, hubungi tim development atau refer ke Flutter documentation:

- [Flutter WebView Documentation](https://pub.dev/packages/webview_flutter)
- [Firebase Auth Documentation](https://firebase.flutter.dev/docs/auth/overview/)
- [Android Kiosk Mode Documentation](https://developer.android.com/work/device-admin-deprecated)

---

**Last Updated:** November 14, 2025  
**Version:** 1.0  
**Status:** Production Ready

---

## CI: Build IPA via GitHub Actions (macOS runner)

Jika Anda tidak punya Mac lokal, Anda dapat menggunakan GitHub Actions untuk membangun IPA di runner macOS. Saya sudah menambahkan contoh workflow di `.github/workflows/build_ios.yml`.

Secrets yang harus ditambahkan pada repository (`Settings -> Secrets -> Actions`):

- `APPLE_P12` : file certificate `.p12` (base64 encoded)
- `P12_PASSWORD` : password untuk file `.p12`
- `PROVISIONING_PROFILE` : provisioning profile `.mobileprovision` (base64 encoded)
- `KEYCHAIN_PASSWORD` : password sementara untuk keychain yang digunakan di runner

Cara menghasilkan nilai base64 di mesin lokal (Mac/Linux/WSL):

```bash
base64 -i ~/path/to/certificate.p12 | pbcopy   # copy to clipboard
base64 -i ~/path/to/profile.mobileprovision | pbcopy
```

Cara kerja workflow:

- Checkout repo
- Setup Flutter di macOS runner
- (Opsional) Decode & import `.p12` ke keychain dan install provisioning profile jika Anda menyediakan secrets
- Jalankan `flutter build ipa` dan menyimpan artifact IPA

Setelah workflow selesai, download artifact `ios-ipa` dari halaman Actions untuk di-install atau di-upload ke TestFlight.

Catatan: untuk upload ke TestFlight Anda tetap membutuhkan Apple Developer account dan akses App Store Connect.
