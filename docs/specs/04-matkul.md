# Spec 04 Mata Kuliah CRUD & Stacked Wallet Cards

Acuan SRS 3.1, 3.6, serta baseline Figma `03`, `08`, `12`, `13`, `15`, `17`, `20`.
Pemilik: `lib/pages/courses_page.dart`, `lib/widgets/stacked_course_card.dart`, `lib/models/mata_kuliah.dart`, flow `maestro/flows/courses.yaml`.

## Tampilan & Layout

1. Header menampilkan judul `Mata Kuliah`, subtitle `<N> mata kuliah terdaftar` (atau `0 mata kuliah terdaftar`), dan `HeaderTrailing` (`Opsi | Riwayat` + `ThemeToggle`).
2. Daftar mata kuliah memakai `StackedWalletCards` tanpa tab filter `Aktif | Selesai`, berjarak `20px` di bawah subtitle header.
3. Setiap card menampilkan judul matkul (`18px`), pill `X Selesai`, subtitle `<N> Tugas · <Dosen> · <Hari>`, ikon panah `↗`, progress bar `5px`, dan label persentase.
4. Empty state (`20-mata-kuliah-kosong.png`): card selebar penuh margin `20px` dengan teks "Belum ada mata kuliah" / "Tekan tombol + untuk menambah." dan tombol `+ Tambah Mata Kuliah`.

## Aturan CRUD & Multi-Select

1. Nama trim non-kosong. Duplikat case-insensitive ditolak dengan `PolishedSnackbar`.
2. Dosen dan hari kuliah (`ChoicePill` Senin sampai Minggu) opsional. `Warna kartu` memilih salah satu dari `orange`, `blue`, `green`, `indigo` (default `orange`).
3. Tambah (`08`) dan ubah (`15`) memakai bottom sheet dengan `Form` plus `TextFormField` validator dan CTA full-width.
4. Hapus selalu melalui dialog konfirmasi (`12`). Hapus matkul yang masih punya tugas aktif ditolak dengan `PolishedSnackbar` (`13`) yang menyebut jumlah tugas penahan (FK RESTRICT).
5. Mode multi-select (`17`) diaktifkan dari tombol `Opsi` untuk arsip atau hapus batch.

## Bukti Selesai

1. `flutter analyze --fatal-infos --fatal-warnings` dan `flutter test` hijau.
2. Flow Maestro `courses.yaml` hijau dan visual cocok 1:1 dengan `03`, `08`, `13`, `15`, `17`, `20`.
