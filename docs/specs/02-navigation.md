# Spec 02 Navigasi

Acuan SRS 2.2 dan 3.3 sampai 3.5.

## Halaman

1. Beranda: hitungan belum selesai, 3 deadline terdekat, hitungan terlambat.
2. Daftar: sorting deadline menaik, filter Semua Aktif Selesai Terlambat, badge oranye Besok dan merah terlambat belum selesai.
3. Tambah atau Ubah: bottom sheet dengan Form plus TextFormField validator, aturan di Spec 05.
4. Detail Matkul: list tugas satu matkul plus hitungan contoh 3 dari 5 selesai.
5. Matkul: CRUD matkul.
6. Arsip & Riwayat: dibuka dari tombol Riwayat di Daftar, Matkul, dan Detail Matkul, aturan di Spec 06.

## Navigasi

1. Root memakai FloatingDock 3 destinasi: Beranda, Tugas, Mata Kuliah, plus tombol Tambah. Saat mode pilih, dock diganti bar Arsipkan dan Hapus.
2. Detail serta Arsip & Riwayat dibuka via push, form via bottom sheet, kembali memuat ulang daftar.
3. Empty state jelas di tiap list kosong.

## Bukti selesai

1. Navigasi semua halaman di atas tanpa error.
2. `flutter analyze` nol warning.
3. Screenshot tiap halaman dilampirkan di PR UI.
