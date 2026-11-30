import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/riwayat_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:sqflite/sqflite.dart';

class MatkulHasTugasException implements Exception {
  const new(this.jumlah);

  final int jumlah;
}

class MataKuliahRepository {
  new(this.db);

  final Database db;

  RiwayatRepository get _riwayat => RiwayatRepository(db);

  Future<int> tambah(MataKuliah matkul) async {
    _wajibNama(matkul);
    _wajibWarna(matkul);
    return await db.insert(AppDatabase.mataKuliahTable, <String, Object?>{
      'nama': matkul.namaTrim,
      'dosen': matkul.dosen.trim(),
      'hari': matkul.hari.trim(),
      'warna': matkul.warna,
    });
  }

  Future<List<MataKuliah>> semua({bool termasukArsip = false}) async {
    final rows = await db.query(
      AppDatabase.mataKuliahTable,
      where: termasukArsip ? null : 'is_archived = 0',
      orderBy: 'nama COLLATE NOCASE ASC',
    );
    return rows.map(MataKuliah.fromMap).toList();
  }

  Future<List<MataKuliah>> daftarArsip() async {
    final rows = await db.query(
      AppDatabase.mataKuliahTable,
      where: 'is_archived = 1',
      orderBy: 'archived_at DESC, id DESC',
    );
    return rows.map(MataKuliah.fromMap).toList();
  }

  Future<MataKuliah?> perId(int id) async {
    final rows = await db.query(
      AppDatabase.mataKuliahTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return MataKuliah.fromMap(rows.first);
  }

  Future<int> ubah(MataKuliah matkul) async {
    _wajibNama(matkul);
    _wajibWarna(matkul);
    final id = matkul.id;
    if (id == null) throw ArgumentError('ubah butuh id');
    return await db.update(
      AppDatabase.mataKuliahTable,
      <String, Object?>{
        'nama': matkul.namaTrim,
        'dosen': matkul.dosen.trim(),
        'hari': matkul.hari.trim(),
        'warna': matkul.warna,
      },
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// Hapus matkul tanpa tugas aktif. Tugas arsip miliknya ikut terhapus
  /// dalam satu batch karena riwayat_aktivitas sudah mencatatnya.
  Future<void> hapus(int id) async {
    final aktif = await _jumlahTugasAktif(id);
    if (aktif > 0) throw MatkulHasTugasException(aktif);
    final matkul = await perId(id);
    await (db.batch()
          ..delete(
            AppDatabase.tugasTable,
            where: 'matkul_id = ? AND is_archived = 1',
            whereArgs: <Object?>[id],
          )
          ..delete(
            AppDatabase.mataKuliahTable,
            where: 'id = ?',
            whereArgs: <Object?>[id],
          ))
        .commit();
    if (matkul != null) {
      await _riwayat.catat(aksi: 'Dihapus', judul: matkul.nama, matkulId: id);
    }
  }

  /// Hapus banyak matkul sekaligus. Validasi dulu semua, baru mutasi,
  /// agar gagal di satu matkul tidak menyisakan setengah batch.
  Future<void> hapusBatch(List<int> ids) async {
    if (ids.isEmpty) return;
    for (final id in ids) {
      final aktif = await _jumlahTugasAktif(id);
      if (aktif > 0) throw MatkulHasTugasException(aktif);
    }
    final judul = <int, String>{};
    for (final id in ids) {
      final matkul = await perId(id);
      if (matkul != null) judul[id] = matkul.nama;
    }
    final batch = db.batch();
    for (final id in ids) {
      batch
        ..delete(
          AppDatabase.tugasTable,
          where: 'matkul_id = ? AND is_archived = 1',
          whereArgs: <Object?>[id],
        )
        ..delete(
          AppDatabase.mataKuliahTable,
          where: 'id = ?',
          whereArgs: <Object?>[id],
        );
    }
    await batch.commit();
    for (final id in ids) {
      final nama = judul[id];
      if (nama == null) continue;
      await _riwayat.catat(aksi: 'Dihapus', judul: nama, matkulId: id);
    }
  }

  Future<int> arsipkanBatch(List<int> ids, {DateTime? sekarang}) async {
    if (ids.isEmpty) return 0;
    final now = (sekarang ?? DateTime.now()).toIso8601String();
    final batch = db.batch();
    for (final id in ids) {
      batch.update(
        AppDatabase.mataKuliahTable,
        <String, Object?>{'is_archived': 1, 'archived_at': now},
        where: 'id = ? AND is_archived = 0',
        whereArgs: <Object?>[id],
      );
    }
    final hasil = await batch.commit(continueOnError: true);
    var diubah = 0;
    for (var i = 0; i < ids.length; i++) {
      final affected = hasil[i];
      if (affected is int && affected > 0) {
        diubah++;
        final matkul = await perId(ids[i]);
        await _riwayat.catat(
          aksi: 'Diarsipkan',
          judul: matkul?.nama ?? '',
          matkulId: ids[i],
        );
      }
    }
    return diubah;
  }

  /// Kembalikan matkul dari arsip. False bila tidak ada / tidak diarsip.
  Future<bool> pulihkan(int id) async {
    final lama = await perId(id);
    if (lama == null || !lama.isArchived) return false;
    await db.update(
      AppDatabase.mataKuliahTable,
      <String, Object?>{'is_archived': 0, 'archived_at': null},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    await _riwayat.catat(aksi: 'Dipulihkan', judul: lama.nama, matkulId: id);
    return true;
  }

  Future<int> _jumlahTugasAktif(int matkulId) async {
    return Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM ${AppDatabase.tugasTable} '
            'WHERE matkul_id = ? AND is_archived = 0',
            <Object?>[matkulId],
          ),
        ) ??
        0;
  }

  void _wajibNama(MataKuliah matkul) {
    if (matkul.namaTrim.isEmpty) throw ArgumentError('nama wajib diisi');
  }

  void _wajibWarna(MataKuliah matkul) {
    if (!MataKuliah.warnaChoices.contains(matkul.warna)) {
      throw ArgumentError('warna tidak dikenal');
    }
  }
}
