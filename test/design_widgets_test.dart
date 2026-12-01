import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/theme/app_theme.dart';
import 'package:remindly_app/theme/theme_mode_scope.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/back_btn.dart';
import 'package:remindly_app/widgets/floating_dock.dart';
import 'package:remindly_app/widgets/floating_nav_icons.dart';
import 'package:remindly_app/widgets/header_action_group.dart';
import 'package:remindly_app/widgets/polished_snackbar.dart';
import 'package:remindly_app/widgets/segmented_pill_track.dart';
import 'package:remindly_app/widgets/squircle_fab.dart';
import 'package:remindly_app/widgets/stroke_icon.dart';
import 'package:remindly_app/widgets/theme_toggle.dart';

void main() {
  Future<void> pompa(
    WidgetTester tester,
    Widget child, {
    ThemeMode mode = ThemeMode.light,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        themeAnimationDuration: Duration.zero,
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  testWidgets('nav pill light 244x62 dan tab aktif oranye', (tester) async {
    var index = 0;
    await pompa(
      tester,
      FloatingNavIcons(selectedIndex: index, onSelected: (i) => index = i),
    );

    final shell = tester.widget<DecoratedBox>(
      find.byKey(FloatingNavIcons.shellKey),
    );
    final deco = shell.decoration as BoxDecoration;
    expect(
      tester.getSize(find.byKey(FloatingNavIcons.shellKey)),
      const Size(244, 62),
    );
    expect(deco.color, AppTokens.lightSecondarySurface);
    expect((deco.border! as Border).top.color, AppTokens.lightBorder);
    expect((deco.border! as Border).top.width, 1);
    expect(deco.borderRadius, BorderRadius.circular(AppTokens.radiusPill));

    final active = tester.widget<DecoratedBox>(
      find.byKey(FloatingNavIcons.activeKey),
    );
    final pill = active.decoration as BoxDecoration;
    expect(pill.color, AppTokens.orangeTint);
    expect(
      tester.getSize(find.byKey(FloatingNavIcons.activeKey)),
      const Size(AppTokens.navActiveWidth, AppTokens.navActiveHeight),
    );
    final ikon = tester.widget<StrokeIcon>(
      find.descendant(
        of: find.byKey(FloatingNavIcons.activeKey),
        matching: find.byType(StrokeIcon),
      ),
    );
    expect(ikon.icon, RemindlyGlyph.home);
    expect(ikon.color, AppTokens.primaryOrange);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Beranda'))
          .flagsCollection
          .isSelected,
      ui.Tristate.isTrue,
    );

    await tester.tap(find.bySemanticsLabel('Tugas'));
    expect(index, 1);
  });

  testWidgets(
    'nav mendukung hold dan scrub horizontal lalu commit saat dilepas',
    (tester) async {
      var index = 0;
      await pompa(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return FloatingNavIcons(
              selectedIndex: index,
              onSelected: (value) => setState(() => index = value),
            );
          },
        ),
      );

      final box = tester.getRect(find.byKey(FloatingNavIcons.shellKey));
      final gesture = await tester.startGesture(
        Offset(box.left + 28, box.center.dy),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.moveTo(Offset(box.right - 28, box.center.dy));
      await tester.pump();
      expect(index, 0);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Mata Kuliah'))
            .flagsCollection
            .isSelected,
        ui.Tristate.isTrue,
      );
      await gesture.moveTo(box.center);
      await tester.pump();
      expect(index, 0);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(index, 1);
    },
  );

  testWidgets('segmented pill track mendukung hold dan scrub lalu commit', (
    tester,
  ) async {
    var index = 0;
    await pompa(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          return SegmentedPillTrack(
            labels: const ['Semua', 'Aktif', 'Selesai', 'Terlambat'],
            selectedIndex: index,
            onSelected: (value) => setState(() => index = value),
          );
        },
      ),
    );

    final box = tester.getRect(find.byKey(SegmentedPillTrack.trackKey));
    final gesture = await tester.startGesture(
      Offset(box.left + 20, box.center.dy),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveTo(Offset(box.left + box.width * 0.65, box.center.dy));
    await tester.pump();
    expect(index, 0);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(index, 2);
  });

  testWidgets('nav gelap memakai kartu dan oranye 22 persen', (tester) async {
    await pompa(
      tester,
      FloatingNavIcons(selectedIndex: 1, onSelected: (_) {}),
      mode: ThemeMode.dark,
    );

    final shell = tester.widget<DecoratedBox>(
      find.byKey(FloatingNavIcons.shellKey),
    );
    final deco = shell.decoration as BoxDecoration;
    expect(deco.color, AppTokens.darkCardSurface);
    expect((deco.border! as Border).top.color, AppTokens.darkBorder);

    final active = tester.widget<DecoratedBox>(
      find.byKey(FloatingNavIcons.activeKey),
    );
    final pill = (active.decoration as BoxDecoration).color!;
    expect(pill.a, closeTo(AppTokens.navActiveDarkOpacity, 0.001));
    expect(pill.r, closeTo(AppTokens.primaryOrangeDark.r, 0.001));
    expect(pill.g, closeTo(AppTokens.primaryOrangeDark.g, 0.001));
    expect(pill.b, closeTo(AppTokens.primaryOrangeDark.b, 0.001));
    final ikon = tester.widget<StrokeIcon>(
      find.descendant(
        of: find.byKey(FloatingNavIcons.activeKey),
        matching: find.byType(StrokeIcon),
      ),
    );
    expect(ikon.color, AppTokens.primaryOrangeDark);
    final idle = tester.widget<StrokeIcon>(
      find.descendant(
        of: find.bySemanticsLabel('Beranda'),
        matching: find.byType(StrokeIcon),
      ),
    );
    expect(idle.color, AppTokens.lightTextSecondary);
  });

  testWidgets('fab 56 dan dock rata kanan 20 sejajar nav', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 400,
              child: FloatingDock(
                selectedIndex: 0,
                onSelected: (_) {},
                onAdd: () {},
              ),
            ),
          ),
        ),
      ),
    );

    final material = tester.widget<Material>(find.byKey(SquircleFAB.fabKey));
    expect(material.color, AppTokens.primaryOrange);
    expect(material.borderRadius, BorderRadius.circular(AppTokens.fabRadius));
    expect(
      tester.getSize(find.byKey(SquircleFAB.fabKey)),
      const Size(AppTokens.fabSize, AppTokens.fabSize),
    );
    final plus = tester.widget<Text>(find.text('+'));
    expect(plus.style?.color, AppTokens.onPrimary);
    expect(plus.style?.fontSize, AppTokens.fabIconSize);
    expect(plus.style?.fontWeight, FontWeight.w600);

    final dock = tester.getRect(find.byType(FloatingDock));
    final fab = tester.getRect(find.byKey(SquircleFAB.fabKey));
    final nav = tester.getRect(find.byKey(FloatingNavIcons.shellKey));
    expect(dock.right - fab.right, AppTokens.fabEdge);
    expect(fab.center.dy, nav.center.dy);
  });

  testWidgets('header kaca, jarak 8, dan back 40', (tester) async {
    var opsi = 0;
    var riwayat = 0;
    var kembali = 0;
    await pompa(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BackBtn(onPressed: () => kembali++),
          HeaderTrailing(onOptions: () => opsi++, onHistory: () => riwayat++),
        ],
      ),
    );

    expect(
      tester.getSize(find.byKey(HeaderActionGroup.groupKey)).height,
      AppTokens.headerControlSize,
    );
    expect(
      tester.getSize(find.byKey(ThemeToggle.toggleKey)),
      const Size(AppTokens.headerControlSize, AppTokens.headerControlSize),
    );
    expect(
      tester.getSize(find.byKey(BackBtn.backKey)),
      const Size(AppTokens.headerControlSize, AppTokens.headerControlSize),
    );
    final group = tester.getRect(find.byKey(HeaderActionGroup.groupKey));
    final toggle = tester.getRect(find.byKey(ThemeToggle.toggleKey));
    expect(toggle.left - group.right, AppTokens.headerGap);

    final kaca = tester.widget<Container>(
      find
          .descendant(
            of: find.byKey(ThemeToggle.toggleKey),
            matching: find.byType(Container),
          )
          .first,
    );
    final deco = kaca.decoration! as BoxDecoration;
    expect(deco.color!.a, closeTo(AppTokens.glassFillOpacity, 0.001));
    expect(deco.color!.r, closeTo(AppTokens.glassFill.r, 0.001));
    final tepi = (deco.border! as Border).top;
    expect(tepi.width, AppTokens.glassStrokeWidth);
    expect(tepi.color.a, closeTo(AppTokens.glassStrokeOpacity, 0.001));
    final bayangan = deco.boxShadow!.single;
    expect(bayangan.color, AppTokens.glassDropShadow);
    expect(bayangan.offset, const Offset(0, AppTokens.glassShadowY));
    expect(bayangan.blurRadius, AppTokens.glassShadowBlur);
    expect(deco.borderRadius, BorderRadius.circular(AppTokens.radiusPill));

    final colored = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byKey(const Key('header-divider')),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(colored.color, AppTokens.headerDivider);
    expect(tester.getSize(find.byKey(const Key('header-divider'))).width, 1);

    final glyphs = tester
        .widgetList<StrokeIcon>(find.byType(StrokeIcon))
        .map((icon) => icon.icon)
        .toList();
    expect(glyphs, contains(RemindlyGlyph.sliders));
    expect(glyphs, contains(RemindlyGlyph.history));
    expect(glyphs, contains(RemindlyGlyph.moon));
    expect(glyphs, contains(RemindlyGlyph.chevronLeft));
    expect(
      tester
          .widget<StrokeIcon>(
            find.descendant(
              of: find.byKey(ThemeToggle.toggleKey),
              matching: find.byType(StrokeIcon),
            ),
          )
          .color,
      AppTokens.lightTextPrimary,
    );

    await tester.tap(find.bySemanticsLabel('Opsi'));
    await tester.tap(find.bySemanticsLabel('Riwayat'));
    await tester.tap(find.byType(BackBtn));
    expect(opsi, 1);
    expect(riwayat, 1);
    expect(kembali, 1);
  });

  testWidgets('back gelap memakai ikon terang di kaca gelap oklch', (
    tester,
  ) async {
    await pompa(tester, BackBtn(onPressed: () {}), mode: ThemeMode.dark);
    final ikon = tester.widget<StrokeIcon>(find.byType(StrokeIcon));
    expect(ikon.color, AppTokens.darkTextPrimary);
    final kaca = tester.widget<Container>(
      find
          .descendant(
            of: find.byKey(BackBtn.backKey),
            matching: find.byType(Container),
          )
          .first,
    );
    final fill = (kaca.decoration! as BoxDecoration).color!;
    expect(fill.a, closeTo(AppTokens.glassFillOpacity, 0.001));
    expect(fill.r, closeTo(AppTokens.darkGlassFill.r, 0.001));
  });

  testWidgets('toggle gelap menukar bulan jadi matahari', (tester) async {
    final controller = ThemeModeController();
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return AppThemeScope(
            controller: controller,
            child: MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: controller.mode,
              themeAnimationDuration: Duration.zero,
              home: const Scaffold(body: Center(child: ThemeToggle())),
            ),
          );
        },
      ),
    );

    await tester.tap(find.byType(ThemeToggle));
    await tester.pump();
    expect(controller.mode, ThemeMode.dark);
    final ikon = tester.widget<StrokeIcon>(find.byType(StrokeIcon));
    expect(ikon.icon, RemindlyGlyph.sun);
    expect(ikon.color, AppTokens.primaryOrangeDark);
  });

  testWidgets('segment aktif putih semibold dan shadow', (tester) async {
    var index = 1;
    Future<void> gambar() {
      return pompa(
        tester,
        SizedBox(
          width: 360,
          child: SegmentedPillTrack(
            labels: const ['Semua', 'Aktif', 'Selesai', 'Terlambat'],
            selectedIndex: index,
            onSelected: (i) => index = i,
          ),
        ),
      );
    }

    await gambar();
    expect(
      tester.getSize(find.byKey(SegmentedPillTrack.trackKey)).height,
      AppTokens.segmentHeight,
    );
    final track = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byKey(SegmentedPillTrack.trackKey),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final trackDeco = track.decoration as BoxDecoration;
    expect(trackDeco.color, AppTokens.lightSecondarySurface);
    expect(trackDeco.borderRadius, BorderRadius.circular(AppTokens.radiusPill));

    final active = tester.widget<DecoratedBox>(
      find.byKey(SegmentedPillTrack.activeKey),
    );
    final pill = active.decoration as BoxDecoration;
    expect(pill.color, AppTokens.lightBackground);
    final shadow = pill.boxShadow!.single;
    expect(shadow.offset, const Offset(0, AppTokens.segmentShadowY));
    expect(shadow.blurRadius, AppTokens.segmentShadowBlur);
    expect(shadow.color, AppTokens.segmentShadow);
    final judul = tester.widget<Text>(
      find.descendant(
        of: find.byKey(SegmentedPillTrack.activeKey),
        matching: find.byType(Text),
      ),
    );
    expect(judul.style?.fontSize, AppTokens.segmentFontSize);
    expect(judul.style?.fontWeight, FontWeight.w600);
    expect(judul.style?.color, AppTokens.lightTextPrimary);
    final idle = tester.widget<Text>(find.text('Semua'));
    expect(idle.style?.fontWeight, FontWeight.w500);
    expect(idle.style?.color, AppTokens.lightTextSecondary);
    expect(idle.style?.fontSize, AppTokens.segmentFontSize);

    await tester.tap(find.text('Terlambat'));
    expect(index, 3);
  });

  testWidgets('segment gelap memakai permukaan kartu', (tester) async {
    await pompa(
      tester,
      const SizedBox(
        width: 320,
        child: SegmentedPillTrack(
          labels: ['Arsip', 'Riwayat'],
          selectedIndex: 0,
          onSelected: _abaikan,
        ),
      ),
      mode: ThemeMode.dark,
    );
    final track = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byKey(SegmentedPillTrack.trackKey),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(
      (track.decoration as BoxDecoration).color,
      AppTokens.darkCardSurface,
    );
    final active = tester.widget<DecoratedBox>(
      find.byKey(SegmentedPillTrack.activeKey),
    );
    expect((active.decoration as BoxDecoration).color, AppTokens.darkElevated);
    final judul = tester.widget<Text>(
      find.descendant(
        of: find.byKey(SegmentedPillTrack.activeKey),
        matching: find.byType(Text),
      ),
    );
    expect(judul.style?.color, AppTokens.darkTextPrimary);
  });

  testWidgets('snackbar error radius 20 dan aksi Lihat', (tester) async {
    var lihat = 0;
    await pompa(
      tester,
      PolishedSnackbar(
        title: 'Gagal hapus Matematika',
        message: 'Masih ada 2 tugas aktif',
        actionLabel: 'Lihat',
        error: true,
        onAction: () => lihat++,
      ),
    );

    final bar = tester.widget<DecoratedBox>(
      find.byKey(PolishedSnackbar.barKey),
    );
    final deco = bar.decoration as BoxDecoration;
    expect(deco.color, AppTokens.darkCardSurface);
    expect(deco.borderRadius, BorderRadius.circular(AppTokens.snackbarRadius));
    expect((deco.border! as Border).top.color, AppTokens.snackbarStroke);
    final shadow = deco.boxShadow!.single;
    expect(shadow.offset, const Offset(0, AppTokens.snackbarShadowY));
    expect(shadow.blurRadius, AppTokens.snackbarShadowBlur);
    expect(shadow.color, AppTokens.snackbarShadow);

    expect(
      tester.getSize(find.byKey(PolishedSnackbar.errorKey)),
      const Size(AppTokens.snackbarErrorMark, AppTokens.snackbarErrorMark),
    );
    final mark = tester.widget<DecoratedBox>(
      find.byKey(PolishedSnackbar.errorKey),
    );
    final circle = (mark.decoration as BoxDecoration).color!;
    expect(circle.a, closeTo(AppTokens.snackbarErrorOpacity, 0.001));
    expect(circle.r, closeTo(AppTokens.snackbarError.r, 0.001));
    expect(find.text('!'), findsOneWidget);

    final judul = tester.widget<Text>(find.text('Gagal hapus Matematika'));
    expect(judul.style?.fontSize, AppTokens.snackbarTitleSize);
    expect(judul.style?.fontWeight, FontWeight.w600);
    expect(judul.style?.color, AppTokens.darkTextPrimary);
    final detail = tester.widget<Text>(find.text('Masih ada 2 tugas aktif'));
    expect(detail.style?.fontSize, AppTokens.snackbarDetailSize);
    expect(detail.style?.fontWeight, FontWeight.w400);
    expect(detail.style?.color, AppTokens.darkTextSecondary);
    final aksi = tester.widget<Text>(find.text('Lihat'));
    expect(aksi.style?.fontSize, AppTokens.snackbarActionSize);
    expect(aksi.style?.fontWeight, FontWeight.w600);
    expect(aksi.style?.color, AppTokens.primaryOrangeDark);

    await tester.tap(find.text('Lihat'));
    expect(lihat, 1);
  });

  testWidgets('snackbar show lewat messenger', (tester) async {
    var urung = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () {
                  PolishedSnackbar.show(
                    context,
                    title: 'Tugas ditandai selesai',
                    actionLabel: 'Urungkan',
                    onAction: () => urung++,
                  );
                },
                child: const Text('muncul'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('muncul'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Tugas ditandai selesai'), findsOneWidget);
    expect(find.byKey(PolishedSnackbar.errorKey), findsNothing);
    await tester.tap(find.text('Urungkan'));
    await tester.pump();
    expect(urung, 1);
  });

  testWidgets('galeri light dan dark bisa digambar', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    if (Platform.environment['DESIGN_GALLERY_DIR'] != null) {
      await _muatRoboto();
    }

    Future<void> gambar(ThemeMode mode) {
      return tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: mode,
          themeAnimationDuration: Duration.zero,
          home: const Scaffold(body: _Galeri()),
        ),
      );
    }

    final only = Platform.environment['DESIGN_GALLERY_ONLY'];
    if (only == null || only == 'light') {
      await gambar(ThemeMode.light);
      await _simpan(tester, 'design-system-light.png');
      expect(find.text('Liquid glass'), findsOneWidget);
      expect(find.byType(FloatingDock), findsOneWidget);
    }
    if (only == null || only == 'dark') {
      await gambar(ThemeMode.dark);
      await _simpan(tester, 'design-system-dark.png');
      expect(find.byType(ThemeToggle), findsOneWidget);
      expect(find.text('Pastel'), findsNothing);
      expect(find.text('Tint gelap'), findsOneWidget);
    }
  });
}

