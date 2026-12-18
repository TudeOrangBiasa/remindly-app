![Remindly](assets/images/remindly_logo_horizontal.png)

# Remindly

**Remindly** adalah aplikasi pengingat tugas kuliah offline-first untuk Android yang membantu mahasiswa mencatat mata kuliah, memantau tenggat waktu tugas, dan menjaga progres belajar harian tanpa koneksi internet atau akun cloud.

Seluruh data tersimpan aman secara lokal di perangkat menggunakan SQLite (`sqflite`) dengan antarmuka bersih bergaya Liquid Glass, dukungan tema terang dan gelap (OKLCH), serta gestur cepat untuk produktivitas harian.

## Tampilan Aplikasi

| Beranda | Daftar Tugas | Mata Kuliah |
| :---: | :---: | :---: |
| ![Beranda](.github/screenshots/pr-rem18/after-01-beranda.png) | ![Daftar Tugas](.github/screenshots/pr-rem18/after-02-daftar-tugas.png) | ![Mata Kuliah](.github/screenshots/pr-rem18/after-03-matkul-stacked.png) |

## Fitur Produk

1. **Beranda & Progres Hari Ini.** Menampilkan ringkasan progres tugas harian dalam kartu donat, carousel mata kuliah aktif, dan 3 tugas terdekat agar prioritas hari ini langsung terlihat.
2. **Manajemen Tugas Lengkap.** Tambah, ubah, dan pantau tugas berdasarkan mata kuliah, tanggal deadline, serta tingkat prioritas (`Rendah`, `Sedang`, `Tinggi`). Tugas H-1 ditandai badge oranye (`Besok`) dan tugas lewat tenggat ditandai badge merah (`Terlambat`).
3. **Filter Cepat & Detail Mata Kuliah.** Saring daftar tugas lewat tab `Semua`, `Aktif`, `Selesai`, dan `Terlambat`, atau buka halaman detail tiap mata kuliah untuk melihat progres khusus per kelas.
4. **Pencarian Judul.** Kolom pencarian di daftar tugas menyaring berdasarkan judul langsung di database, huruf besar kecil tidak berpengaruh dan simbol pencarian diperlakukan sebagai teks biasa.
5. **Pengingat H-1.** Notifikasi lokal mengingatkan satu hari sebelum deadline, dengan izin yang diminta secara kontekstual saat dibutuhkan.
6. **Tur Onboarding.** Pada pembukaan pertama, tur terpandu menyorot fitur satu per satu di atas aplikasi asli, dari kartu progres sampai arsip, pulihkan, dan hubungan mata kuliah dengan tugasnya. Lewati tur selalu tersedia dan langkah pembuatan mata kuliah pertama boleh dilewati.
7. **Arsip & Riwayat 30 Hari.** Tugas dan mata kuliah yang diarsipkan dapat dipulihkan kapan saja, dan aktivitas selesai atau hapus tercatat di halaman `Arsip & Riwayat`.
8. **Tema Terang & Gelap.** Beralih cepat antara mode terang dan mode gelap dari tombol tema di header.

## Gestur & Interaksi

1. **iOS-style Tab Scrubbing.** Tahan dan geser horizontal pada dock navigasi bawah atau segmented filter untuk berpindah tab secara halus dengan umpan balik haptik, lalu lepas untuk membuka halaman tujuan.
2. **Swipe Kartu Tugas & Arsip.** Geser kanan untuk menandai tugas selesai (atau mengembalikan tugas selesai ke daftar aktif), dan geser kiri untuk menghapus dengan konfirmasi aman. Pada halaman Arsip, geser kanan memulihkan item secara instan.
3. **Hold Kontekstual.** Tahan kartu mata kuliah untuk membuka form ubah mata kuliah (ketuk biasa untuk masuk ke detail), dan tahan kartu tugas untuk langsung masuk ke mode multi-select.
4. **Drag-to-Dismiss Sheet.** Tarik handle atau header form ke bawah untuk menutup lembar tambah/ubah dengan cepat.

## Unduh Aplikasi

Unduh berkas APK rilis terbaru langsung dari halaman [GitHub Releases](https://github.com/TudeOrangBiasa/remindly-app/releases), lalu instal di perangkat Android Anda.

## Pengembangan Lokal

Aplikasi ini dibangun menggunakan Flutter `3.47.0` (dikunci di [.fvmrc](.fvmrc)) dan Dart SDK `^3.13.0` dengan `sqflite`, `material_3_expressive`, dan `intl`.

1. Aktifkan Flutter `3.47.0` melalui FVM dan pasang dependensi:
   ```bash
   fvm use 3.47.0
   export PATH="$HOME/fvm/versions/3.47.0/bin:$PATH"
   flutter pub get
   ```
2. Verifikasi format, analisis statis, dan seluruh test suite:
   ```bash
   dart format --set-exit-if-changed .
   flutter analyze --fatal-infos --fatal-warnings
   flutter test
   ```
3. Bangun APK rilis atau jalankan langsung di perangkat:
   ```bash
   flutter build apk --release
   ```

## Dokumentasi Teknis

1. [docs/srs.md](docs/srs.md): spesifikasi kebutuhan dan cakupan produk v1.
2. [docs/peta-jalan.md](docs/peta-jalan.md): peta jalan pengembangan dan riwayat tiket `REM-xx`.
3. [docs/specs/](docs/specs/): kontrak teknis database, navigasi, sistem desain, mata kuliah, tugas, dan beranda.
4. [docs/e2e-local.md](docs/e2e-local.md): panduan pengujian E2E lokal menggunakan Maestro.
5. [CONTRIBUTING.md](CONTRIBUTING.md): aturan kontribusi dan gerbang CI pull request.
6. [docs/release.md](docs/release.md): kebijakan rilis, alasan tanpa environment staging, dan checklist rilis.
