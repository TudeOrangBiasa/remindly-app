import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/pages/courses_page.dart';
import 'package:remindly_app/pages/task_list_page.dart';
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

  Future<int> tanamMatkul(WidgetTester tester, Database db, String nama) {
    return bacaDb(
      tester,
      () => MataKuliahRepository(db).tambah(MataKuliah(nama: nama)),
    );
  }

  Future<int> tanamTugas(
    WidgetTester tester,
    Database db,
    int matkulId,
    String judul,
    int hari,
  ) {
    return bacaDb(
      tester,
      () => TugasRepository(db).tambah(
        Tugas(
          matkulId: matkulId,
          judul: judul,
          deadline: DateTime.now().add(Duration(days: hari)),
        ),
      ),
    );
  }

  group('Multi-select tugas', () {
    testWidgets('pilih semua lalu arsipkan', (tester) async {
      final db = await bukaDb(tester);
      final matkul = await tanamMatkul(tester, db, 'Matematika');
      await tanamTugas(tester, db, matkul, 'PR 1', 1);
      await tanamTugas(tester, db, matkul, 'PR 2', 2);
      await tester.pumpWidget(MaterialApp(home: TaskListPage(db: db)));
      await pompaSampai(tester, find.text('PR 1'));

      await tester.tap(find.bySemanticsLabel('Opsi'));
      await tester.pump();
      expect(find.text('0 Dipilih'), findsOneWidget);

      await tester.tap(find.text('Pilih semua'));
      await tester.pump();
      expect(find.text('2 Dipilih'), findsOneWidget);
      expect(find.text('Hapus (2)'), findsOneWidget);

      await tester.tap(find.text('Arsipkan'));
      await pompaSampai(tester, find.textContaining('Belum ada tugas'));

      final aktif = await bacaDb(
        tester,
        () => TugasRepository(db).daftar(FilterTugas.semua),
      );
      final arsip = await bacaDb(
        tester,
        () => TugasRepository(db).daftarArsip(),
      );
      expect(aktif, isEmpty);
      expect(arsip.map((t) => t.judul), containsAll(<String>['PR 1', 'PR 2']));
      await tutupDb(tester, db);
    });

    testWidgets('pilih semua lalu hapus dengan konfirmasi', (tester) async {
      final db = await bukaDb(tester);
      final matkul = await tanamMatkul(tester, db, 'Fisika');
      await tanamTugas(tester, db, matkul, 'PR 1', 1);
      await tanamTugas(tester, db, matkul, 'PR 2', 2);
      await tester.pumpWidget(MaterialApp(home: TaskListPage(db: db)));
      await pompaSampai(tester, find.text('PR 1'));

      await tester.tap(find.bySemanticsLabel('Opsi'));
      await tester.pump();
      await tester.tap(find.text('Pilih semua'));
      await tester.pump();
      await tester.tap(find.text('Hapus (2)'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus 2 tugas?'), findsOneWidget);
      await tester.tap(find.text('Hapus').last);
      await pompaSampai(tester, find.textContaining('Belum ada tugas'));

      final aktif = await bacaDb(
        tester,
        () => TugasRepository(db).daftar(FilterTugas.semua),
      );
      expect(aktif, isEmpty);
      await tutupDb(tester, db);
    });

    testWidgets('batal keluar dari mode pilih', (tester) async {
      final db = await bukaDb(tester);
      final matkul = await tanamMatkul(tester, db, 'Kimia');
      await tanamTugas(tester, db, matkul, 'PR 1', 1);
      await tester.pumpWidget(MaterialApp(home: TaskListPage(db: db)));
      await pompaSampai(tester, find.text('PR 1'));

      await tester.tap(find.bySemanticsLabel('Opsi'));
      await tester.pump();
      await tester.tap(find.text('Batal'));
      await tester.pump();
      expect(find.text('Tugas'), findsWidgets);
      expect(find.text('0 Dipilih'), findsNothing);
      expect(find.byType(FloatingActionButton), findsWidgets);
      await tutupDb(tester, db);
    });
  });

  group('Multi-select mata kuliah', () {
    testWidgets('pilih semua lalu arsipkan matkul', (tester) async {
      final db = await bukaDb(tester);
      await tanamMatkul(tester, db, 'Matematika');
      await tanamMatkul(tester, db, 'Fisika');
      await tester.pumpWidget(MaterialApp(home: CoursesPage(db: db)));
      await pompaSampai(tester, find.text('Matematika'));

      await tester.tap(find.bySemanticsLabel('Opsi'));
      await tester.pump();
      await tester.tap(find.text('Pilih semua'));
      await tester.pump();
      expect(find.text('2 Dipilih'), findsOneWidget);

      await tester.tap(find.text('Arsipkan'));
      await pompaSampai(tester, find.textContaining('Belum ada mata kuliah'));

      final aktif = await bacaDb(
        tester,
        () => MataKuliahRepository(db).semua(),
      );
      final arsip = await bacaDb(
        tester,
        () => MataKuliahRepository(db).daftarArsip(),
      );
      expect(aktif, isEmpty);
      expect(
        arsip.map((m) => m.nama),
        containsAll(<String>['Matematika', 'Fisika']),
      );
      await tutupDb(tester, db);
    });

    testWidgets('hapus matkul bertugas aktif ditolak', (tester) async {
      final db = await bukaDb(tester);
      final id = await tanamMatkul(tester, db, 'Biologi');
      await tanamTugas(tester, db, id, 'PR 1', 1);
      await tester.pumpWidget(MaterialApp(home: CoursesPage(db: db)));
      await pompaSampai(tester, find.text('Biologi'));

      await tester.tap(find.bySemanticsLabel('Opsi'));
      await tester.pump();
      await tester.tap(find.text('Pilih semua'));
      await tester.pump();
      await tester.tap(find.text('Hapus (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus').last);
      await pompaSampai(tester, find.textContaining('Tidak bisa hapus'));

      expect(find.textContaining('Tidak bisa hapus'), findsOneWidget);
      expect(
        await bacaDb(tester, () => MataKuliahRepository(db).perId(id)),
        isNotNull,
      );
      await tutupDb(tester, db);
    });
  });
}
