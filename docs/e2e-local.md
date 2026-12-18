# E2E Lokal dengan Maestro

E2E tidak jalan di CI. Setiap slice fitur diverifikasi lokal dengan
Maestro di emulator atau HP. Maestro jadi verifikasi E2E formal:
flow lolos berarti fitur terbukti di layar.

## Pasang sekali

`curl -Ls https://get.maestro.mobile.dev | bash`, lalu emulator atau
HP tersambung via `adb devices`.

## Loop per slice

1. Implementasi slice di branch `REM-xx`.
2. `flutter run` atau install APK debug.
3. Pre-launch manual, flow tidak punya langkah launch sama sekali:

   ```sh
   adb shell pm clear com.remindly.app.remindly_app
   adb shell pm grant com.remindly.app.remindly_app android.permission.POST_NOTIFICATIONS
   adb shell appops set com.remindly.app.remindly_app SCHEDULE_EXACT_ALARM allow
   adb shell monkey -p com.remindly.app.remindly_app -c android.intent.category.LAUNCHER 1
   ```

   Ulangi monkey sampai hierarchy menunjukkan Beranda, maksimal
   tiga kali. Dialog izin dilewati dengan grant di atas. Grant
   exact alarm perlu supaya halaman sistem Alarms and reminders
   tidak mengambil alih sesudah tugas pertama disimpan.
4. Jalan flow yang relevan: `maestro test maestro/flows/smoke.yaml`.
5. Slice baru wajib tambah flow di `maestro/flows/` ikut pola smoke.
6. Flow merah berarti slice belum boleh merge, tanpa kecuali.

## Flow yang ada

1. `smoke.yaml`: buka app, 3 destinasi navigasi tampil, empty state benar.
2. `brief.yaml`: run penuh 9 langkah `AGENT_BRIEF.md` plus screenshot
   per langkah. Jalankan `maestro test maestro/flows/brief.yaml`,
   screenshot tersimpan di folder kerja, lampirkan ke PR, jangan commit.
3. `calendar.yaml`: tanggal lewat ditolak di CalendarModal, tanggal depan
   tersimpan.
4. `dark_mode.yaml`: toggle tema di Beranda, Tugas, dan Matkul.
5. `home.yaml`, `courses.yaml`, `tasks.yaml`: Beranda, CRUD matkul, dan
   CRUD tugas termasuk geser dan Urungkan.
6. `multi_select.yaml`: pilih, batal, arsipkan, dan hapus tugas. Hapus
   matkul bertugas ditolak, matkul kosong terhapus.
7. `archive_history.yaml`: arsip hilang dari daftar dan Beranda,
   Pulihkan tugas dan matkul, Riwayat Selesai dan Dihapus.

Jalankan semua dengan `maestro test maestro/flows`. Folder `bersama/`
berisi subflow dan tidak ikut dijalankan sendiri.

## Jebakan yang sudah terbukti

1. Flutter mematikan semantics tree. `main.dart` menyalakan via
   `ensureSemantics` khusus debug. Jangan hapus.
2. Matcher Maestro exact. Pindah tab pakai id `nav-0`, `nav-1`, `nav-2`,
   karena `Tugas.*` juga cocok dengan judul Tugas Terdekat di Beranda.
3. Frame pertama debug lambat. Flow mulai dengan `extendedWaitUntil`
   60 detik, bukan `assertVisible` langsung.
4. Kartu, snackbar, dan judul kalender terbaca sebagai satu node
   multi-baris. Pakai `(?s)` di awal regex, dan `point` relatif untuk
   tombol di dalamnya.
5. `launchApp` Maestro di MIUI bisa membuat proses mati sesudah
   start dan hierarchy kembali ke launcher, termasuk sesudah
   diluncurkan ulang, dan Maestro 2.14 tidak mengenal `runCommand`
   di dalam flow. Karena itu flow tidak punya langkah launch sama
   sekali: sesi dibuka dengan pre-launch manual lewat adb pada
   langkah 3 di atas, yang terbukti menahan proses tetap di depan.
   Versi smoke seperti ini lulus penuh di Poco F4, sedangkan versi
   `launchApp` clearState aslinya gagal di langkah pertama.
6. Swipe pakai jangkar elemen (`direction` dari `text:`), bukan persen
   layar tetap. Persen 27% vertikal di HP yang sama pernah mengenai
   kartu pertama, bukan kartu kedua yang dimaksud flow tasks.
7. Data yang di-clear menampilkan tur onboarding terpandu di atas
   Beranda. Semua flow diawali subflow `bersama/lewati-tur.yaml`
   yang mengetuk Lewati tur bila terlihat, supaya langkah pertama
   flow tidak mentok di overlay tur.

## Aturan bukti PR

1. PR yang ubah flow wajib isi bagian E2E lokal di template plus hasil
   `maestro test`.
2. PR UI wajib gambar. Tanpa gambar, check PR Format gagal.
3. Jangan commit APK, log mentah, atau video ke repo app.
