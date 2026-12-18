import 'dart:async';

import 'package:flutter/material.dart';

import 'package:remindly_app/notifications/notifikasi_service.dart';
import 'package:remindly_app/onboarding/onboarding_store.dart';
import 'package:remindly_app/onboarding/tour_keys.dart';
import 'package:remindly_app/onboarding/tour_overlay.dart';
import 'package:remindly_app/pages/courses_page.dart';
import 'package:remindly_app/pages/home_page.dart';
import 'package:remindly_app/pages/task_list_page.dart';
import 'package:remindly_app/theme/app_theme.dart';
import 'package:remindly_app/theme/theme_mode_scope.dart';

class RemindlyApp extends StatefulWidget {
  const new({
    this.initialThemeMode = ThemeMode.system,
    this.initialOnboardingDone = true,
    super.key,
  });

  final ThemeMode initialThemeMode;
  final bool initialOnboardingDone;

  @override
  State<RemindlyApp> createState() => _RemindlyAppState();
}

class _RemindlyAppState extends State<RemindlyApp> {
  late final _tema = ThemeModeController(initialMode: widget.initialThemeMode);
  final _navKey = GlobalKey<NavigatorState>();
  final _kunciMatkul = GlobalKey<CoursesPageState>();
  final _kunciTugas = GlobalKey<TaskListPageState>();
  bool _turMatkulDibuat = false;
  int _index = 0;
  int _turLangkah = 0;
  int _turToken = 0;
  bool _turAktif = false;
  OverlayEntry? _turEntry;

  static const _pageIds = <String>[
    'halaman-beranda',
    'halaman-tugas',
    'halaman-matkul',
  ];