void _abaikan(int index) {}

class _Galeri extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final swatches = dark
        ? const <(String, Color)>[
            ('Hangat', AppTokens.courseWarmDark),
            ('Dingin', AppTokens.courseCoolDark),
            ('Kartu', AppTokens.darkCardSurface),
            ('Naik', AppTokens.darkElevated),
          ]
        : const <(String, Color)>[
            ('Oranye', AppTokens.pastelOrange),
            ('Biru', AppTokens.pastelBlue),
            ('Hijau', AppTokens.pastelGreen),
            ('Indigo', AppTokens.pastelIndigo),
          ];
    return RepaintBoundary(
      key: const Key('design-gallery'),
      child: ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          children: [
            Text(
              dark ? 'Gelap' : 'Terang',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppTokens.textPrimary(brightness),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                BackBtn(onPressed: () {}),
                const Spacer(),
                HeaderTrailing(onOptions: () {}, onHistory: () {}),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Liquid glass'),
            const SizedBox(height: 12),
            const SegmentedPillTrack(
              labels: ['Semua', 'Aktif', 'Selesai', 'Terlambat'],
              selectedIndex: 1,
              onSelected: _abaikan,
            ),
            const SizedBox(height: 16),
            Text(dark ? 'Tint gelap' : 'Pastel'),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < swatches.length; i++) ...[
                  Expanded(
                    child: _Swatch(
                      label: swatches[i].$1,
                      color: swatches[i].$2,
                    ),
                  ),
                  if (i < swatches.length - 1) const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 16),
            const PolishedSnackbar(
              title: 'Gagal hapus Matematika',
              message: 'Masih ada 2 tugas aktif',
              actionLabel: 'Lihat',
              error: true,
            ),
            const SizedBox(height: 80),
            FloatingDock(selectedIndex: 0, onSelected: _abaikan, onAdd: () {}),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const new({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).brightness == Brightness.dark
        ? AppTokens.darkTextPrimary
        : AppTokens.lightTextPrimary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppTokens.radiusM),
      ),
      child: SizedBox(
        height: 64,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: ink,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _muatRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null || root.isEmpty) {
    return;
  }
  final dir = Directory('$root/bin/cache/artifacts/material_fonts');
  final loader = FontLoader('Roboto');
  for (final name in const [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ]) {
    final bytes = File('${dir.path}/$name').readAsBytesSync();
    loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

Future<void> _simpan(WidgetTester tester, String name) async {
  final dir = Platform.environment['DESIGN_GALLERY_DIR'];
  if (dir == null || dir.isEmpty) {
    return;
  }
  await tester.pump();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('design-gallery')),
  );
  final image = await boundary.toImage();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  final file = File('$dir/$name');
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(
    bytes!.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
  );
}
