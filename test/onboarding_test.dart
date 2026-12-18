import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/app.dart';
import 'package:remindly_app/pages/home_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_helpers.dart';

Future<void> pumpTur(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const RemindlyApp(initialOnboardingDone: false));
  for (var i = 0; i < 6; i++) {
    await biarDbSelesai(tester);
    await tester.pump(const Duration(milliseconds: 300));
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('tur muncul di langkah pertama dengan sorotan hero', (
    tester,
  ) async {
    await pumpTur(tester);

    expect(find.text('Progres tugasmu di sini'), findsOneWidget);
    expect(find.text('Lewati tur'), findsOneWidget);
    expect(find.text('Beranda'), findsWidgets);
  });

  testWidgets('lanjut berpindah ke anotasi tab tugas', (tester) async {
    await pumpTur(tester);

    await tester.tap(find.text('Lanjut'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Progres tugasmu di sini'), findsNothing);
    expect(find.text('Tab Tugas'), findsOneWidget);
    expect(find.text('Ke tab Tugas'), findsOneWidget);
  });

  testWidgets('lewati tur menutup tur dan kembali ke beranda', (tester) async {
    await pumpTur(tester);

    await tester.tap(find.text('Lewati tur'));
    await tester.pumpAndSettle();

    expect(find.text('Progres tugasmu di sini'), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('tur tidak muncul bila onboarding sudah selesai', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const RemindlyApp());
    await biarDbSelesai(tester);
    await tester.pumpAndSettle();

    expect(find.text('Progres tugasmu di sini'), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
  });
}
