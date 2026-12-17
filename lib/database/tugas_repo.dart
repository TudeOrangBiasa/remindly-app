import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/riwayat_repo.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:sqflite/sqflite.dart';

enum FilterTugas { semua, belumSelesai, selesai, terlambat }

class HitunganFilter {
  const new({
    required this.semua,
    required this.belumSelesai,
    required this.selesai,
    required this.terlambat,
  });

  final int semua;
  final int belumSelesai;
  final int selesai;
  final int terlambat;
}

class TugasRepository {
  new(this.db);

  final Database db;

  RiwayatRepository get _riwayat => RiwayatRepository(db);

  Future<int> tambah(Tugas tugas, {DateTime? sekarang}) async {
    final now = sekarang ?? DateTime.now();
    _wajibValid(tugas, now);
    return await db.insert(AppDatabase.tugasTable, <String, Object?>{
      'matkul_id': tugas.matkulId,
      'judul': tugas.judul.trim(),
      'deskripsi': tugas.deskripsi.trim(),
      'deadline': tugas.deadline.millisecondsSinceEpoch,
      'prioritas': tugas.prioritas.label,
      'selesai': tugas.selesai ? 1 : 0,
      'is_archived': 0,
      'archived_at': null,
      'completed_at': tugas.selesai ? now.toIso8601String() : null,
    });
  }

