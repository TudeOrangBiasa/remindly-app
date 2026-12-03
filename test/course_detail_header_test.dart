import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/pages/course_detail_page.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/multi_select_header.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('header pilih detail sejajar tepi halaman', (tester) async {
    const lebar = 360.0;
    await tester.binding.setSurfaceSize(const Size(lebar, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = await bukaDb(tester);
    final id = await bacaDb(
      tester,
      () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Fisika')),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: CourseDetailPage(courseId: id, db: db),
      ),
    );
    for (var i = 0; i < 25; i++) {
      await tester.pump();
      await biarDbSelesai(tester);
      if (find.text('Fisika').evaluate().isNotEmpty) break;
    }

    await tester.tap(find.bySemanticsLabel('Opsi'));
    for (var i = 0; i < 25; i++) {
      await tester.pump();
      await biarDbSelesai(tester);
      if (find.byType(MultiSelectHeader).evaluate().isNotEmpty) break;
    }

    final kotak = tester.getRect(find.byType(MultiSelectHeader));
    expect(kotak.left, AppTokens.headerEdge);
    expect(kotak.right, lebar - AppTokens.headerEdge);
    await tutupDb(tester, db);
  });
}
