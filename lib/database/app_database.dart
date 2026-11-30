import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Skema v2 sesuai docs/specs/01-database.md.
abstract final class AppDatabase {
  static const int version = 2;
  static const String mataKuliahTable = 'mata_kuliah';
  static const String tugasTable = 'tugas';
  static const String riwayatTable = 'riwayat_aktivitas';

  static Future<Database> open({String? path}) async {
    final dbPath = path ?? p.join(await getDatabasesPath(), 'remindly.db');
    return await openDatabase(
      dbPath,
      version: version,
      onConfigure: onConfigure,
      onCreate: onCreate,
      onUpgrade: onUpgrade,
    );
  }

  static Future<void> onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> onCreate(Database db, int version) async {
    await db.execute('''
CREATE TABLE $mataKuliahTable(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nama TEXT NOT NULL COLLATE NOCASE UNIQUE,
  dosen TEXT NOT NULL DEFAULT '',
  hari TEXT NOT NULL DEFAULT ''
)''');
    await db.execute('''
CREATE TABLE $tugasTable(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  matkul_id INTEGER NOT NULL REFERENCES $mataKuliahTable(id) ON DELETE RESTRICT,
  judul TEXT NOT NULL,
  deskripsi TEXT NOT NULL DEFAULT '',
  deadline INTEGER NOT NULL,
  prioritas TEXT NOT NULL DEFAULT 'Sedang'
    CHECK (prioritas IN ('Rendah', 'Sedang', 'Tinggi')),
  selesai INTEGER NOT NULL DEFAULT 0
)''');
    await db.execute(
      'CREATE INDEX idx_tugas_deadline ON $tugasTable(deadline)',
    );
    await db.execute(
      'CREATE INDEX idx_tugas_matkul_deadline '
      'ON $tugasTable(matkul_id, deadline)',
    );
    if (version >= 2) await naikKeV2(db);
  }

  static Future<void> onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) await naikKeV2(db);
  }

  /// Delta v1 -> v2. Idempotent bila dipanggil sekali per jalur
  /// (onCreate fresh atau onUpgrade), bukan untuk dipanggil berulang.
  static Future<void> naikKeV2(Database db) async {
    await db.execute(
      'ALTER TABLE $mataKuliahTable '
      "ADD COLUMN warna TEXT NOT NULL DEFAULT 'orange'",
    );
    await db.execute(
      'ALTER TABLE $mataKuliahTable '
      'ADD COLUMN is_archived INTEGER NOT NULL DEFAULT 0',
    );
    await db.execute(
      'ALTER TABLE $mataKuliahTable ADD COLUMN archived_at TEXT',
    );
    await db.execute(
      'ALTER TABLE $tugasTable '
      'ADD COLUMN is_archived INTEGER NOT NULL DEFAULT 0',
    );
    await db.execute('ALTER TABLE $tugasTable ADD COLUMN archived_at TEXT');
    await db.execute('ALTER TABLE $tugasTable ADD COLUMN completed_at TEXT');
    await db.execute('''
CREATE TABLE $riwayatTable(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  aksi TEXT NOT NULL
    CHECK (aksi IN ('Selesai', 'Dihapus', 'Diarsipkan', 'Dipulihkan')),
  judul TEXT NOT NULL DEFAULT '',
  matkul_id INTEGER,
  waktu TEXT NOT NULL,
  detail TEXT NOT NULL DEFAULT ''
)''');
    await db.execute(
      'CREATE INDEX idx_tugas_archived ON $tugasTable(is_archived)',
    );
    await db.execute(
      'CREATE INDEX idx_matkul_archived ON $mataKuliahTable(is_archived)',
    );
    await db.execute('CREATE INDEX idx_riwayat_waktu ON $riwayatTable(waktu)');
  }
}
