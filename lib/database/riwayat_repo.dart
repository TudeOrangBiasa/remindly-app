import 'package:remindly_app/database/app_database.dart';
import 'package:sqflite/sqflite.dart';

/// Baca-tulis tabel `riwayat_aktivitas` untuk halaman
/// `18 · Arsip & Riwayat` dan `19 · Riwayat Aktivitas`.
///
/// `matkul_id` tanpa FK agar baris riwayat selamat saat
/// matkul/tugas aslinya dihapus.
class RiwayatRepository {
  new(this.db);

  final Database db;

  Future<int> catat({
    required String aksi,
    String judul = '',
    int? matkulId,
    DateTime? waktu,
    String detail = '',
  }) async {
    return await db.insert(AppDatabase.riwayatTable, <String, Object?>{
      'aksi': aksi,
      'judul': judul,
      'matkul_id': matkulId,
      'waktu': (waktu ?? DateTime.now()).toIso8601String(),
      'detail': detail,
    });
  }

  /// Riwayat 30 hari terakhir secara default, terbaru dulu.
  Future<List<Map<String, Object?>>> daftar({
    DateTime? sejak,
    int? batas,
  }) async {
    final ambang = (sejak ?? DateTime.now().subtract(const Duration(days: 30)))
        .toIso8601String();
    return await db.query(
      AppDatabase.riwayatTable,
      where: 'waktu >= ?',
      whereArgs: <Object?>[ambang],
      orderBy: 'waktu DESC, id DESC',
      limit: batas,
    );
  }
}
