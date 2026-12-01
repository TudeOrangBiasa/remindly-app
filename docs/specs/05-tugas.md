# Spec 05 Tugas CRUD plus Daftar

Acuan SRS 3.2 dan 3.3. Pemilik: `lib/pages/task_list_page.dart`,
`lib/pages/task_form_page.dart`, `lib/models/tugas.dart`,
flow `maestro/flows/tasks.yaml`.

## Form tambah dan ubah

1. `Form` plus `TextFormField` validator untuk judul. Judul trim non kosong.
2. Pilih mata kuliah dari chip. Pilih deadline via segmen Hari ini dan
   Besok atau tombol Tanggal yang membuka CalendarModal. Tanggal lewat
   non-aktif di kalender dan ditolak saat simpan dengan pesan Tanggal
   lewat ditolak, hari ini boleh.
3. Bidang Deskripsi opsional, tanpa validator wajib.
4. Prioritas pilihan Rendah, Sedang, Tinggi. Default Sedang.
5. Selesai via Checkbox di daftar, bukan di form.

## Daftar

1. Urut deadline menaik. Seri deadline urut id menaik.
2. Filter 4 mode: Semua, Aktif, Selesai, Terlambat. Terlambat
   berarti deadline lewat dan belum selesai, ikut `isTerlambat`.
   Tab default Aktif.
3. Besok belum selesai pakai `StatusBadge.hampir` oranye. Lewat belum
   selesai pakai `StatusBadge.terlambat` merah. Selalu ada label teks.
4. Hapus selalu dialog konfirmasi.
5. Geser kanan menandai selesai dan menampilkan snackbar dengan tombol
   Urungkan. Geser kiri membuka dialog hapus.
6. Opsi membuka mode pilih: Pilih semua hanya mengambil tugas di filter
   yang sedang dipilih, Batal, Arsipkan tanpa dialog, dan Hapus (N)
   dengan dialog.

## Bukti selesai

1. `flutter analyze` nol issue, `flutter test` hijau termasuk property test.
2. Flow Maestro tambah valid, tolak judul kosong, tolak deadline lewat,
   filter Semua Aktif Selesai Terlambat, badge Besok tampil, geser dan
   Urungkan, mode pilih (`multi_select.yaml`). Badge Terlambat dicek di
   widget test karena form menolak tanggal lewat.
