# Spec 06 Beranda, Detail Matkul & Arsip/Riwayat

Acuan SRS 3.4, 3.5, 3.6, serta baseline Figma `01`, `06`, `07`, `18`, `19`, `21`.
Pemilik: `lib/pages/home_page.dart`, `lib/pages/course_detail_page.dart`, `lib/pages/archive_history_page.dart`, flow `maestro/flows/home.yaml`.

## Beranda (`01`, `06`, `21`)

1. Header menampilkan `Beranda`, tanggal aktif + jumlah tugas aktif, serta `ThemeToggle` di kanan (`y = 65.0`).
2. `HeroProgressCard`: donut persentase, judul `Progres Hari Ini`, hitungan `X dari Y tugas`, progress bar, pill `N Belum` dan `N Terlambat` (angka `0` tetap tampil), serta ikon lingkaran tren `↗` di pojok kanan atas.
3. Ketika ada data (`01`): section `Mata Kuliah` (`+ Baru`) menampilkan carousel horizontal `CourseSummaryCard` (judul, subtitle `X dari Y tugas`, progress bar + `%`, pill dosen + ikon kalender + tanggal) dan section `Tugas Terdekat` (`Lihat semua ›`) menampilkan maksimal 3 `TaskCard` putih dengan trailing chevron `>` (bila tidak ada badge urgensi).
4. Ketika kosong (`06`): tampilkan card empty state selebar margin `20px` langsung di bawah `HeroProgressCard` tanpa header section `Mata Kuliah` dan `Tugas Terdekat` yang kosong.

## Detail Mata Kuliah (`07`)

1. Header memakai `BackBtn` di kiri, judul matkul (`22px`), dan `HeaderTrailing` (`Opsi | Riwayat` + `ThemeToggle`) di kanan.
2. Kartu ringkasan menampilkan `X dari Y tugas selesai`, badge `Terlambat`, dan daftar tugas khusus matkul tersebut urut deadline menaik.
3. Toggle `TaskCheck` langsung memperbarui hitungan tanpa reload manual.

## Arsip & Riwayat (`18`, `19`)

1. `SegmentedPillTrack` 2 tab (`Arsip`, `Riwayat`) dengan chip filter tipe/aksi.
2. Setiap kartu di `Arsip` (`18`) dan `Riwayat` (`19`) wajib menampilkan badge tipe (`Tugas` atau `Mata Kuliah`) dengan warna berbeda agar jenis item langsung terlihat.

## Bukti Selesai

1. `flutter analyze --fatal-infos --fatal-warnings` dan `flutter test` hijau.
2. Flow Maestro `home.yaml` dan `dark_mode.yaml` hijau, screenshot cocok 1:1 dengan `01`, `06`, `07`, `18`, `19`, `21`.
