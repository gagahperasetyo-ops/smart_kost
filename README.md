# Smart Kost

## Menjalankan di VS Code
Perlu Flutter 3.27 atau lebih baru dan ekstensi Flutter di VS Code.

1. Ekstrak ZIP, buka folder `smart_kost` di VS Code.
2. Di terminal:

       flutter create . --platforms=android,ios --project-name smart_kost
       flutter pub get
       flutter analyze
       flutter test

   Perintah pertama membuat folder `android/` dan `ios/`.
3. Untuk iOS, tambahkan di `ios/Runner/Info.plist` (di dalam `<dict>`):

       <key>NSPhotoLibraryUsageDescription</key>
       <string>Memilih foto bukti transfer</string>

4. Pilih emulator/perangkat lalu tekan F5. Build iOS memerlukan macOS dan Xcode.

## Akun demo
| Peran    | Username | Password    |
|----------|----------|-------------|
| Admin    | admin    | admin123    |
| Penghuni | budi     | penghuni123 |
| Penghuni | siti     | penghuni123 |

Akun baru bisa login dengan email, atau username (bagian email sebelum @).

## Struktur
    lib/
      main.dart            titik masuk dan pemilihan halaman per peran
      theme.dart           warna dan gaya
      models.dart          data user dan status
      utils.dart           format rupiah, tanggal, CSV
      state/app_state.dart state dan penyimpanan lokal
      widgets/common.dart  komponen bersama
      screens/             login, daftar, penghuni, admin

## Batasan (versi prototipe)
- Data tersimpan di satu perangkat. Bukti dari HP penghuni TIDAK sampai ke HP admin.
  Untuk itu perlu backend (misalnya Firebase atau Supabase).
- Login lokal tidak aman untuk produksi. Hapus akun demo dan pakai autentikasi server.
- QRIS hanya contoh. Ganti dengan QRIS resmi atau payment gateway.
