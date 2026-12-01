# Spec 02 Navigasi & Struktur Halaman

Acuan SRS 2.2, 3.3 sampai 3.5, serta baseline Figma `docs/design/screens/01` sampai `22`.

## Halaman Utama (Root Dock)

1. Beranda (`01`, `06`, `21`): ringkasan `HeroProgressCard` (donut persen, hitungan belum, hitungan terlambat), carousel horizontal `CourseSummaryCard`, dan 3 `TaskCard` deadline terdekat.
2. Tugas (`02`, `05`, `11`, `16`, `22`): `SegmentedPillTrack` 4 tab (`Semua`, `Aktif`, `Selesai`, `Terlambat`), daftar tugas urut deadline menaik, swipe kanan selesai dan swipe kiri hapus, serta mode multi-select lewat tombol `Opsi`.
3. Mata Kuliah (`03`, `13`, `17`, `20`): Stacked Wallet Cards dengan progress bar `5px` dan pill `X Selesai`, plus mode multi-select lewat tombol `Opsi`.

## Halaman Sekunder & Sheet

1. Tambah dan Ubah Tugas (`04`, `10`, `14`): bottom sheet dengan `Form`, `TextFormField` validator, `Deskripsi (opsional)`, `ChoicePill` mata kuliah, `SegmentedPillTrack` `Deadline` (`Hari ini | Besok`) plus tombol `Tanggal` menuju `CalendarModal` (`09`), dan `SegmentedPillTrack` `Prioritas` (`Rendah | Sedang | Tinggi`, default `Sedang`).
2. Tambah dan Ubah Mata Kuliah (`08`, `15`): bottom sheet dengan `Form`, nama wajib unik, dosen opsional, `ChoicePill` hari kuliah, dan `Warna kartu` (`orange`, `blue`, `green`, `indigo`).
3. Detail Mata Kuliah (`07`): header kembali ke root, ringkasan `X dari Y tugas selesai`, dan daftar tugas milik mata kuliah tersebut.
4. Arsip & Riwayat (`18`, `19`): halaman terpisah dari ikon `Riwayat` pada `HeaderActionGroup`, berisi tab `Arsip` (restore/hapus item terarsip dengan badge tipe `Tugas` atau `Mata Kuliah`) dan tab `Riwayat` (log aktivitas 30 hari).

## Navigasi

1. Root memakai `FloatingDock` pill 3 destinasi (`Beranda`, `Tugas`, `Matkul`) sejajar dengan `SquircleFAB` (`+`) di kanan, mengikuti margin horizontal `20px` dan gap `12px`.
2. Detail dan halaman Arsip/Riwayat dibuka via push, kembali membawa hasil refresh.
3. Empty state memakai card penuh selebar margin `20px` dengan CTA utama.

## Bukti Selesai

1. Navigasi seluruh halaman utama dan sekunder berjalan tanpa error.
2. `flutter analyze --fatal-infos --fatal-warnings` nol issue.
3. Screenshot device E2E dilampirkan di PR UI dan dibandingkan 1:1 dengan `docs/design/screens/`.
