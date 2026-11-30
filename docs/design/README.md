# Remindly Redesign 1:1 Reference Guide

Dokumen ini menjadi acuan visual 1:1 untuk seluruh kolaborator dan agent yang tidak memiliki akses langsung ke Figma. Seluruh 22 screen hasil export Figma tersimpan di `docs/design/screens/`.

## 1. Pemetaan Screen ke Tiket

1. `REM-10` (Skema DB v2): mendasari field `warna`, `deskripsi`, `is_archived`, dan riwayat 30 hari.
2. `REM-11` (Design System & Dark Mode): `21-beranda-dark-mode.png` plus seluruh komponen bersama (`FloatingNavIcons`, `SquircleFAB`, `HeaderActionGroup`, `ThemeToggle`, `SegmentedPillTrack`, `PolishedSnackbar`).
3. `REM-12` (Beranda, Detail & Stacked Matkul): `01-beranda.png`, `03-mata-kuliah.png`, `06-beranda-kosong.png`, `07-detail-mata-kuliah.png`, `20-mata-kuliah-kosong.png`, `21-beranda-dark-mode.png`.
4. `REM-13` (Daftar Tugas, Swipe & Form CRUD): `02-daftar-tugas.png`, `04-tambah-tugas.png`, `05-task-swipe-gestures.png`, `08-tambah-mata-kuliah.png`, `09-pilih-tanggal-calendar-modal.png`, `10-validasi-form-tugas.png`, `11-filter-terlambat-kosong.png`, `12-dialog-konfirmasi-hapus.png`, `13-snackbar-hapus-matkul-ditolak.png`, `14-ubah-tugas.png`, `15-ubah-mata-kuliah.png`, `22-daftar-tugas-kosong.png`.
5. `REM-14` (Multi-Select & Arsip/Riwayat): `16-multi-select-tugas.png`, `17-multi-select-mata-kuliah.png`, `18-arsip-riwayat.png`, `19-riwayat-aktivitas.png`.
6. `REM-15` (Spec & E2E Verification): menyelaraskan `docs/specs/*`, `maestro/flows/*`, dan gate `scripts/verify_design_parity.sh`.

## 2. Daftar 22 Screen Referensi

1. `docs/design/screens/01-beranda.png`
2. `docs/design/screens/02-daftar-tugas.png`
3. `docs/design/screens/03-mata-kuliah.png`
4. `docs/design/screens/04-tambah-tugas.png`
5. `docs/design/screens/05-task-swipe-gestures.png`
6. `docs/design/screens/06-beranda-kosong.png`
7. `docs/design/screens/07-detail-mata-kuliah.png`
8. `docs/design/screens/08-tambah-mata-kuliah.png`
9. `docs/design/screens/09-pilih-tanggal-calendar-modal.png`
10. `docs/design/screens/10-validasi-form-tugas.png`
11. `docs/design/screens/11-filter-terlambat-kosong.png`
12. `docs/design/screens/12-dialog-konfirmasi-hapus.png`
13. `docs/design/screens/13-snackbar-hapus-matkul-ditolak.png`
14. `docs/design/screens/14-ubah-tugas.png`
15. `docs/design/screens/15-ubah-mata-kuliah.png`
16. `docs/design/screens/16-multi-select-tugas.png`
17. `docs/design/screens/17-multi-select-mata-kuliah.png`
18. `docs/design/screens/18-arsip-riwayat.png`
19. `docs/design/screens/19-riwayat-aktivitas.png`
20. `docs/design/screens/20-mata-kuliah-kosong.png`
21. `docs/design/screens/21-beranda-dark-mode.png`
22. `docs/design/screens/22-daftar-tugas-kosong.png`

## 3. Cara Verifikasi 1:1 Sebelum Merge PR

1. Jalankan `./scripts/verify_design_parity.sh` dari root repo.
2. Untuk PR UI (`REM-11` sampai `REM-14`), ambil screenshot emulator/device untuk setiap screen yang disentuh, lalu bandingkan bersebelahan dengan file PNG di `docs/design/screens/` dan lampirkan di deskripsi PR.
3. Pastikan `dart format --set-exit-if-changed .`, `flutter analyze --fatal-infos --fatal-warnings`, dan `flutter test` lulus tanpa error atau warning.
