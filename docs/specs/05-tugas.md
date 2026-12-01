# Spec 05 Tugas CRUD, Daftar & Multi-Select

Acuan SRS 3.2, 3.3, serta baseline Figma `02`, `04`, `05`, `09`, `10`, `11`, `12`, `14`, `16`, `22`.
Pemilik: `lib/pages/task_list_page.dart`, `lib/pages/task_form_page.dart`, `lib/widgets/task_card.dart`, `lib/models/tugas.dart`, flow `maestro/flows/tasks.yaml`, `maestro/flows/calendar.yaml`.

## Form Tambah (`04`) & Ubah (`14`)

1. Bottom sheet dengan `Form` plus `TextFormField` validator untuk judul (trim non-kosong; error ditampilkan inline seperti `10-validasi-form-tugas.png`).
2. Bidang `Deskripsi (opsional)` multi-line tanpa validator wajib.
3. Pilihan mata kuliah memakai `ChoicePill` horizontal.
4. Pilihan `Deadline` memakai `SegmentedPillTrack` 2-tab (`Hari ini | Besok`) sejajar dengan tombol berdiri `Tanggal` yang membuka `CalendarModal` (`09`). Tanggal lewat ditolak dengan tetap mempertahankan pilihan valid terakhir.
5. `Prioritas` memakai `SegmentedPillTrack` 3-tab (`Rendah | Sedang | Tinggi`), default `Sedang`.
6. Tombol CTA `Simpan Tugas` selebar penuh mengikuti margin `20px`.
7. Status selesai diubah lewat `TaskCheck` di daftar, bukan di form.

## Daftar Tugas (`02`, `05`, `11`, `16`, `22`)

1. Urut deadline menaik; seri deadline urut `id` menaik.
2. `SegmentedPillTrack` 4 mode (`Semua`, `Aktif`, `Selesai`, `Terlambat`), tab default `Aktif`.
3. `TaskCard` selalu berlatar putih `#FFFFFF` dengan border `1px #E5E5EA` (dark mode `#1C1C1E`), bukan tint pastel penuh. Hanya pill nama matkul yang memakai warna pastel.
4. Besok belum selesai memakai `StatusBadge` oranye (`Besok`); lewat belum selesai memakai `StatusBadge` merah (`Terlambat`).
5. Swipe kanan menandai selesai dan swipe kiri membuka dialog konfirmasi hapus (`05`, `12`).
6. Mode multi-select (`16`) lewat tombol `Opsi` mendukung selesai batch, arsip batch, dan hapus batch.
7. Empty state (`11`, `22`) memakai card penuh selebar margin `20px`.

## Bukti Selesai

1. `flutter analyze --fatal-infos --fatal-warnings` dan `flutter test` hijau.
2. Flow Maestro `tasks.yaml` dan `calendar.yaml` hijau, screenshot cocok 1:1 dengan baseline Figma.
