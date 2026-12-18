import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/pages/onboarding_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_helpers.dart';

Future<void> pumpOnboarding(
  WidgetTester tester,
  Database db,
  VoidCallback onSelesai,
) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: OnboardingPage(db: db, onSelesai: onSelesai),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('first run tampil langkah mata kuliah', (tester) async {
    final db = await bukaDb(tester);
    await pumpOnboarding(tester, db, () {});

    expect(find.text('Mulai dari mata kuliahmu'), findsOneWidget);
    expect(find.text('Lewati'), findsOneWidget);
    expect(find.bySemanticsLabel('Langkah 1 dari 3'), findsOneWidget);
    await tutupDb(tester, db);
  });

  testWidgets('nama kosong ditolak validator di langkah pertama', (
    tester,
  ) async {
    final db = await bukaDb(tester);
    var selesai = false;
    await pumpOnboarding(tester, db, () => selesai = true);

    await tester.tap(find.text('Lanjut'));
    await biarDbSelesai(tester);
    await tester.pumpAndSettle();

    expect(find.text('Nama mata kuliah wajib diisi'), findsOneWidget);
    expect(find.text('Mulai dari mata kuliahmu'), findsOneWidget);
    expect(selesai, isFalse);
    await tutupDb(tester, db);
  });

  testWidgets('alur penuh membuat matkul dan tugas nyata lalu selesai', (
    tester,
  ) async {
    final db = await bukaDb(tester);
    var selesai = 0;
    await pumpOnboarding(tester, db, () => selesai++);

    await tester.enterText(find.byType(TextFormField).first, 'Kalkulus');
    await tester.tap(find.text('Lanjut'));
    await biarDbSelesai(tester);
    await tester.pumpAndSettle();
    expect(find.text('Satu tugas pertama'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'PR 1 Bab 3');
    await tester.tap(find.text('Lanjut'));
    await biarDbSelesai(tester);
    await tester.pumpAndSettle();
    expect(find.text('Ingatkan sebelum deadline'), findsOneWidget);
    expect(selesai, 0);

    await tester.tap(find.text('Izinkan notifikasi'));
    await tester.pumpAndSettle();
    expect(selesai, 1);

    final matkul = await bacaDb(tester, () => MataKuliahRepository(db).semua());
    expect(matkul.single.nama, 'Kalkulus');
    final tugas = await bacaDb(
      tester,
      () => TugasRepository(db).daftar(FilterTugas.semua),
    );
    expect(tugas.single.judul, 'PR 1 Bab 3');
    expect(tugas.single.matkulId, matkul.single.id);
    expect(tugas.single.prioritas.label, 'Sedang');
    final besok = DateTime.now().add(const Duration(days: 1));
    expect(tugas.single.deadline.day, besok.day);
    expect(tugas.single.deadline.month, besok.month);
    await tutupDb(tester, db);
  });

  testWidgets('judul kosong ditolak validator di langkah tugas', (
    tester,
  ) async {
    final db = await bukaDb(tester);
    await pumpOnboarding(tester, db, () {});

    await tester.enterText(find.byType(TextFormField).first, 'Kalkulus');
    await tester.tap(find.text('Lanjut'));
    await biarDbSelesai(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut'));
    await biarDbSelesai(tester);
    await tester.pumpAndSettle();

    expect(find.text('Judul tugas wajib diisi'), findsOneWidget);
    expect(find.text('Satu tugas pertama'), findsOneWidget);
    await tutupDb(tester, db);
  });

  testWidgets('lewati di langkah pertama selesai tanpa data', (tester) async {
    final db = await bukaDb(tester);
    var selesai = 0;
    await pumpOnboarding(tester, db, () => selesai++);

    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(selesai, 1);
    final matkul = await bacaDb(tester, () => MataKuliahRepository(db).semua());
    expect(matkul, isEmpty);
    await tutupDb(tester, db);
  });

  testWidgets('lewati dulu di langkah izin tetap selesai', (tester) async {
    final db = await bukaDb(tester);
    var selesai = 0;
    await pumpOnboarding(tester, db, () => selesai++);

    await tester.enterText(find.byType(TextFormField).first, 'Kalkulus');
    await tester.tap(find.text('Lanjut'));
    await biarDbSelesai(tester);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'PR 1');
    await tester.tap(find.text('Lanjut'));
    await biarDbSelesai(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lewati dulu'));
    await tester.pumpAndSettle();

    expect(selesai, 1);
    await tutupDb(tester, db);
  });
}
