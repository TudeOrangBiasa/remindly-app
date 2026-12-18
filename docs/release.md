# Rilis dan Lingkungan

## Kenapa tidak ada staging environment

Remindly adalah aplikasi lokal yang berjalan sepenuhnya offline: data
tersimpan di SQLite lokal, tidak ada backend, akun, atau sinkronisasi
server. Tidak ada layanan yang perlu di-deploy bertahap, jadi tidak
ada environment staging yang berumur panjang. Fungsi staging digantikan
oleh gerbang yang sama yang dipakai sebelum setiap rilis:

1. Perubahan masuk lewat pull request dan wajib lulus CI format,
   analisis statis, seluruh test contract dan widget, serta pemindaian
   keamanan.
2. Sesudah merge ke `main`, APK debug dipasang ke perangkat fisik dan
   flow Maestro smoke dan tasks dijalankan sampai hijau. Perangkat
   fisik berperan sebagai lingkungan uji pra-produksi yang sebenarnya.
3. Rilis dibuat dari tag versi di `main` dan dilampirkan sebagai APK
   pada GitHub Releases. Tidak ada deployment server di langkah ini.

Risiko rilis langsung ke pengguna dibatasi oleh tiga hal: build
direproduksi dari tag yang tetap, data pengguna lokal tidak dimigrasi
oleh server mana pun, dan rollback cukup memasang ulang APK rilis
sebelumnya.

## Versi

Skema versi mengikuti semver sederhana dengan nomor build yang selalu
naik:

- `1.0.x` untuk perbaikan bug pada fitur yang sudah ada.
- `1.1.x` untuk fitur baru yang tidak merusak data lama.
- Tag Git selalu sama dengan nomor versi, misalnya `v1.1.0`.

## Checklist rilis

1. Naikkan `version` di `pubspec.yaml` dan pastikan nomor build naik.
2. Jalankan `dart format --set-exit-if-changed .`,
   `flutter analyze --fatal-infos --fatal-warnings`, dan `flutter test`
   sampai hijau.
3. Bangun APK debug split per ABI, pasang di perangkat fisik, dan
   jalankan Maestro smoke dan tasks sampai hijau.
4. Bangun APK rilis split per ABI dan pasang sebagai upgrade di atas
   data lama untuk memastikan data pengguna tetap utuh.
5. Buat tag `vX.Y.Z` dari commit rilis dan terbitkan GitHub Release
   dengan catatan perubahan berbahasa Indonesia, lampirkan APK arm64.

## Batasan yang diketahui

- APK rilis saat ini masih ditandatangani dengan debug key sesuai
  catatan di `android/app/build.gradle.kts`. Cukup untuk distribusi
  demo mata kuliah. Keystore rilis khusus harus dibuat sebelum
  rilis publik ke toko aplikasi.
- Sebagian perangkat OEM memblokir alarm persis secara default.
  Aplikasi membuka halaman izin sistem bila perlu dan pengguna
  menyetujuinya secara manual satu kali.
- Tidak ada akun dan pencadangan cloud. Data hanya ada di perangkat
  pengguna.
