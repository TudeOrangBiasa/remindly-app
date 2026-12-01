import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:remindly_app/app.dart';
import 'package:remindly_app/theme/theme_mode_scope.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/theme_toggle.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  tearDownAll(() async {
    final file = File(p.join(await getDatabasesPath(), 'theme_mode.pref'));
    if (file.existsSync()) file.deleteSync();
  });

  testWidgets('toggle gelap ganti brightness tiap halaman', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(const RemindlyApp());
    });
    await tester.pump();

    BuildContext konteks(String teks) => tester.element(find.text(teks).first);

    expect(Theme.of(konteks('Beranda')).brightness, Brightness.light);
    expect(
      Theme.of(konteks('Beranda')).colorScheme.onSurface,
      AppTokens.lightTextPrimary,
    );
    expect(
      Theme.of(konteks('Beranda')).colorScheme.surface,
      AppTokens.lightBackground,
    );
    expect(
      Theme.of(konteks('Beranda')).colorScheme.primary,
      AppTokens.primaryOrange,
    );

    await tester.tap(find.byType(ThemeToggle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(Theme.of(konteks('Beranda')).brightness, Brightness.dark);
    expect(
      Theme.of(konteks('Beranda')).colorScheme.onSurface,
      AppTokens.darkTextPrimary,
    );
    expect(
      Theme.of(konteks('Beranda')).colorScheme.primary,
      AppTokens.primaryOrangeDark,
    );
    expect(
      Theme.of(konteks('Beranda')).colorScheme.surface,
      AppTokens.darkBackground,
    );

    await tester.tap(find.bySemanticsLabel('Tugas'));
    await tester.pump();
    expect(Theme.of(konteks('Tugas')).brightness, Brightness.dark);

    await tester.tap(find.bySemanticsLabel('Mata Kuliah'));
    await tester.pump();
    expect(Theme.of(konteks('Mata Kuliah')).brightness, Brightness.dark);

    await tester.tap(find.byType(ThemeToggle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(Theme.of(konteks('Mata Kuliah')).brightness, Brightness.light);
    expect(
      Theme.of(konteks('Mata Kuliah')).colorScheme.onSurface,
      AppTokens.lightTextPrimary,
    );
  });

  testWidgets('mengikuti preferensi sistem dan simpan pilihan saat restart', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.runAsync(() async {
      final saved = await ThemeModeController.loadSaved();
      expect(saved, ThemeMode.system);
      await tester.pumpWidget(RemindlyApp(initialThemeMode: saved));
    });
    await tester.pump();

    expect(
      Theme.of(tester.element(find.text('Beranda').first)).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byType(ThemeToggle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      Theme.of(tester.element(find.text('Beranda').first)).brightness,
      Brightness.light,
    );

    late ThemeMode reloaded;
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      reloaded = await ThemeModeController.loadSaved();
    });
    expect(reloaded, ThemeMode.light);

    await tester.longPress(find.byType(ThemeToggle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Mengikuti tema sistem'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Beranda').first)).brightness,
      Brightness.dark,
    );
    await tester.pump(const Duration(seconds: 11));
  });
}
