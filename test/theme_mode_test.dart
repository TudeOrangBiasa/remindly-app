import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/app.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/theme_toggle.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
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
}