  Future<int> ubah(Tugas tugas, {DateTime? sekarang}) async {
    final now = sekarang ?? DateTime.now();
    _wajibValid(tugas, now);
    final id = tugas.id;
    if (id == null) throw ArgumentError('ubah butuh id');
    final lama = await perId(id);
    final completedAt = tugas.selesai
        ? (lama?.completedAt ?? now).toIso8601String()
        : null;
    return await db.update(
      AppDatabase.tugasTable,
      <String, Object?>{
        'matkul_id': tugas.matkulId,
        'judul': tugas.judul.trim(),
        'deskripsi': tugas.deskripsi.trim(),
        'deadline': tugas.deadline.millisecondsSinceEpoch,
        'prioritas': tugas.prioritas.label,
        'selesai': tugas.selesai ? 1 : 0,
        'completed_at': completedAt,
      },
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<int> hapus(int id) async {
    final lama = await perId(id);
    final jumlah = await db.delete(
      AppDatabase.tugasTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    if (jumlah > 0 && lama != null) {
      await _riwayat.catat(
        aksi: 'Dihapus',
        judul: lama.judul,
        matkulId: lama.matkulId,
      );
    }
    return jumlah;
  }

  Future<List<Tugas>> daftarPerMatkul(
    int matkulId, {
    bool termasukArsip = false,
  }) async {
    final where = <String>['matkul_id = ?'];
    final args = <Object?>[matkulId];
    if (!termasukArsip) where.add('is_archived = 0');
    final rows = await db.query(
      AppDatabase.tugasTable,
      where: where.join(' AND '),
      whereArgs: args,
      orderBy: 'deadline ASC, id ASC',
    );
    return rows.map(Tugas.fromMap).toList();
  }

  Future<List<Tugas>> daftar(
    FilterTugas filter, {
    DateTime? sekarang,
    bool termasukArsip = false,
    String cari = '',
  }) async {
    final where = <String>[];
    final args = <Object?>[];
    if (!termasukArsip) where.add('is_archived = 0');
    switch (filter) {
      case FilterTugas.semua:
        break;
      case FilterTugas.belumSelesai:
        where.add('selesai = 0');
      case FilterTugas.selesai:
        where.add('selesai = 1');
      case FilterTugas.terlambat:
        final now = sekarang ?? DateTime.now();
        final hariIni = DateTime(
          now.year,
          now.month,
          now.day,
        ).millisecondsSinceEpoch;
        where
          ..add('selesai = 0')
          ..add('deadline < ?');
        args.add(hariIni);
    }
    final kata = cari.trim().toLowerCase();
    if (kata.isNotEmpty) {
      final escaped = kata
          .replaceAll(r'\', r'\\')
          .replaceAll('%', r'\%')
          .replaceAll('_', r'\_');
      where.add(r"LOWER(judul) LIKE ? ESCAPE '\'");
      args.add('%$escaped%');
    }
    final rows = await db.query(
      AppDatabase.tugasTable,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'deadline ASC, id ASC',
    );
    return rows.map(Tugas.fromMap).toList();
  }

  Future<HitunganFilter> hitungFilter({DateTime? sekarang}) async {
    final now = sekarang ?? DateTime.now();
    final hariIni = DateTime(
      now.year,
      now.month,
      now.day,
    ).millisecondsSinceEpoch;
    final rows = await db.rawQuery(
      '''
SELECT
  COUNT(*) AS semua,
  COALESCE(SUM(CASE WHEN selesai = 0 THEN 1 ELSE 0 END), 0)
    AS belum_selesai,
  COALESCE(SUM(CASE WHEN selesai = 1 THEN 1 ELSE 0 END), 0)
    AS selesai,
  COALESCE(
    SUM(CASE WHEN selesai = 0 AND deadline < ? THEN 1 ELSE 0 END),
    0
  ) AS terlambat
FROM ${AppDatabase.tugasTable}
WHERE is_archived = 0
''',
      <Object?>[hariIni],
    );
    final row = rows.first;
    int angka(String kunci) => ((row[kunci] ?? 0) as num).toInt();
    return HitunganFilter(
      semua: angka('semua'),
      belumSelesai: angka('belum_selesai'),
      selesai: angka('selesai'),
      terlambat: angka('terlambat'),
    );
  }

  Future<List<Tugas>> daftarArsip() async {
    final rows = await db.query(
      AppDatabase.tugasTable,
      where: 'is_archived = 1',
      orderBy: 'archived_at DESC, id DESC',
    );
    return rows.map(Tugas.fromMap).toList();
  }

  Future<Tugas?> perId(int id) async {
    final rows = await db.query(
      AppDatabase.tugasTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Tugas.fromMap(rows.first);
  }

  Future<Tugas?> toggleSelesai(int id, {DateTime? sekarang}) async {
    final lama = await perId(id);
    if (lama == null) return null;
    final now = sekarang ?? DateTime.now();
    final jadiSelesai = !lama.selesai;
    await db.update(
      AppDatabase.tugasTable,
      <String, Object?>{
        'selesai': jadiSelesai ? 1 : 0,
        'completed_at': jadiSelesai ? now.toIso8601String() : null,
      },
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    if (jadiSelesai) {
      await _riwayat.catat(
        aksi: 'Selesai',
        judul: lama.judul,
        matkulId: lama.matkulId,
        waktu: now,
      );
    }
    return await perId(id);
  }

  /// Arsipkan banyak tugas sekaligus, satu batch atomik.
  Future<int> arsipkanBatch(List<int> ids, {DateTime? sekarang}) async {
    if (ids.isEmpty) return 0;
    final now = sekarang ?? DateTime.now();
    final batch = db.batch();
    for (final id in ids) {
      batch.update(
        AppDatabase.tugasTable,
        <String, Object?>{
          'is_archived': 1,
          'archived_at': now.toIso8601String(),
        },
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
        final tugas = await perId(ids[i]);
        await _riwayat.catat(
          aksi: 'Diarsipkan',
          judul: tugas?.judul ?? '',
          matkulId: tugas?.matkulId,
          waktu: now,
        );
      }
    }
    return diubah;
  }

  /// Hapus banyak tugas sekaligus, catat tiap judul ke riwayat.
  Future<int> hapusBatch(List<int> ids) async {
    if (ids.isEmpty) return 0;
    final snapshot = <int, Tugas>{};
    for (final id in ids) {
      final tugas = await perId(id);
      if (tugas != null) snapshot[id] = tugas;
    }
    final batch = db.batch();
    for (final id in ids) {
      batch.delete(
        AppDatabase.tugasTable,
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
    }
    final hasil = await batch.commit(continueOnError: true);
    var terhapus = 0;
    for (var i = 0; i < ids.length; i++) {
      final affected = hasil[i];
      if (affected is int && affected > 0) {
        terhapus++;
        final tugas = snapshot[ids[i]];
        if (tugas != null) {
          await _riwayat.catat(
            aksi: 'Dihapus',
            judul: tugas.judul,
            matkulId: tugas.matkulId,
          );
        }
      }
    }
    return terhapus;
  }

  /// Kembalikan tugas dari arsip. False bila tidak ada / tidak diarsip.
  Future<bool> pulihkan(int id) async {
    final lama = await perId(id);
    if (lama == null || !lama.isArchived) return false;
    await db.update(
      AppDatabase.tugasTable,
      <String, Object?>{'is_archived': 0, 'archived_at': null},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    await _riwayat.catat(
      aksi: 'Dipulihkan',
      judul: lama.judul,
      matkulId: lama.matkulId,
    );
    return true;
  }

  void _wajibValid(Tugas tugas, DateTime now) {
    if (tugas.judul.trim().isEmpty) throw ArgumentError('judul wajib diisi');
    final hariIni = DateTime(now.year, now.month, now.day);
    final batas = DateTime(
      tugas.deadline.year,
      tugas.deadline.month,
      tugas.deadline.day,
    );
    if (batas.isBefore(hariIni)) {
      throw ArgumentError('deadline tidak boleh lewat');
    }
  }
}
