import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/pages/task_list_page.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/segmented_pill_track.dart';
import 'package:remindly_app/widgets/status_badge.dart';
import 'package:remindly_app/widgets/task_check.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_helpers.dart';

Future<void> pumpDaftar(WidgetTester tester, Database db) async {
  await tester.pumpWidget(MaterialApp(home: TaskListPage(db: db)));
  await tester.pump();
  await biarDbSelesai(tester);
  await tester.pumpAndSettle();
}

List<String> judulTerlihat(WidgetTester tester) {
  final teks = tester.widgetList<Text>(find.byType(Text)).where((t) {
    final key = t.key;
    return key is ValueKey<String> && key.value.startsWith('judul-');
  });
  return teks.map((t) => t.data!).toList();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Daftar tugas REM-05b', () {
    testWidgets('urut deadline menaik', (tester) async {
      final db = await bukaDb(tester);
      final matkul = await bacaDb(
        tester,
        () =>
            MataKuliahRepository(db)
                .tambah(const MataKuliah(nama: 'Matematika')),
      );
      final repo = TugasRepository(db);
      final besok = DateTime.now().add(const Duration(days: 1));
      final lusa = DateTime.now().add(const Duration(days: 20));
      await bacaDb(
        tester,
        () => repo.tambah(
          Tugas(matkulId: matkul, judul: 'Belakang', deadline: lusa),
        ),
      );
      await bacaDb(
        tester,
        () => repo.tambah(
          Tugas(matkulId: matkul, judul: 'Depan', deadline: besok),
        ),
      );
      await pumpDaftar(tester, db);

      expect(judulTerlihat(tester), <String>['Depan', 'Belakang']);
      await tutupDb(tester, db);
    });

    testWidgets('checkbox toggle selesai', (tester) async {
      final db = await bukaDb(tester);
      final matkul = await bacaDb(
        tester,
        () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Fisika')),
      );
      final repo = TugasRepository(db);
      final id = await bacaDb(
        tester,
        () => repo.tambah(
          Tugas(
            matkulId: matkul,
            judul: 'PR 1',
            deadline: DateTime.now().add(const Duration(days: 1)),
          ),
        ),
      );
      await pumpDaftar(tester, db);
      await tester.tap(
        find.descendant(
          of: find.byKey(SegmentedPillTrack.trackKey),
          matching: find.text('Semua'),
        ),
      );
      await tester.pump();
      await biarDbSelesai(tester);
      await tester.pump();

      final kotak = find.byType(TaskCheck).first;
      expect(tester.widget<TaskCheck>(kotak).selesai, isFalse);
      await tester.tap(kotak);
      var centang = false;
      for (var i = 0; i < 20 && !centang; i++) {
        await tester.pump();
        await biarDbSelesai(tester);
        final w = find.byType(TaskCheck);
        if (w.evaluate().isNotEmpty) {
          centang = tester.widget<TaskCheck>(w.first).selesai;
        }
      }
      expect(centang, isTrue);
      expect((await bacaDb(tester, () => repo.perId(id)))?.selesai, isTrue);
      await tutupDb(tester, db);
    });

    testWidgets('kosong tampil pesan', (tester) async {
      final db = await bukaDb(tester);
      await pumpDaftar(tester, db);

      expect(find.textContaining('Belum ada tugas'), findsOneWidget);
      expect(find.text('0 tugas aktif'), findsOneWidget);
      expect(find.byType(TaskCheck), findsNothing);
      await tutupDb(tester, db);
    });
  });

  group('Filter tugas REM-05c', () {
    Future<void> tanamCampuran(WidgetTester tester, Database db) async {
      final matkul = await bacaDb(
        tester,
        () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Kimia')),
      );
      final repo = TugasRepository(db);
      final kini = DateTime.now();
      final lampau = kini.subtract(const Duration(days: 10));
      await bacaDb(
        tester,
        () => repo.tambah(
          Tugas(
            matkulId: matkul,
            judul: 'Lewat',
            deadline: kini.subtract(const Duration(days: 3)),
          ),
          sekarang: lampau,
        ),
      );
      await bacaDb(
        tester,
        () => repo.tambah(
          Tugas(
            matkulId: matkul,
            judul: 'Lewat selesai',
            deadline: kini.subtract(const Duration(days: 2)),
            selesai: true,
          ),
          sekarang: lampau,
        ),
      );
      await bacaDb(
        tester,
        () => repo.tambah(
          Tugas(
            matkulId: matkul,
            judul: 'Aktif',
            deadline: kini.add(const Duration(days: 5)),
          ),
        ),
      );
      await bacaDb(
        tester,
        () => repo.tambah(
          Tugas(
            matkulId: matkul,
            judul: 'Beres',
            deadline: kini.add(const Duration(days: 6)),
            selesai: true,
          ),
        ),
      );
    }

    Future<void> pilih(WidgetTester tester, FilterTugas filter) async {
      const label = <FilterTugas, String>{
        FilterTugas.semua: 'Semua',
        FilterTugas.belumSelesai: 'Aktif',
        FilterTugas.selesai: 'Selesai',
        FilterTugas.terlambat: 'Terlambat',
      };
      await tester.tap(
        find.descendant(
          of: find.byKey(SegmentedPillTrack.trackKey),
          matching: find.text(label[filter]!),
        ),
      );
      await tester.pump();
      await biarDbSelesai(tester);
      await tester.pumpAndSettle();
    }

    testWidgets('tiap filter tampilkan himpunan benar', (tester) async {
      final db = await bukaDb(tester);
      await tanamCampuran(tester, db);
      await pumpDaftar(tester, db);

      expect(find.byKey(SegmentedPillTrack.trackKey), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(SegmentedPillTrack.trackKey),
          matching: find.text('Aktif'),
        ),
        findsOneWidget,
      );
      expect(find.text('Aktif'), findsWidgets);
      expect(judulTerlihat(tester), <String>['Lewat', 'Aktif']);

      await pilih(tester, FilterTugas.semua);
      expect(judulTerlihat(tester), <String>[
        'Lewat',
        'Lewat selesai',
        'Aktif',
        'Beres',
      ]);

      await pilih(tester, FilterTugas.belumSelesai);
      expect(judulTerlihat(tester), <String>['Lewat', 'Aktif']);

      await pilih(tester, FilterTugas.selesai);
      expect(judulTerlihat(tester), <String>['Lewat selesai', 'Beres']);

      await pilih(tester, FilterTugas.terlambat);
      expect(judulTerlihat(tester), <String>['Lewat']);

      await pilih(tester, FilterTugas.semua);
      expect(judulTerlihat(tester), hasLength(4));
      await tutupDb(tester, db);
    });

    testWidgets('filter kosong tampil pesan filter', (tester) async {
      final db = await bukaDb(tester);
      final matkul = await bacaDb(
        tester,
        () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Sains')),
      );
      await bacaDb(
        tester,
        () => TugasRepository(db).tambah(
          Tugas(
            matkulId: matkul,
            judul: 'Aktif',
            deadline: DateTime.now().add(const Duration(days: 2)),
          ),
        ),
      );
      await pumpDaftar(tester, db);

      await pilih(tester, FilterTugas.terlambat);
      expect(find.text('Tidak ada tugas terlambat'), findsOneWidget);
      expect(
        find.text('Semua tugasmu masih aman tepat waktu.'),
        findsOneWidget,
      );
      expect(find.byType(TaskCheck), findsNothing);
      expect(find.text('1 tugas aktif'), findsNothing);

      await pilih(tester, FilterTugas.selesai);
      expect(find.text('Belum ada tugas selesai'), findsOneWidget);
      expect(find.text('1 tugas aktif'), findsNothing);
      await tutupDb(tester, db);
    });
  });

  group('Badge tugas REM-05d', () {
    testWidgets('H-1 oranye, lewat merah, selesai tanpa badge', (tester) async {
      final db = await bukaDb(tester);
      final matkul = await bacaDb(
        tester,
        () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Kimia')),
      );
      final repo = TugasRepository(db);
      final kini = DateTime.now();
      final lampau = kini.subtract(const Duration(days: 10));
      Future<int> tanam(
        String judul,
        DateTime deadline, {
        bool selesai = false,
      }) {
        return bacaDb(
          tester,
          () => repo.tambah(
            Tugas(
              matkulId: matkul,
              judul: judul,
              deadline: deadline,
              selesai: selesai,
            ),
            sekarang: lampau,
          ),
        );
      }

      final lewat = await tanam(
        'Lewat',
        kini.subtract(const Duration(days: 3)),
      );
      final lewatSelesai = await tanam(
        'Lewat selesai',
        kini.subtract(const Duration(days: 2)),
        selesai: true,
      );
      final besok = await tanam('Besok', kini.add(const Duration(days: 1)));
      final besokSelesai = await tanam(
        'Besok selesai',
        kini.add(const Duration(days: 1)),
        selesai: true,
      );
      final jauh = await tanam('Jauh', kini.add(const Duration(days: 7)));
      await pumpDaftar(tester, db);

      Finder badgeDi(int id) => find.descendant(
        of: find.byKey(Key('tugas-$id')),
        matching: find.byType(StatusBadge),
      );

      expect(
        find.descendant(of: badgeDi(lewat), matching: find.text('Terlambat')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: badgeDi(besok), matching: find.text('Besok')),
        findsOneWidget,
      );
      Color? warna(int id) {
        final kotak = tester.widget<Container>(
          find.descendant(of: badgeDi(id), matching: find.byType(Container)),
        );
        return (kotak.decoration! as BoxDecoration).color;
      }

      expect(warna(lewat), AppTokens.dangerRed);
      expect(warna(besok), AppTokens.primaryOrange);
      expect(badgeDi(lewatSelesai), findsNothing);
      expect(badgeDi(besokSelesai), findsNothing);
      expect(badgeDi(jauh), findsNothing);
      await tutupDb(tester, db);
    });
  });

  group('Pencarian tugas', () {
    Future<void> tanamDua(WidgetTester tester, Database db) async {
      final matkul = await bacaDb(
        tester,
        () =>
            MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Kalkulus')),
      );
      final repo = TugasRepository(db);
      await bacaDb(
        tester,
        () => repo.tambah(
          Tugas(
            matkulId: matkul,
            judul: 'Laporan Kalkulus',
            deadline: DateTime.now().add(const Duration(days: 2)),
          ),
        ),
      );
      await bacaDb(
        tester,
        () => repo.tambah(
          Tugas(
            matkulId: matkul,
            judul: 'PR Fisika',
            deadline: DateTime.now().add(const Duration(days: 3)),
          ),
        ),
      );
    }

    testWidgets('kata kunci huruf kecil temukan judul dan hapus pulihkan', (
      tester,
    ) async {
      final db = await bukaDb(tester);
      await tanamDua(tester, db);
      await pumpDaftar(tester, db);
      expect(judulTerlihat(tester), <String>['Laporan Kalkulus', 'PR Fisika']);

      await tester.enterText(find.byKey(const Key('cari-tugas')), 'kalkulus');
      await tester.pump();
      await biarDbSelesai(tester);
      expect(judulTerlihat(tester), <String>['Laporan Kalkulus']);
      final bar = tester.widget<M3ESearchBar>(find.byType(M3ESearchBar));
      final skema = Theme.of(tester.element(find.byType(M3ESearchBar)))
          .colorScheme;
      expect(
        bar.backgroundColor?.resolve(<WidgetState>{}),
        skema.surfaceContainerHigh,
      );
      expect(bar.focusIndicatorColor, skema.primary);

      await tester.tap(find.byKey(const Key('hapus-pencarian')));
      await tester.pump();
      await biarDbSelesai(tester);
      expect(judulTerlihat(tester), <String>['Laporan Kalkulus', 'PR Fisika']);
      await tutupDb(tester, db);
    });

    testWidgets('kata kunci tanpa hasil tampil pesan pencarian kosong', (
      tester,
    ) async {
      final db = await bukaDb(tester);
      await tanamDua(tester, db);
      await pumpDaftar(tester, db);

      await tester.enterText(find.byKey(const Key('cari-tugas')), 'tidakada');
      await tester.pump();
      await biarDbSelesai(tester);
      expect(find.text('Tidak ada tugas ditemukan'), findsOneWidget);
      expect(
        find.textContaining('Tidak ada tugas dengan judul "tidakada"'),
        findsOneWidget,
      );
      expect(find.textContaining('di filter Aktif'), findsOneWidget);
      expect(find.textContaining('Belum ada tugas'), findsNothing);
      expect(judulTerlihat(tester), isEmpty);
      await tutupDb(tester, db);
    });

    testWidgets('kata hanya spasi tidak menampilkan tombol hapus', (
      tester,
    ) async {
      final db = await bukaDb(tester);
      await tanamDua(tester, db);
      await pumpDaftar(tester, db);

      await tester.enterText(find.byKey(const Key('cari-tugas')), '   ');
      await tester.pump();
      await biarDbSelesai(tester);
      expect(find.byKey(const Key('hapus-pencarian')), findsNothing);
      expect(judulTerlihat(tester), <String>['Laporan Kalkulus', 'PR Fisika']);
      await tutupDb(tester, db);
    });

    testWidgets('masuk mode pilih membersihkan kata kunci', (tester) async {
      final db = await bukaDb(tester);
      await tanamDua(tester, db);
      await pumpDaftar(tester, db);

      await tester.enterText(find.byKey(const Key('cari-tugas')), 'kalkulus');
      await tester.pump();
      await biarDbSelesai(tester);
      expect(judulTerlihat(tester), <String>['Laporan Kalkulus']);

      await tester.longPress(find.text('Laporan Kalkulus'));
      await tester.pump();
      await biarDbSelesai(tester);
      expect(judulTerlihat(tester), <String>['Laporan Kalkulus', 'PR Fisika']);
      await tutupDb(tester, db);
    });
  });

  group('Hapus tugas #65', () {
    Future<Database> tanamSatu(WidgetTester tester) async {
      final db = await bukaDb(tester);
      final matkul = await bacaDb(
        tester,
        () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Mat')),
      );
      await bacaDb(
        tester,
        () => TugasRepository(db).tambah(
          Tugas(
            matkulId: matkul,
            judul: 'PR 1',
            deadline: DateTime.now().add(const Duration(days: 1)),
          ),
        ),
      );
      return db;
    }

    Future<void> geser(WidgetTester tester, Offset jarak) async {
      await tester.drag(find.text('PR 1'), jarak);
      await tester.pump();
      await biarDbSelesai(tester);
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('geser kanan selesai lalu urungkan', (tester) async {
      final db = await tanamSatu(tester);
      await pumpDaftar(tester, db);

      await geser(tester, const Offset(600, 0));
      await tester.pump(AppTokens.motionMedium);
      await biarDbSelesai(tester);
      await tester.pump();

      expect(find.text('Tugas ditandai selesai'), findsOneWidget);
      expect(find.text('Urungkan'), findsOneWidget);
      final sesudah = await bacaDb(
        tester,
        () => TugasRepository(db).daftar(FilterTugas.semua),
      );
      expect(sesudah.single.selesai, isTrue);

      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Urungkan'));
      await tester.pump();
      await biarDbSelesai(tester);
      await tester.pump();
      final balik = await bacaDb(
        tester,
        () => TugasRepository(db).daftar(FilterTugas.semua),
      );
      expect(balik.single.selesai, isFalse);
      await tutupDb(tester, db);
    });

    testWidgets('geser kiri batal pertahankan baris', (tester) async {
      final db = await tanamSatu(tester);
      await pumpDaftar(tester, db);

      await geser(tester, const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(find.text('Hapus PR 1?'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(judulTerlihat(tester), <String>['PR 1']);
      await tutupDb(tester, db);
    });

    testWidgets('geser kiri hapus terkonfirmasi hilangkan baris', (
      tester,
    ) async {
      final db = await tanamSatu(tester);
      await pumpDaftar(tester, db);

      await geser(tester, const Offset(-600, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('konfirmasi-hapus')));
      var hilang = false;
      for (var i = 0; i < 25 && !hilang; i++) {
        await tester.pump();
        await biarDbSelesai(tester);
        await tester.pump(AppTokens.motionMedium);
        hilang = find.text('PR 1').evaluate().isEmpty;
      }
      expect(hilang, isTrue);
      expect(find.textContaining('Belum ada tugas'), findsOneWidget);
      await tutupDb(tester, db);
    });

    testWidgets('tab selesai geser kanan kembalikan tugas ke aktif', (
      tester,
    ) async {
      final db = await bukaDb(tester);
      final matkul = await bacaDb(
        tester,
        () => MataKuliahRepository(db).tambah(const MataKuliah(nama: 'Kimia')),
      );
      await bacaDb(
        tester,
        () => TugasRepository(db).tambah(
          Tugas(
            matkulId: matkul,
            judul: 'PR 1',
            deadline: DateTime.now().add(const Duration(days: 1)),
            selesai: true,
          ),
        ),
      );
      await pumpDaftar(tester, db);

      await tester.tap(find.text('Selesai'));
      await tester.pump();
      await biarDbSelesai(tester);
      await tester.pump();
      expect(find.text('PR 1'), findsOneWidget);

      await geser(tester, const Offset(600, 0));
      await tester.pump(AppTokens.motionMedium);
      await biarDbSelesai(tester);
      await tester.pump();
      expect(find.text('Tugas dikembalikan ke aktif'), findsOneWidget);

      final hasil = await bacaDb(
        tester,
        () => TugasRepository(db).daftar(FilterTugas.semua),
      );
      expect(hasil.single.selesai, isFalse);
      await tester.pump(AppTokens.motionMedium);
      await biarDbSelesai(tester);
      await tutupDb(tester, db);
    });

    testWidgets('tekan lama kartu tugas masuk multi-select dan pilih baris', (
      tester,
    ) async {
      final db = await tanamSatu(tester);
      await pumpDaftar(tester, db);

      await tester.longPress(find.text('PR 1'));
      await tester.pump();
      expect(find.text('1 Dipilih'), findsOneWidget);
      await tutupDb(tester, db);
    });
  });
}
