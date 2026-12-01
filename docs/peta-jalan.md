# Peta Jalan

Status slice fitur Remindly. Sumber kebenaran tetap GitHub Issues (`#69` sampai `#88`).

## Selesai (Pondasi & Redesign Gelombang 1)

1. `REM-01` sampai `REM-09`: fondasi codebase, database v1, navigasi awal, CRUD, E2E Maestro awal, dan CI gates.
2. `REM-10` (`#69`): skema DB v2 (`warna`, `deskripsi`, `is_archived`, riwayat 30 hari).
3. `REM-11` (`#70`): design system awal Apple HIG + M3 Expressive dan dark mode.
4. `REM-12` (`#71`, PR `#81`): redesign Beranda, Detail Matkul, dan Stacked Mata Kuliah.
5. `REM-13` (`#72`): redesign Daftar Tugas, swipe gestures, dan form CRUD + `CalendarModal`.
6. `REM-14` (`#73`, PR `#80`): multi-select (`Opsi`) dan halaman Arsip & Riwayat (`18`, `19`).
7. `REM-15` (`#74`, PR `#82`, `#79`): baseline 22 PNG Figma (`docs/design/screens/`), script `verify_design_parity.sh`, dan flow E2E kalender serta dark mode.

## Aktif (Gelombang 2: Docs & Visual/Gridlines Parity)

1. `REM-16` (`#86`): update seluruh dokumen `docs/specs/*` dan `docs/peta-jalan.md` agar sinkron dengan desain Figma terbaru dan aturan Gridlines.
2. `REM-17` (`#87`): perbaikan Gridlines & shared design system (`tokens.dart`, `HeaderTrailing`, `FloatingDock`, `SquircleFAB`, `EmptyState`, full-width form CTA).
3. `REM-18` (`#88`): perbaikan parity visual `TaskCard` putih, `HeroProgressCard`, `CourseSummaryCard`, empty state Beranda (`06`), dan spacing Stacked Mata Kuliah (`03`).

## Aturan Slice

1. Satu PR satu tiket `REM-xx`.
2. Setiap PR UI wajib menyertakan screenshot device E2E berdampingan dengan `docs/design/screens/` dan lulus `./scripts/verify_design_parity.sh`.
