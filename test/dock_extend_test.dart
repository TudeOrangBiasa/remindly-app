import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/pages/courses_page.dart';
import 'package:remindly_app/pages/home_page.dart';
import 'package:remindly_app/pages/task_list_page.dart';
import 'package:remindly_app/widgets/floating_dock.dart';
import 'package:remindly_app/widgets/multi_select_action_bar.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_helpers.dart';

Finder gulirVertikal() {
  return find.byWidgetPredicate(
    (widget) =>
        widget is Scrollable && widget.axisDirection == AxisDirection.down,
  );
}

void harapkanDiBelakangDock(WidgetTester tester) {
  final dock = tester.getRect(find.byType(FloatingDock));
  final badan = tester.getRect(gulirVertikal());
  expect(badan.bottom, greaterThan(dock.top + 8));
}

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

  testWidgets('beranda daftar lewat di belakang dock', (tester) async {
    final db = await bukaDb(tester);
    await tester.pumpWidget(MaterialApp(home: HomePage(db: db)));
    await tunggu(tester, find.text('Beranda'));

    expect(tester.widget<Scaffold>(find.byType(Scaffold)).extendBody, isTrue);
    harapkanDiBelakangDock(tester);
    await tutupDb(tester, db);
  });

  testWidgets('tugas daftar lewat di belakang dock, aksi pilih tidak', (
    tester,
  ) async {
    final db = await bukaDb(tester);
    final matkul = await bacaDb(
      tester,
      () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Fisika')),
    );
    await bacaDb(
      tester,
      () => TugasRepository(db).tambah(
        Tugas(
          matkulId: matkul,
          judul: 'PR 1',
          deadline: DateTime.now().add(const Duration(days: 2)),
        ),
      ),
    );
    await tester.pumpWidget(MaterialApp(home: TaskListPage(db: db)));
    await tunggu(tester, find.text('PR 1'));

    expect(tester.widget<Scaffold>(find.byType(Scaffold)).extendBody, isTrue);
    harapkanDiBelakangDock(tester);

    await tester.tap(find.bySemanticsLabel('Opsi'));
    await tester.pump();
    final aksi = tester.getRect(find.byType(MultiSelectActionBar));
    final badan = tester.getRect(gulirVertikal());
    expect(badan.bottom, lessThanOrEqualTo(aksi.top + 1));
    await tutupDb(tester, db);
  });

  testWidgets('matkul daftar lewat di belakang dock, aksi pilih tidak', (
    tester,
  ) async {
    final db = await bukaDb(tester);
    await bacaDb(
      tester,
      () =>
          MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Matematika')),
    );
    await tester.pumpWidget(MaterialApp(home: CoursesPage(db: db)));
    await tunggu(tester, find.text('Matematika'));

    expect(tester.widget<Scaffold>(find.byType(Scaffold)).extendBody, isTrue);
    harapkanDiBelakangDock(tester);

    await tester.tap(find.bySemanticsLabel('Opsi'));
    await tester.pump();
    final aksi = tester.getRect(find.byType(MultiSelectActionBar));
    final badan = tester.getRect(gulirVertikal());
    expect(badan.bottom, lessThanOrEqualTo(aksi.top + 1));
    await tutupDb(tester, db);
  });
}
