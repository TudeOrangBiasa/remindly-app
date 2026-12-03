import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/riwayat_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/pages/archive_history_page.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Future<void> pompaSampai(WidgetTester tester, Finder target) async {
    for (var i = 0; i < 25; i++) {
      await tester.pump();
      await biarDbSelesai(tester);
      if (target.evaluate().isNotEmpty) return;
    }
  }

  testWidgets('tab arsip memuat, filter, dan pulihkan', (tester) async {
    final db = await bukaDb(tester);
    final kini = DateTime.now();
    final matkul = await bacaDb(
      tester,
      () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Jarkom')),
    );
    final tugasArsip = await bacaDb(
      tester,
      () => TugasRepository(db).tambah(
        Tugas(
          matkulId: matkul,
          judul: 'Resume Bab 4',
          deadline: kini.add(const Duration(days: 3)),
        ),
      ),
    );
    final tugasSelesai = await bacaDb(
      tester,
      () => TugasRepository(db).tambah(
        Tugas(
          matkulId: matkul,
          judul: 'Latihan Soal',
          deadline: kini.add(const Duration(days: 4)),
        ),
      ),
    );
    final tugasHapus = await bacaDb(
      tester,
      () => TugasRepository(db).tambah(
        Tugas(
          matkulId: matkul,
          judul: 'Catatan Pertemuan',
          deadline: kini.add(const Duration(days: 5)),
        ),
      ),
    );
    await bacaDb(
      tester,
      () => TugasRepository(db).arsipkanBatch(<int>[tugasArsip]),
    );
    await bacaDb(
      tester,
      () => MataKuliahRepository(db).arsipkanBatch(<int>[matkul]),
    );
    await bacaDb(tester, () => TugasRepository(db).toggleSelesai(tugasSelesai));
    await bacaDb(tester, () => TugasRepository(db).hapus(tugasHapus));

    await tester.pumpWidget(MaterialApp(home: ArchiveHistoryPage(db: db)));
    await pompaSampai(tester, find.text('Arsip (2)'));

    expect(find.text('Arsip & Riwayat'), findsOneWidget);
    expect(find.text('Arsip (2)'), findsOneWidget);
    expect(find.text('Riwayat (2)'), findsOneWidget);
    expect(find.text('Semua (2)'), findsOneWidget);
    expect(find.text('Tugas (1)'), findsOneWidget);
    expect(find.text('Mata Kuliah (1)'), findsOneWidget);
    expect(find.text('Resume Bab 4'), findsOneWidget);
    expect(find.text('Jarkom'), findsOneWidget);
    final chip = tester.widget<ChoiceChip>(
      find.byKey(const Key('arsip-filter-tugas')),
    );
    expect(chip.backgroundColor, AppTokens.bannerSurface(Brightness.light));
    expect(chip.chipAnimationStyle?.selectAnimation?.duration, Duration.zero);

    await tester.tap(find.byKey(const Key('arsip-filter-tugas')));
    await tester.pump();
    expect(find.text('Jarkom'), findsNothing);
    expect(find.text('Resume Bab 4'), findsOneWidget);
    await tester.tap(find.byKey(const Key('arsip-filter-semua')));
    await tester.pump();

    await tester.tap(find.byKey(Key('pulihkan-tugas-$tugasArsip')));
    await pompaSampai(tester, find.text('Arsip (1)'));

    final arsip = await bacaDb(tester, () => TugasRepository(db).daftarArsip());
    expect(arsip, isEmpty);
    final aktif = await bacaDb(
      tester,
      () => TugasRepository(db).daftar(FilterTugas.semua),
    );
    expect(aktif.map((t) => t.judul), contains('Resume Bab 4'));

    await tester.tap(find.byKey(Key('pulihkan-matkul-$matkul')));
    await pompaSampai(tester, find.text('Arsip (0)'));
    final aktifMatkul = await bacaDb(
      tester,
      () => MataKuliahRepository(db).semua(),
    );
    expect(aktifMatkul.map((m) => m.nama), contains('Jarkom'));
    await tutupDb(tester, db);
  });

  testWidgets('tab riwayat menampilkan selesai dan dihapus', (tester) async {
    final db = await bukaDb(tester);
    final matkul = await bacaDb(
      tester,
      () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Kalkulus')),
    );
    final selesai = await bacaDb(
      tester,
      () => TugasRepository(db).tambah(
        Tugas(
          matkulId: matkul,
          judul: 'PR 2 Kalkulus',
          deadline: DateTime.now().add(const Duration(days: 2)),
        ),
      ),
    );
    final hapus = await bacaDb(
      tester,
      () => TugasRepository(db).tambah(
        Tugas(
          matkulId: matkul,
          judul: 'Tugas Dibuang',
          deadline: DateTime.now().add(const Duration(days: 3)),
        ),
      ),
    );
    await bacaDb(tester, () => TugasRepository(db).toggleSelesai(selesai));
    await bacaDb(tester, () => TugasRepository(db).hapus(hapus));
    await bacaDb(
      tester,
      () => RiwayatRepository(db).catat(
        aksi: 'Selesai',
        judul: 'Tugas Kadaluwarsa',
        waktu: DateTime.now().subtract(const Duration(days: 40)),
      ),
    );

    await tester.pumpWidget(MaterialApp(home: ArchiveHistoryPage(db: db)));
    await pompaSampai(tester, find.text('Riwayat (2)'));

    await tester.tap(find.text('Riwayat (2)'));
    await tester.pump();
    expect(find.text('Semua (2)'), findsOneWidget);
    expect(find.text('Selesai (1)'), findsOneWidget);
    expect(find.text('Dihapus (1)'), findsOneWidget);
    expect(find.text('PR 2 Kalkulus'), findsOneWidget);
    expect(find.text('Tugas Dibuang'), findsOneWidget);
    expect(find.text('Tugas Kadaluwarsa'), findsNothing);
    expect(find.textContaining('Selesai hari ini'), findsOneWidget);
    expect(find.textContaining('Dihapus hari ini'), findsOneWidget);

    await tester.tap(find.byKey(const Key('riwayat-filter-dihapus')));
    await tester.pump();
    expect(find.text('Tugas Dibuang'), findsOneWidget);
    expect(find.text('PR 2 Kalkulus'), findsNothing);
    await tutupDb(tester, db);
  });

  testWidgets('geser kanan kartu arsip memulihkan item', (tester) async {
    final db = await bukaDb(tester);
    final matkul = await bacaDb(
      tester,
      () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Kimia')),
    );
    final tugas = await bacaDb(
      tester,
      () => TugasRepository(db).tambah(
        Tugas(
          matkulId: matkul,
          judul: 'Praktikum Arsip',
          deadline: DateTime.now().add(const Duration(days: 2)),
        ),
      ),
    );
    await bacaDb<int>(
      tester,
      () => TugasRepository(db).arsipkanBatch(<int>[tugas]),
    );

    await tester.pumpWidget(MaterialApp(home: ArchiveHistoryPage(db: db)));
    await pompaSampai(tester, find.text('Praktikum Arsip'));

    await tester.drag(find.text('Praktikum Arsip'), const Offset(600, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await pompaSampai(tester, find.text('Belum ada item di arsip.'));

    expect(find.text('Praktikum Arsip'), findsNothing);
    final aktif = await bacaDb(
      tester,
      () => TugasRepository(db).daftar(FilterTugas.semua),
    );
    expect(aktif.map((t) => t.judul), contains('Praktikum Arsip'));
    await tutupDb(tester, db);
  });
}
