import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/pages/task_form_page.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/segmented_pill_track.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_helpers.dart';

Future<void> pumpForm(WidgetTester tester, Database db, {Tugas? awal}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: TaskFormPage(db: db, awal: awal),
    ),
  );
  await tester.pump();
  await biarDbSelesai(tester);
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Form tugas REM-05a', () {
    testWidgets('simpan tugas valid', (tester) async {
      final db = await bukaDb(tester);
      await bacaDb(
        tester,
        () =>
            MataKuliahRepository(db)
                .tambah(const MataKuliah(nama: 'Matematika')),
      );
      await pumpForm(tester, db);

      await tester.tap(find.text('Matematika'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('judul')), 'PR 1');
      await tester.enterText(find.byKey(const Key('deskripsi')), 'Catatan');
      await tester.ensureVisible(find.byKey(const Key('simpan')));
      await tester.tap(find.byKey(const Key('simpan')));
      await tester.pump();
      await biarDbSelesai(tester);
      await tester.pumpAndSettle();

      final daftar = await bacaDb(
        tester,
        () => TugasRepository(db).daftar(FilterTugas.semua),
      );
      expect(daftar, hasLength(1));
      expect(daftar.single.judul, 'PR 1');
      expect(daftar.single.deskripsi, 'Catatan');
      expect(daftar.single.prioritas, Prioritas.sedang);
      final besok = DateTime.now().add(const Duration(days: 1));
      expect(daftar.single.deadline.day, besok.day);
      for (var i = 0; i < 20; i++) {
        await tester.pump();
        await biarDbSelesai(tester);
        await tester.pumpAndSettle();
        if (find.byKey(const Key('simpan')).evaluate().isEmpty) break;
      }
      expect(find.byKey(const Key('simpan')), findsNothing);
      await tutupDb(tester, db);
    });

    testWidgets('judul kosong ditolak', (tester) async {
      final db = await bukaDb(tester);
      await bacaDb(
        tester,
        () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Fisika')),
      );
      await pumpForm(tester, db);

      await tester.ensureVisible(find.byKey(const Key('simpan')));
      await tester.tap(find.byKey(const Key('simpan')));
      await tester.pumpAndSettle();

      expect(find.text('Judul wajib diisi'), findsOneWidget);
      expect(find.text('Pilih mata kuliah.'), findsOneWidget);
      expect(find.text('Pilih batas waktu.'), findsNothing);
      final daftar = await bacaDb(
        tester,
        () => TugasRepository(db).daftar(FilterTugas.semua),
      );
      expect(daftar, isEmpty);
      await tutupDb(tester, db);
    });

    testWidgets('tanpa matkul tampil pesan', (tester) async {
      final db = await bukaDb(tester);
      await pumpForm(tester, db);

      expect(find.textContaining('Belum ada mata kuliah'), findsOneWidget);
      expect(find.byKey(const Key('simpan')), findsNothing);
      await tutupDb(tester, db);
    });

    testWidgets('ubah prefill dan simpan', (tester) async {
      final db = await bukaDb(tester);
      final matkul = await bacaDb(
        tester,
        () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Kimia')),
      );
      final tugasRepo = TugasRepository(db);
      final besok = DateTime.now().add(const Duration(days: 1));
      final id = await bacaDb(
        tester,
        () => tugasRepo.tambah(
          Tugas(matkulId: matkul, judul: 'PR lama', deadline: besok),
        ),
      );
      final awal = await bacaDb(tester, () => tugasRepo.perId(id));

      await pumpForm(tester, db, awal: awal);
      expect(find.text('PR lama'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('judul')), 'PR baru');
      await tester.ensureVisible(find.byKey(const Key('simpan')));
      await tester.tap(find.byKey(const Key('simpan')));
      await tester.pump();
      await biarDbSelesai(tester);
      await tester.pumpAndSettle();

      expect(
        (await bacaDb(tester, () => tugasRepo.perId(id)))?.judul,
        'PR baru',
      );
      await tutupDb(tester, db);
    });

    testWidgets('tanggal lewat ditolak saat simpan', (tester) async {
      final db = await bukaDb(tester);
      final matkul = await bacaDb(
        tester,
        () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Kimia')),
      );
      final kini = DateTime.now();
      final lampau = kini.subtract(const Duration(days: 10));
      final id = await bacaDb(
        tester,
        () => TugasRepository(db).tambah(
          Tugas(
            matkulId: matkul,
            judul: 'PR lama',
            deadline: kini.subtract(const Duration(days: 1)),
          ),
          sekarang: lampau,
        ),
      );
      final awal = await bacaDb(tester, () => TugasRepository(db).perId(id));
      await pumpForm(tester, db, awal: awal);

      await tester.ensureVisible(find.byKey(const Key('simpan')));
      await tester.tap(find.byKey(const Key('simpan')));
      await tester.pumpAndSettle();

      expect(find.text('Tanggal lewat ditolak.'), findsOneWidget);
      expect(
        (await bacaDb(tester, () => TugasRepository(db).perId(id)))?.judul,
        'PR lama',
      );
      await tutupDb(tester, db);
    });

    testWidgets('kalender menonaktifkan hari lewat', (tester) async {
      final db = await bukaDb(tester);
      await bacaDb(
        tester,
        () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Fisika')),
      );
      await pumpForm(tester, db);

      await tester.tap(find.text('Hari ini'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('deadline')));
      await tester.pumpAndSettle();

      final hariIni = DateTime.now();
      final kemarin = DateTime(
        hariIni.year,
        hariIni.month,
        hariIni.day,
      ).subtract(const Duration(days: 1));
      final kunci = ValueKey<String>(
        'hari-${kemarin.year}-${kemarin.month}-${kemarin.day}',
      );
      if (find.byKey(kunci).evaluate().isEmpty) {
        await tester.tap(find.byTooltip('Bulan sebelumnya'));
        await tester.pumpAndSettle();
      }
      expect(tester.widget<InkWell>(find.byKey(kunci)).onTap, isNull);

      await tester.tap(find.text('Pilih Tanggal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fisika'));
      await tester.enterText(find.byKey(const Key('judul')), 'PR hari ini');
      await tester.ensureVisible(find.byKey(const Key('simpan')));
      await tester.tap(find.byKey(const Key('simpan')));
      await tester.pump();
      await biarDbSelesai(tester);
      await tester.pumpAndSettle();

      final daftar = await bacaDb(
        tester,
        () => TugasRepository(db).daftar(FilterTugas.semua),
      );
      expect(daftar.single.deadline.day, hariIni.day);
      expect(daftar.single.deadline.isBefore(kemarin), isFalse);
      await tutupDb(tester, db);
    });
  });

  group('Deadline REM-21', () {
    const bulan = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    Finder jalur(String label) {
      return find.ancestor(
        of: find.text(label),
        matching: find.byKey(SegmentedPillTrack.trackKey),
      );
    }

    Text teksAktif(WidgetTester tester, String label) {
      return tester.widget<Text>(
        find.descendant(
          of: find.descendant(
            of: jalur(label),
            matching: find.byKey(SegmentedPillTrack.activeKey),
          ),
          matching: find.byType(Text),
        ),
      );
    }

    Future<Database> bukaDenganMatkul(WidgetTester tester) async {
      final db = await bukaDb(tester);
      await bacaDb(
        tester,
        () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Fisika')),
      );
      await pumpForm(tester, db);
      return db;
    }

    testWidgets('ketuk dan geser pendek memilih Hari ini oranye', (
      tester,
    ) async {
      final db = await bukaDenganMatkul(tester);

      final pusat = tester.getCenter(find.text('Hari ini'));
      final gesture = await tester.startGesture(pusat);
      await gesture.moveBy(const Offset(2, 1));
      await gesture.up();
      await tester.pump();

      expect(teksAktif(tester, 'Hari ini').data, 'Hari ini');
      expect(teksAktif(tester, 'Hari ini').style?.color, AppTokens.onPrimary);

      await tester.tap(find.text('Besok'));
      await tester.pump();
      expect(teksAktif(tester, 'Besok').data, 'Besok');
      expect(teksAktif(tester, 'Besok').style?.color, AppTokens.onPrimary);
      await tutupDb(tester, db);
    });

    testWidgets('tanggal kustom oranye lalu tersimpan', (tester) async {
      final db = await bukaDb(tester);
      await bacaDb(
        tester,
        () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Fisika')),
      );
      await pumpForm(tester, db);

      await tester.tap(find.byKey(const Key('deadline')));
      await tester.pumpAndSettle();
      final target = DateTime.now().add(const Duration(days: 5));
      final kunci = ValueKey<String>(
        'hari-${target.year}-${target.month}-${target.day}',
      );
      if (find.byKey(kunci).evaluate().isEmpty) {
        await tester.tap(find.byTooltip('Bulan berikutnya'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byKey(kunci));
      await tester.pump();
      await tester.tap(find.text('Pilih Tanggal'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: jalur('Hari ini'),
          matching: find.byKey(SegmentedPillTrack.activeKey),
        ),
        findsNothing,
      );
      final label = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('deadline')),
          matching: find.byType(Text),
        ),
      );
      expect(label.data, '${target.day} ${bulan[target.month - 1]}');
      expect(label.style?.color, AppTokens.onPrimary);

      await tester.tap(find.text('Fisika'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('judul')), 'PR kustom');
      await tester.ensureVisible(find.byKey(const Key('simpan')));
      await tester.tap(find.byKey(const Key('simpan')));
      await tester.pump();
      await biarDbSelesai(tester);
      await tester.pumpAndSettle();

      final daftar = await bacaDb(
        tester,
        () => TugasRepository(db).daftar(FilterTugas.semua),
      );
      expect(daftar.single.deadline.day, target.day);
      expect(daftar.single.deadline.month, target.month);
      await tutupDb(tester, db);
    });

    testWidgets('kalender hari ini memilih tab Hari ini', (tester) async {
      final db = await bukaDenganMatkul(tester);
      final hariIni = DateTime.now();
      await tester.tap(find.byKey(const Key('deadline')));
      await tester.pumpAndSettle();
      final kunci = ValueKey<String>(
        'hari-${hariIni.year}-${hariIni.month}-${hariIni.day}',
      );
      await tester.tap(find.byKey(kunci));
      await tester.pump();
      await tester.tap(find.text('Pilih Tanggal'));
      await tester.pumpAndSettle();

      expect(teksAktif(tester, 'Hari ini').data, 'Hari ini');
      expect(teksAktif(tester, 'Hari ini').style?.color, AppTokens.onPrimary);
      await tutupDb(tester, db);
    });

    testWidgets('prioritas tetap pill putih dan bisa diketuk', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db = await bukaDenganMatkul(tester);
      await tester.ensureVisible(find.text('Rendah'));
      await tester.tap(find.text('Rendah'));
      await tester.pump();

      final aktif = teksAktif(tester, 'Sedang');
      expect(aktif.data, 'Rendah');
      expect(aktif.style?.color, AppTokens.lightTextPrimary);
      final pill = tester.widget<DecoratedBox>(
        find.descendant(
          of: jalur('Sedang'),
          matching: find.byKey(SegmentedPillTrack.activeKey),
        ),
      );
      expect(
        (pill.decoration as BoxDecoration).color,
        AppTokens.lightBackground,
      );
      await tutupDb(tester, db);
    });
  });
}
