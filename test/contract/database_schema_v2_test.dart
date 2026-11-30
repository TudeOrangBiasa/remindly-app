import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/riwayat_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final sekarang = DateTime(2026, 5, 10, 12);

Future<Database> openV2() {
  return openDatabase(
    inMemoryDatabasePath,
    version: AppDatabase.version,
    onConfigure: AppDatabase.onConfigure,
    onCreate: AppDatabase.onCreate,
    onUpgrade: AppDatabase.onUpgrade,
  );
}

/// DB v1 beku persis seperti onCreate sebelum REM-10.
Future<Database> openV1Beku(String path) {
  return openDatabase(
    path,
    version: 1,
    onConfigure: AppDatabase.onConfigure,
    onCreate: (db, _) async {
      await db.execute('''
CREATE TABLE mata_kuliah(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nama TEXT NOT NULL COLLATE NOCASE UNIQUE,
  dosen TEXT NOT NULL DEFAULT '',
  hari TEXT NOT NULL DEFAULT ''
)''');
      await db.execute('''
CREATE TABLE tugas(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  matkul_id INTEGER NOT NULL REFERENCES mata_kuliah(id) ON DELETE RESTRICT,
  judul TEXT NOT NULL,
  deskripsi TEXT NOT NULL DEFAULT '',
  deadline INTEGER NOT NULL,
  prioritas TEXT NOT NULL DEFAULT 'Sedang'
    CHECK (prioritas IN ('Rendah', 'Sedang', 'Tinggi')),
  selesai INTEGER NOT NULL DEFAULT 0
)''');
    },
  );
}

Future<int> tambahMatkul(Database db, String nama, {String warna = 'orange'}) {
  return MataKuliahRepository(db).tambah(MataKuliah(nama: nama, warna: warna));
}

