# Spec 03 Design System & Gridlines Parity

Acuan visual 1:1 adalah `docs/design/screens/01` sampai `22` (Apple HIG + M3 Expressive tokens).

## Token Warna & Permukaan

1. Light mode: background `#FFFFFF`, secondary surface `#F2F2F7`, border `#E5E5EA`, teks utama `#1C1C1E`, teks sekunder `#6E6E73`, muted `#8E8E93`.
2. Dark mode (`21-beranda-dark-mode.png`): background `#000000`, card surface `#1C1C1E`, elevated `#2C2C2E`, border `#2C2C2E`, teks utama `#FFFFFF`, teks sekunder `#AEAEB2`.
3. Aksen utama: primary orange `#FF9500` (light) dan `#FF9F0A` (dark), danger `#FF3B30`, success `#34C759`, info `#007AFF`, indigo `#5E5CE6`.
4. Tint kartu mata kuliah: `#FFE9C7` (orange), `#DCEBFF` (blue), `#D6F5E3` (green), `#E2E0FF` (indigo).
5. `TaskCard` selalu memakai permukaan putih `#FFFFFF` dengan border `1px #E5E5EA` pada light mode (atau `#1C1C1E` pada dark mode). Hanya pill nama mata kuliah yang memakai warna tint pastel.
6. Liquid Glass (`HeaderActionGroup`, `ThemeToggle`, `FloatingDock`): fill `#EAEAF0` opacity `0.95` (light), stroke `1px #D1D1D6` opacity `0.85`, drop shadow lembut `y: 2`, `blur: 8`, opacity `0.05`.

## Gridlines & Spacing Wajib

1. Margin horizontal utama (`leading` dan `trailing`) untuk seluruh header, card, segmented track, CTA form, dan floating dock adalah `20px`.
2. Top bar header (`28px` judul + kontrol kanan): pusat vertikal berada di `y = 65.0` pada viewport `360px`, dengan jarak antar tombol kontrol kanan `8px`.
3. `SegmentedPillTrack` filter dan tab utama berjarak rapi di bawah header (`y = 108` pada viewport referensi).
4. `FloatingDock` dan `SquircleFAB` memiliki tinggi `52px`, jarak antar keduanya `12px`, dan margin kiri-kanan `20px`.
5. Target sentuh minimal `48px` untuk tombol utama dan item interaktif, dengan kontras minimal AA.

## Komponen Bersama

1. `HeaderActionGroup` (`Opsi` dan `Riwayat`) + `ThemeToggle` di kanan atas.
2. `FloatingDock` 3 tab + `SquircleFAB` (`+`) radius `18px`.
3. `SegmentedPillTrack` untuk filter tugas, tab Arsip/Riwayat, Deadline cepat (`Hari ini | Besok`), dan Prioritas (`Rendah | Sedang | Tinggi`).
4. `ChoicePill` untuk pilihan mata kuliah dan hari kuliah.
5. `StatusBadge` oranye (`Besok`) dan merah (`Terlambat`) wajib menampilkan label teks.
6. `PolishedSnackbar` radius `20px` untuk feedback aksi dan penolakan hapus matkul (`13`).

## Bukti Selesai

1. `./scripts/verify_design_parity.sh` lulus tanpa error.
2. Tidak ada `Color(0x...)` atau `BorderRadius.circular(<angka>)` hardcoded di `lib/pages/`.
3. Screenshot device light dan dark sejajar Gridlines 1:1 dengan `docs/design/screens/`.
