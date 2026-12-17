# Spec 01 Database sqflite

Acuan SRS 2.3 dan 4.3, SRS 2.1.3, 3.1, 3.2, 5 (REM-10). Fondasi paling berisiko, kerjakan pertama.

## Skema v2 (`AppDatabase.version = 2`)

1. `mata_kuliah(id INTEGER PK, nama TEXT UNIQUE NOT NULL, dosen TEXT, hari TEXT, warna TEXT DEFAULT 'orange', is_archived INTEGER DEFAULT 0, archived_at TEXT)`.
2. `tugas(id INTEGER PK, matkul_id INTEGER NOT NULL FK ke mata_kuliah ON DELETE RESTRICT, judul TEXT NOT NULL, deskripsi TEXT, deadline INTEGER NOT NULL epoch ms, prioritas TEXT CHECK Rendah Sedang Tinggi, selesai INTEGER 0 atau 1, is_archived INTEGER DEFAULT 0, archived_at TEXT, completed_at TEXT)`.
3. `riwayat_aktivitas(id INTEGER PK, aksi TEXT CHECK Selesai Dihapus Diarsipkan Dipulihkan, judul TEXT, matkul_id INTEGER tanpa FK, waktu TEXT ISO8601, detail TEXT)`.
4. Index `tugas(deadline)`, `tugas(matkul_id, deadline)`, `tugas(is_archived)`, `mata_kuliah(is_archived)`, `riwayat_aktivitas(waktu)`.

## Aturan

1. Nama matkul trim, non kosong, unik case-insensitive.
2. Judul trim non kosong.
3. Deadline tidak boleh lewat saat create dan update, bandingkan tanggal kalender bukan jam.
4. Hapus matkul dengan tugas aktif (`is_archived = 0`) ditolak via `MatkulHasTugasException(jumlah)`, jangan cascade. Tugas arsip miliknya ikut terhapus dalam satu batch karena `riwayat_aktivitas` sudah mencatatnya.
5. Hapus tugas dan matkul kosong wajib konfirmasi di UI, di layer DB sediakan delete eksplisit.
6. Query per matkul untuk halaman detail: `daftarPerMatkul(matkulId)` urut deadline menaik, pakai index `tugas(matkul_id, deadline)`.
7. Hapus tugas via `hapus(id)` tanpa guard, kembalikan jumlah baris terhapus, catat `Dihapus` ke riwayat. Tugas tidak dirujuk tabel lain.
8. Warna matkul salah satu dari `orange, blue, green, indigo`; default `orange`. Validasi di repository (`_wajibWarna`), bukan CHECK DB karena `ALTER TABLE` SQLite tidak bisa menambah CHECK.
9. Daftar default (`semua()`, `daftar()`, `daftarPerMatkul()`) menyembunyikan arsip; tambah `termasukArsip: true` untuk menampilkan. `daftarArsip()` untuk halaman `18 · Arsip & Riwayat`.
10. `completed_at` diisi saat tugas menjadi selesai (`tambah`/`ubah`/`toggleSelesai`), dikosongkan saat dibuka kembali.
11. Setiap `Selesai`, `Dihapus`, `Diarsipkan`, `Dipulihkan` tercatat di `riwayat_aktivitas`; `riwayat()` default 30 hari terakhir untuk halaman `19 · Riwayat Aktivitas`. `riwayat.matkul_id` tanpa FK agar baris selamat saat matkul/tugas dihapus.
12. Batch `arsipkanBatch(ids)` / `hapusBatch(ids)` atomik per batch; `hapusBatch` matkul validasi semua dulu sebelum mutasi. `hapusBatch` matkul snapshot `judul` sebelum mutasi agar baris riwayat tetap bernama. `pulihkan(id)` = `restoreItem` tiket, false bila tidak ada / tidak diarsip.
13. `hitungFilter(sekarang)` satu query agregat atas tugas non-arsip: `semua`, `belumSelesai`, `selesai`, dan `terlambat` (belum selesai dan deadline sebelum awal hari ini). `COALESCE` menahan `SUM` null saat tabel kosong.
14. `daftar(filter, cari:)` menyaring judul di SQL: kata kunci di-trim, huruf kecil, `LOWER(judul) LIKE ? ESCAPE '\'` dengan `\`, `%`, `_` pada input di-escape agar jadi literal. `LOWER` SQLite hanya melipat ASCII. `cari` kosong atau hanya spasi berarti tanpa saringan kata kunci. Berlaku bersama filter dan saringan arsip.

## Migrasi

1. `onCreate` v2 buat 2 tabel v1 plus delta v2 plus `riwayat_aktivitas` dan index.
2. `onConfigure` aktifkan `PRAGMA foreign_keys = ON`.
3. `onUpgrade` 1 -> 2 via `naikKeV2` (`ALTER TABLE` + `CREATE TABLE riwayat_aktivitas`), data lama utuh dengan default (`warna 'orange'`, `is_archived 0`).

## Bukti selesai

1. `flutter test test/contract/` hijau, cover insert, unik, FK guard, sorting deadline, migrasi v1 -> v2, arsip batch, pulihkan, riwayat.
2. Tutup buka ulang persist terbukti di E2E lokal.