Future<int> tambahTugas(
  Database db,
  int matkulId,
  String judul, {
  bool selesai = false,
}) {
  return TugasRepository(db).tambah(
    Tugas(
      matkulId: matkulId,
      judul: judul,
      deadline: DateTime(2026, 5, 11),
      selesai: selesai,
    ),
    sekarang: sekarang,
  );
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Skema v2 REM-10', () {
    test('migrasi v1 ke v2 mulus, data lama utuh', () async {
      final dir = await Directory.systemTemp.createTemp('remindly_v2');
      try {
        final path = p.join(dir.path, 'remindly.db');
        final db1 = await openV1Beku(path);
        final id = await db1.insert('mata_kuliah', <String, Object?>{
          'nama': 'Fisika',
        });
        await db1.insert('tugas', <String, Object?>{
          'matkul_id': id,
          'judul': 'PR lama',
          'deskripsi': 'catatan',
          'deadline': DateTime(2026, 5, 11).millisecondsSinceEpoch,
          'prioritas': 'Tinggi',
          'selesai': 0,
        });
        await db1.close();

        final db = await openDatabase(
          path,
          version: AppDatabase.version,
          onConfigure: AppDatabase.onConfigure,
          onCreate: AppDatabase.onCreate,
          onUpgrade: AppDatabase.onUpgrade,
        );
        expect(AppDatabase.version, 2);
        final matkul = await MataKuliahRepository(db).perId(id);
        expect(matkul?.nama, 'Fisika');
        expect(matkul?.warna, 'orange');
        expect(matkul?.isArchived, isFalse);
        final tugas = await TugasRepository(db).daftar(FilterTugas.semua);
        expect(tugas, hasLength(1));
        expect(tugas.single.judul, 'PR lama');
        expect(tugas.single.deskripsi, 'catatan');
        expect(tugas.single.completedAt, isNull);
        final riwayat = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name = '${AppDatabase.riwayatTable}'",
        );
        expect(riwayat, hasLength(1));
        await db.close();
      } finally {
        await dir.delete(recursive: true);
      }
    });

    test('warna matkul roundtrip, invalid ditolak', () async {
      final db = await openV2();
      final repo = MataKuliahRepository(db);
      final id = await tambahMatkul(db, 'Desain', warna: 'blue');
      expect((await repo.perId(id))?.warna, 'blue');
      await expectLater(
        () => repo.tambah(MataKuliah(nama: 'X', warna: 'pink')),
        throwsA(anyOf(isA<ArgumentError>(), isA<AssertionError>())),
      );
      await db.close();
    });

    test('arsip tugas sembunyi dari daftar, pulihkan kembali', () async {
      final db = await openV2();
      final repo = TugasRepository(db);
      final matkulId = await tambahMatkul(db, 'Mat');
      final a = await tambahTugas(db, matkulId, 'A');
      final b = await tambahTugas(db, matkulId, 'B');

      expect(await repo.arsipkanBatch([a, b], sekarang: sekarang), 2);
      expect(await repo.daftar(FilterTugas.semua), isEmpty);
      expect(
        (await repo.daftarArsip()).map((t) => t.judul),
        containsAll(<String>['A', 'B']),
      );
      expect(
        await repo.daftar(FilterTugas.semua, termasukArsip: true),
        hasLength(2),
      );

      expect(await repo.pulihkan(a), isTrue);
      expect(
        (await repo.daftar(FilterTugas.semua)).map((t) => t.judul),
        <String>['A'],
      );
      expect(await repo.pulihkan(9999), isFalse);
      await db.close();
    });

    test('hapus batch catat riwayat Dihapus', () async {
      final db = await openV2();
      final repo = TugasRepository(db);
      final matkulId = await tambahMatkul(db, 'Mat');
      final a = await tambahTugas(db, matkulId, 'Buang 1');
      final b = await tambahTugas(db, matkulId, 'Buang 2');

      expect(await repo.hapusBatch([a, b]), 2);
      expect(await repo.daftar(FilterTugas.semua), isEmpty);
      final riwayat = await RiwayatRepository(db).daftar();
      expect(
        riwayat.where((r) => r['aksi'] == 'Dihapus').map((r) => r['judul']),
        containsAll(<String>['Buang 1', 'Buang 2']),
      );
      await db.close();
    });

    test('selesai catat riwayat dan isi completed_at', () async {
      final db = await openV2();
      final repo = TugasRepository(db);
      final matkulId = await tambahMatkul(db, 'Mat');
      final id = await tambahTugas(db, matkulId, 'Kerjakan');

      final selesai = await repo.toggleSelesai(id, sekarang: sekarang);
      expect(selesai?.selesai, isTrue);
      expect(selesai?.completedAt, isNotNull);
      final batal = await repo.toggleSelesai(id, sekarang: sekarang);
      expect(batal?.selesai, isFalse);
      expect(batal?.completedAt, isNull);

      final riwayat = await RiwayatRepository(db)
          .daftar(sejak: DateTime(2026, 2, 3));
      final aksi = riwayat.map((r) => r['aksi']);
      expect(aksi, contains('Selesai'));
      await db.close();
    });

    test('arsip matkul sembunyi, hapus batch hormati tugas aktif', () async {
      final db = await openV2();
      final matkul = MataKuliahRepository(db);
      final aktifId = await tambahMatkul(db, 'Aktif');
      await tambahTugas(db, aktifId, 'PR jalan');
      final arsipId = await tambahMatkul(db, 'Arsip');

      await expectLater(
        () => matkul.hapusBatch([aktifId, arsipId]),
        throwsA(isA<MatkulHasTugasException>()),
      );
      expect(await matkul.perId(aktifId), isNotNull);
      expect(await matkul.perId(arsipId), isNotNull);

      expect(await matkul.arsipkanBatch([aktifId], sekarang: sekarang), 1);
      expect((await matkul.semua()).map((m) => m.nama), <String>['Arsip']);
      expect(
        (await matkul.daftarArsip()).map((m) => m.nama),
        contains('Aktif'),
      );
      expect(await matkul.pulihkan(aktifId), isTrue);
      expect((await matkul.semua()).map((m) => m.nama), contains('Aktif'));
      await db.close();
    });

    test('hapus batch matkul catat judul', () async {
      final db = await openV2();
      final matkul = MataKuliahRepository(db);
      final id = await tambahMatkul(db, 'Sejarah');

      await matkul.hapusBatch([id]);

      expect(await matkul.perId(id), isNull);
      final riwayat = await RiwayatRepository(db).daftar();
      expect(
        riwayat.where((r) => r['aksi'] == 'Dihapus').map((r) => r['judul']),
        contains('Sejarah'),
      );
      await db.close();
    });

    test('hapus matkul bertugas arsip saja diizinkan', () async {
      final db = await openV2();
      final matkul = MataKuliahRepository(db);
      final tugas = TugasRepository(db);
      final id = await tambahMatkul(db, 'Lama');
      final t = await tambahTugas(db, id, 'PR arsip');
      await tugas.arsipkanBatch([t], sekarang: sekarang);

      await matkul.hapus(id);
      expect(await matkul.perId(id), isNull);
      expect(await tugas.perId(t), isNull);
      await db.close();
    });
  });
}