  List<TourStep> get _langkahTur => [
    TourStep(
      targetKey: TourKeys.heroCard,
      judul: 'Progres tugasmu di sini',
      isi:
          'Kartu ini merangkum tugas aktif, yang selesai, dan yang '
          'terlambat. Tugas yang paling dekat deadline selalu muncul '
          'di bawahnya.',
    ),
    TourStep(
      targetKey: TourKeys.dockTugas,
      judul: 'Tab Tugas',
      isi:
          'Semua tugasmu tinggal di sini, lengkap dengan pencarian judul '
          'dan filter Semua, Aktif, Selesai, Terlambat.',
      labelAksi: 'Ke tab Tugas',
      onAksi: () => _pindahTabTur(1),
    ),
    TourStep(
      targetKey: TourKeys.searchBar,
      judul: 'Cari berdasarkan judul',
      isi:
          'Ketik kata kunci untuk langsung menyaring daftar tugas '
          'tanpa menggulir panjang.',
    ),
    TourStep(
      targetKey: TourKeys.filterBar,
      judul: 'Saring sesuai status',
      isi: 'Pisahkan tugas Aktif, Selesai, dan Terlambat dalam sekali ketuk.',
    ),
    TourStep(
      targetKey: TourKeys.riwayatButton,
      judul: 'Riwayat dan arsip di sini',
      isi:
          'Tombol jam ini membuka halaman Riwayat dan Arsip. '
          'Semua aktivitas tugas tercatat di sana.',
      labelAksi: 'Buka Riwayat',
      onAksi: _bukaArsipDariTur,
    ),
    TourStep(
      targetKey: TourKeys.archiveSegment,
      judul: 'Riwayat aktivitas dan arsip',
      isi:
          'Tab Riwayat mencatat tugas yang selesai, dihapus, diarsipkan, '
          'dan dipulihkan. Tab Arsip menampung item yang disembunyikan '
          'sementara dari daftar utama.',
    ),
    TourStep(
      targetKey: TourKeys.archiveSegment,
      judul: 'Pulihkan dari arsip',
      isi:
          'Item di tab Arsip bisa dikembalikan kapan saja lewat tombol '
          'Pulihkan. Tampilannya sama seperti daftar tugas biasa.',
      labelAksi: 'Kembali ke Tugas',
      onAksi: _popDariTur,
    ),
    TourStep(
      targetKey: TourKeys.dockMatkul,
      judul: 'Tab Mata Kuliah',
      isi: 'Mata kuliah dan tugasnya diatur dari sini.',
      labelAksi: 'Ke tab Mata Kuliah',
      onAksi: () => _pindahTabTur(2),
    ),
    TourStep(
      targetKey: TourKeys.dockTambah,
      judul: 'Buat mata kuliah pertamamu',
      isi:
          'Ketuk tombol tambah untuk membuat mata kuliah pertama. '
          'Langkah ini boleh dilewati dan dibuat nanti dari sini juga.',
      labelAksi: 'Buat sekarang',
      bisaLewatiLangkah: true,
      onAksi: _buatMatkulDariTur,
    ),
    TourStep(
      targetKey: TourKeys.courseCardFirst,
      judul: 'Tugas tinggal di dalam mata kuliah',
      isi:
          'Kartu ini adalah rumah untuk semua tugas mata kuliahnya. '
          'Ketuk untuk melihat daftar tugasnya.',
      labelAksi: 'Buka mata kuliah',
      onAksi: _bukaDetailDariTur,
    ),
    TourStep(
      targetKey: TourKeys.courseDetailTasks,
      judul: 'Hubungan mata kuliah dan tugas',
      isi:
          'Setiap tugas tinggal di dalam mata kuliahnya. Selesaikan atau '
          'ubah tugas langsung dari daftar ini, dan perubahannya '
          'langsung terlihat di Beranda.',
      labelAksi: 'Kembali',
      onAksi: _popDariTur,
    ),
    TourStep(
      targetKey: TourKeys.dockTambah,
      judul: 'Satu tombol tambah, dua kegunaan',
      isi:
          'Tombol tambah di tab Mata Kuliah membuat mata kuliah. '
          'Di tab Tugas dan Beranda tombol yang sama membuat tugas '
          'untuk mata kuliah terpilih.',
    ),
    const TourStep(
      judul: 'Ingatkan sebelum deadline',
      isi:
          'Remindly memberi tahu satu hari sebelumnya, '
          'jadi tidak ada tugas yang terlewat diam-diam.',
      isIzin: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (!widget.initialOnboardingDone) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _mulaiTur();
      });
    }
  }

  @override
  void dispose() {
    _turToken++;
    _turEntry?.remove();
    _tema.dispose();
    super.dispose();
  }

  void _pindahTab(int i) => setState(() => _index = i);

  Future<void> _pindahTabTur(int i) async {
    _pindahTab(i);
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> _buatMatkulDariTur() async {
    _sembunyikanEntry();
    _turMatkulDibuat =
        await _kunciMatkul.currentState?.buatBaruDariTur() ?? false;
  }

  Future<void> _bukaArsipDariTur() async {
    final state = _kunciTugas.currentState;
    if (state == null) return;
    unawaited(state.bukaArsipDariTur());
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> _bukaDetailDariTur() async {
    final state = _kunciMatkul.currentState;
    if (state == null) return;
    unawaited(state.bukaDetailPertamaDariTur());
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> _popDariTur() async {
    _navKey.currentState?.pop();
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
  }

  void _mulaiTur() {
    setState(() {
      _turAktif = true;
      _turLangkah = 0;
    });
    unawaited(_tampilkanLangkah());
  }

  void _sembunyikanEntry() {
    _turToken++;
    _turEntry?.remove();
    _turEntry = null;
  }

  RRect? _ukur(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final asal = box.localToGlobal(Offset.zero);
    return RRect.fromRectAndRadius(
      (asal & box.size).inflate(8),
      const Radius.circular(16),
    );
  }

  Future<void> _tampilkanLangkah() async {
    final token = ++_turToken;
    _turEntry?.remove();
    _turEntry = null;
    if (!_turMatkulDibuat && (_turLangkah == 9 || _turLangkah == 10)) {
      _turLangkah = 11;
    }
    final langkah = _langkahTur;
    if (_turLangkah >= langkah.length) return;
    final step = langkah[_turLangkah];
    RRect? rect;
    if (step.targetKey != null) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      RRect? sebelumnya;
      for (var i = 0; i < 50; i++) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || token != _turToken) return;
        rect = _ukur(step.targetKey!);
        if (rect != null && rect == sebelumnya) break;
        sebelumnya = rect;
      }
    }
    if (!mounted || token != _turToken) return;
    _turEntry = OverlayEntry(
      builder: (_) => TourOverlay(
        step: step,
        rect: rect,
        index: _turLangkah,
        total: langkah.length,
        onLanjut: () => unawaited(_aksiLangkah()),
        onLewatiLangkah: step.bisaLewatiLangkah ? _lewatiLangkahTur : null,
        onLewatiTur: _akhiriTur,
        onIzinkan: _izinkanDanAkhiri,
      ),
    );
    _navKey.currentState?.overlay?.insert(_turEntry!);
  }

  Future<void> _aksiLangkah() async {
    final step = _langkahTur[_turLangkah];
    _sembunyikanEntry();
    await step.onAksi?.call();
    if (!mounted) return;
    final berikut = _turLangkah + 1;
    if (berikut >= _langkahTur.length) {
      _akhiriTur();
      return;
    }
    setState(() => _turLangkah = berikut);
    unawaited(_tampilkanLangkah());
  }

  void _lewatiLangkahTur() {
    _sembunyikanEntry();
    setState(() => _turLangkah++);
    unawaited(_tampilkanLangkah());
  }

  void _izinkanDanAkhiri() {
    unawaited(NotifikasiService.mintaIzinNotifikasi());
    _akhiriTur();
  }

  void _akhiriTur() {
    _sembunyikanEntry();
    unawaited(OnboardingStore.saveSelesai());
    if (!mounted) return;
    setState(() => _turAktif = false);
  }

  Widget _halaman() {
    switch (_index) {
      case 1:
        return TaskListPage(key: _kunciTugas, onPindahTab: _pindahTab);
      case 2:
        return CoursesPage(key: _kunciMatkul, onPindahTab: _pindahTab);
      default:
        return HomePage(onPindahTab: _pindahTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _tema,
      builder: (context, _) {
        return AppThemeScope(
          controller: _tema,
          child: MaterialApp(
            title: 'Remindly',
            navigatorKey: _navKey,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _tema.mode,
            home: PopScope(
              canPop: !_turAktif,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop && _turAktif && _turLangkah > 0) {
                  _sembunyikanEntry();
                  setState(() => _turLangkah--);
                  unawaited(_tampilkanLangkah());
                }
              },
              child: Scaffold(
                extendBody: true,
                body: Semantics(
                  identifier: _pageIds[_index],
                  container: true,
                  explicitChildNodes: true,
                  child: _halaman(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
