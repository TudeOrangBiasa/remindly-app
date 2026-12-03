import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/pages/courses_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Future<void> tunggu(WidgetTester tester, Finder target) async {
    for (var i = 0; i < 25; i++) {
      await tester.pump();
      await biarDbSelesai(tester);
      if (target.evaluate().isNotEmpty) return;
    }
  }

  testWidgets('judul mata kuliah tetap saat kartu digulir', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 500));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = await bukaDb(tester);
    final repo = MataKuliahRepository(db);
    for (var i = 1; i <= 8; i++) {
      await bacaDb(tester, () => repo.tambah(MataKuliah(nama: 'Matkul $i')));
    }
    await tester.pumpWidget(MaterialApp(home: CoursesPage(db: db)));
    await tunggu(tester, find.text('Matkul 8'));

    final judul = tester.getTopLeft(find.text('Mata Kuliah')).dy;
    final kartu = tester.getTopLeft(find.text('Matkul 1')).dy;
    expect(kartu, greaterThan(judul));

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pump();

    expect(tester.getTopLeft(find.text('Mata Kuliah')).dy, judul);
    expect(tester.getTopLeft(find.text('Matkul 1')).dy, lessThan(kartu - 40));
    await tutupDb(tester, db);
  });

  testWidgets('judul pilih tetap saat kartu digulir', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 500));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = await bukaDb(tester);
    final repo = MataKuliahRepository(db);
    for (var i = 1; i <= 8; i++) {
      await bacaDb(tester, () => repo.tambah(MataKuliah(nama: 'Matkul $i')));
    }
    await tester.pumpWidget(MaterialApp(home: CoursesPage(db: db)));
    await tunggu(tester, find.text('Matkul 1'));
    await tester.tap(find.bySemanticsLabel('Opsi'));
    await tunggu(tester, find.text('0 Dipilih'));

    final judul = tester.getTopLeft(find.text('0 Dipilih')).dy;
    final kartu = tester.getTopLeft(find.text('Matkul 1')).dy;

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pump();

    expect(tester.getTopLeft(find.text('0 Dipilih')).dy, judul);
    expect(tester.getTopLeft(find.text('Matkul 1')).dy, lessThan(kartu - 40));
    await tutupDb(tester, db);
  });
}
