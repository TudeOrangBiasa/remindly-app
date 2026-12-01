# Spec 06 Beranda dan Detail

Acuan SRS 3.4, 3.5, 3.6. Pemilik: `lib/pages/home_page.dart`,
`lib/pages/course_detail_page.dart`, flow `maestro/flows/home.yaml`.

## Beranda

1. Tiga angka: tugas belum selesai, 3 tugas deadline terdekat, tugas
   terlambat. Angka 0 tampil, bukan disembunyikan.
2. Daftar 3 terdekat urut deadline menaik, tiap baris judul plus tanggal
   plus badge jika Besok atau terlambat.
3. Kosong: "Belum ada tugas. Tekan tombol + untuk menambah."

## Detail mata kuliah

1. Header nama matkul plus hitungan contoh "3 dari 5 tugas selesai".
2. List hanya tugas matkul itu, urut deadline menaik.
3. Selesai via Checkbox langsung ubah hitungan tanpa reload manual.

## Arsip & Riwayat

1. Tab Arsip punya filter Semua, Tugas, Mata Kuliah. Item arsip hilang
   dari Beranda dan daftar sampai dipulihkan.
2. Pulihkan langsung mengembalikan item tanpa dialog.
3. Tab Riwayat punya filter Semua, Selesai, Dihapus untuk 30 hari
   terakhir. Aksi Diarsipkan dan Dipulihkan tercatat di database, tetapi
   tidak ditampilkan.
4. Kosong: "Belum ada item di arsip." dan "Belum ada riwayat aktivitas."

## Bukti selesai

1. `flutter analyze` nol issue, `flutter test` hijau.
2. Flow Maestro hitungan beranda benar, hitungan detail benar, empty
   state, arsip, pulihkan, dan riwayat (`archive_history.yaml`).
