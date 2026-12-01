# Spec 04 Mata Kuliah CRUD

Acuan SRS 3.1 dan 3.6. Pemilik: `lib/pages/courses_page.dart`,
`lib/models/mata_kuliah.dart`, flow `maestro/flows/courses.yaml`.

## Aturan

1. Nama trim non kosong. Duplikat case-insensitive ditolak dengan pesan.
2. Dosen dan hari opsional, trim. Warna kartu salah satu dari
   orange, blue, green, indigo. Default orange.
3. Tambah dan ubah pakai `Form` plus `TextFormField` validator.
4. Hapus selalu dialog konfirmasi.
5. Hapus matkul yang masih punya tugas tidak diarsipkan ditolak, termasuk
   tugas yang sudah selesai. Pesan menyebut jumlahnya. Guard di
   repository (Spec 01), UI hanya menampilkan alasan.
6. List kosong: judul "Belum ada mata kuliah", pesan "Tekan tombol +
   untuk menambah."
7. Opsi membuka mode pilih: Pilih semua, Batal, Arsipkan, dan
   Hapus (N). Arsipkan langsung jalan, Hapus lewat dialog konfirmasi.
8. Hapus banyak ditolak seluruhnya bila salah satu matkul masih punya
   tugas tidak diarsipkan, lewat dialog "Tidak bisa hapus".

## Bukti selesai

1. `flutter analyze` nol issue, `flutter test` hijau.
2. Flow Maestro tambah, duplikat ditolak, hapus diblokir, hapus kosong,
   mode pilih (`multi_select.yaml`).
