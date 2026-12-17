import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/pages/course_detail_page.dart';
import 'package:remindly_app/pages/courses_page.dart';
import 'package:remindly_app/pages/home_page.dart';
import 'package:remindly_app/pages/task_form_page.dart';
import 'package:remindly_app/pages/task_list_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Future<int> tanamMatkul(Database db, WidgetTester tester) {
    return bacaDb(
      tester,
      () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Fisika')),
    );
  }

  Future<void> tanamTugas(
    Database db,
    WidgetTester tester,
    int matkul, {
    bool selesai = false,
  }) {
    return bacaDb(
      tester,
      () => TugasRepository(db).tambah(
        Tugas(
          matkulId: matkul,
          judul: 'PR 1',
          deadline: DateTime.now().add(const Duration(days: 1)),
          selesai: selesai,
        ),
      ),
    );
  }

  Future<void> tunggu(WidgetTester tester, Finder target) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump();
      await biarDbSelesai(tester);
      await tester.pump();
      if (target.evaluate().isNotEmpty) return;
    }
  }

  Future<void> pumpBeranda(WidgetTester tester, Database db) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: HomePage(db: db)));
    await tunggu(tester, find.text('Tugas terdekat'));
  }

  Future<void> pumpDaftar(WidgetTester tester, Database db) async {
    await tester.pumpWidget(MaterialApp(home: TaskListPage(db: db)));
    await tunggu(tester, find.text('PR 1'));
  }

  group('Navigasi 03b', () {
    testWidgets('baris beranda buka detail dan kembali refresh', (
      tester,
    ) async {
      final db = await bukaDb(tester);
      final matkul = await tanamMatkul(db, tester);
      await tanamTugas(db, tester, matkul);
      await pumpBeranda(tester, db);

      await tester.ensureVisible(find.text('PR 1').first);
      await tester.tap(find.text('PR 1').first);
      await tunggu(tester, find.text('0 dari 1 tugas selesai'));
      expect(find.byType(CourseDetailPage), findsOneWidget);
      expect(find.text('0 dari 1 tugas selesai'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tunggu(tester, find.text('PR 1'));
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.text('PR 1'), findsOneWidget);
      await tutupDb(tester, db);
    });

    testWidgets('baris tugas buka form ubah dan simpan refresh', (
      tester,
    ) async {
      final db = await bukaDb(tester);
      final matkul = await tanamMatkul(db, tester);
      await tanamTugas(db, tester, matkul);
      await pumpDaftar(tester, db);

      await tester.tap(find.text('PR 1'));
      await tunggu(tester, find.byType(TaskFormPage));
      await tester.pumpAndSettle();
      expect(find.byType(TaskFormPage), findsOneWidget);

      await tester.enterText(find.byKey(const Key('judul')), 'PR 1 revisi');
      await tester.ensureVisible(find.byKey(const Key('simpan')));
      await tester.tap(find.byKey(const Key('simpan')));
      for (var i = 0; i < 20; i++) {
        await tester.pump();
        await biarDbSelesai(tester);
        await tester.pumpAndSettle();
        if (find.text('Ubah Tugas').evaluate().isEmpty &&
            find.text('PR 1 revisi').evaluate().isNotEmpty) {
          break;
        }
      }

      expect(find.byType(TaskListPage), findsOneWidget);
      expect(find.text('Ubah Tugas'), findsNothing);
      expect(find.text('PR 1 revisi'), findsOneWidget);
      await tutupDb(tester, db);
    });

    testWidgets('fab beranda buka form dan batal kembali', (tester) async {
      final db = await bukaDb(tester);
      await pumpBeranda(tester, db);

      await tester.tap(find.bySemanticsIdentifier('tambah-dock'));
      await tunggu(tester, find.byType(TaskFormPage));
      expect(find.byType(TaskFormPage), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tunggu(tester, find.text('Belum ada tugas'));
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.text('Belum ada tugas'), findsOneWidget);
      await tutupDb(tester, db);
    });
  });

  testWidgets('baru dan lihat semua pindah tab, dock tetap hidup', (
    tester,
  ) async {
    final db = await bukaDb(tester);
    final matkul = await tanamMatkul(db, tester);
    await tanamTugas(db, tester, matkul);
    await tester.pumpWidget(_HostTab(db: db));
    await tunggu(tester, find.text('Lihat semua'));

    await tester.tap(find.text('Baru'));
    await tunggu(tester, find.text('Fisika'));
    expect(find.byType(CoursesPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);

    await tester.tap(find.bySemanticsLabel('Beranda'));
    await tunggu(tester, find.text('PR 1'));
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(CoursesPage), findsNothing);

    await tester.tap(find.text('Lihat semua'));
    await tunggu(tester, find.text('PR 1'));
    expect(find.byType(TaskListPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);

    await tester.tap(find.bySemanticsLabel('Mata Kuliah'));
    await tunggu(tester, find.text('Fisika'));
    expect(find.byType(CoursesPage), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Beranda'));
    await tunggu(tester, find.text('PR 1'));
    expect(find.byType(HomePage), findsOneWidget);
    await tutupDb(tester, db);
  });
}

class _HostTab extends StatefulWidget {
  const new({required this.db});

  final Database db;

  @override
  State<_HostTab> createState() => _HostTabState();
}

class _HostTabState extends State<_HostTab> {
  int _tab = 0;

  void _pindah(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    final halaman = switch (_tab) {
      1 => TaskListPage(db: widget.db, onPindahTab: _pindah),
      2 => CoursesPage(db: widget.db, onPindahTab: _pindah),
      _ => HomePage(db: widget.db, onPindahTab: _pindah),
    };
    return MaterialApp(home: halaman);
  }
}
