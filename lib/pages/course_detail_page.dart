import 'dart:async';

import 'package:flutter/material.dart';
import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/pages/archive_history_page.dart';
import 'package:remindly_app/pages/task_form_page.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/back_btn.dart';
import 'package:remindly_app/widgets/course_summary_card.dart';
import 'package:remindly_app/widgets/delete_confirm_dialog.dart';
import 'package:remindly_app/widgets/empty_state.dart';
import 'package:remindly_app/widgets/liquid_glass.dart';
import 'package:remindly_app/widgets/multi_select_action_bar.dart';
import 'package:remindly_app/widgets/multi_select_header.dart';
import 'package:remindly_app/widgets/polished_snackbar.dart';
import 'package:remindly_app/widgets/segmented_pill_track.dart';
import 'package:remindly_app/widgets/squircle_fab.dart';
import 'package:remindly_app/widgets/stroke_icon.dart';
import 'package:remindly_app/widgets/task_card.dart';
import 'package:sqflite/sqflite.dart';

class _Detail {
  const new({required this.matkul, required this.tugas});

  final MataKuliah matkul;
  final List<Tugas> tugas;
}

class CourseDetailPage extends StatefulWidget {
  const new({required this.courseId, super.key, this.db});

  final int courseId;
  final Database? db;

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  static const _kosong = '0 dari 0 tugas selesai. Tambah tugas pertama.';

  static void _tidakAda() {}

  late Future<Database> _db;
  _Detail? _detail;
  int _tab = 0;
  bool _memilih = false;
  final Set<int> _terpilih = <int>{};

  @override
  void initState() {
    super.initState();
    _db = widget.db != null ? Future.value(widget.db) : AppDatabase.open();
    unawaited(_muat());
  }

  Future<void> _muat() async {
    final db = await _db;
    final matkul = await MataKuliahRepository(db).perId(widget.courseId);
    final tugas = await TugasRepository(db).daftarPerMatkul(widget.courseId);
    if (!mounted) return;
    setState(() {
      _detail = _Detail(
        matkul: matkul ?? const MataKuliah(nama: 'Mata kuliah'),
        tugas: tugas,
      );
      final ids = tugas.map((t) => t.id).whereType<int>().toSet();
      _terpilih.removeWhere((id) => !ids.contains(id));
    });
  }

  Future<void> _toggle(Tugas tugas) async {
    final db = await _db;
    if (!mounted) return;
    await TugasRepository(db).toggleSelesai(tugas.id!);
    unawaited(_muat());
  }

  Future<void> _bukaUbah(Tugas tugas) async {
    final db = await _db;
    if (!mounted) return;
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskFormPage(db: db, awal: tugas),
      ),
    );
    if (mounted) unawaited(_muat());
  }

  Future<void> _bukaTambah() async {
    final db = await _db;
    if (!mounted) return;
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskFormPage(db: db, matkulId: widget.courseId),
      ),
    );
    if (mounted) unawaited(_muat());
  }

  Future<void> _hapus(Tugas tugas) async {
    final id = tugas.id;
    if (id == null) return;
    final db = await _db;
    if (!mounted) return;
    await TugasRepository(db).hapus(id);
    if (!mounted) return;
    PolishedSnackbar.show(context, title: '${tugas.judul} dihapus');
    unawaited(_muat());
  }

  Future<bool> _geser(Tugas tugas, DismissDirection arah) async {
    if (arah == DismissDirection.startToEnd) {
      await _toggle(tugas);
      return false;
    }
    final yakin = await mintaKonfirmasiHapus(
      context,
      nama: tugas.judul,
      pesan: 'Tugas yang dihapus tidak bisa dikembalikan lagi.',
    );
    if (yakin) await _hapus(tugas);
    return false;
  }

  void _mulaiPilih() {
    setState(() {
      _memilih = true;
      _terpilih.clear();
    });
  }

  void _batalPilih() {
    setState(() {
      _memilih = false;
      _terpilih.clear();
    });
  }

  void _pilihSemua(List<Tugas> semua) {
    setState(() {
      _terpilih
        ..clear()
        ..addAll(semua.map((t) => t.id).whereType<int>());
    });
  }

  void _togglePilih(int id) {
    setState(() {
      if (!_terpilih.add(id)) _terpilih.remove(id);
    });
  }

  Future<void> _arsipkan() async {
    final ids = _terpilih.toList();
    if (ids.isEmpty) return;
    final db = await _db;
    if (!mounted) return;
    await TugasRepository(db).arsipkanBatch(ids);
    if (!mounted) return;
    _batalPilih();
    unawaited(_muat());
  }

  Future<void> _hapusTerpilih() async {
    final ids = _terpilih.toList();
    if (ids.isEmpty || !mounted) return;
    final yakin = await mintaKonfirmasiHapus(
      context,
      nama: '${ids.length} tugas',
      pesan: 'Tugas yang dihapus tidak bisa dikembalikan lagi.',
    );
    if (!yakin || !mounted) return;
    final db = await _db;
    if (!mounted) return;
    await TugasRepository(db).hapusBatch(ids);
    if (!mounted) return;
    _batalPilih();
    unawaited(_muat());
  }

  Future<void> _bukaArsip() async {
    final db = await _db;
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ArchiveHistoryPage(db: db)),
    );
    if (mounted) unawaited(_muat());
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    final brightness = Theme.of(context).brightness;
    final sekarang = DateTime.now();
    return Scaffold(
      backgroundColor: AppTokens.background(brightness),
      body: SafeArea(
        child: detail == null
            ? const Center(child: CircularProgressIndicator())
            : Builder(
                builder: (context) {
                  final data = detail;
                  final selesai = data.tugas.where((t) => t.selesai).length;
                  final aktif = data.tugas.length - selesai;
                  final tampil = _tab == 0
                      ? data.tugas.where((t) => !t.selesai).toList()
                      : data.tugas.where((t) => t.selesai).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_memilih)
                        MultiSelectHeader(
                          count: _terpilih.length,
                          onSelectAll: () => _pilihSemua(data.tugas),
                          onCancel: _batalPilih,
                        )
                      else
                        _Kepala(onKembali: () => Navigator.of(context).pop()),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.headerEdge,
                          vertical: AppTokens.spaceM,
                        ),
                        child: CourseSummaryCard(
                          nama: data.matkul.nama,
                          selesai: selesai,
                          total: data.tugas.length,
                          dosen: data.matkul.dosen,
                          hari: data.matkul.hari,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.headerEdge,
                        ),
                        child: SegmentedPillTrack(
                          labels: ['Aktif ($aktif)', 'Selesai ($selesai)'],
                          selectedIndex: _tab,
                          onSelected: (i) => setState(() => _tab = i),
                        ),
                      ),
                      const SizedBox(height: AppTokens.spaceS),
                      Expanded(
                        child: tampil.isEmpty
                            ? EmptyState(
                                message: data.tugas.isEmpty
                                    ? _kosong
                                    : _tab == 0
                                    ? 'Semua tugas selesai. Kerja bagus!'
                                    : 'Belum ada tugas selesai.',
                                onAdd: _tab == 0 ? _bukaTambah : _tidakAda,
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppTokens.headerEdge,
                                ),
                                itemCount: tampil.length,
                                itemBuilder: (context, i) {
                                  final t = tampil[i];
                                  final kartu = TaskCard(
                                    tugas: t,
                                    sekarang: sekarang,
                                    memilih: _memilih,
                                    terpilih: _terpilih.contains(t.id),
                                    onToggle: () => _toggle(t),
                                    onBuka: () => _bukaUbah(t),
                                    onPilih: () {
                                      final id = t.id;
                                      if (id != null) _togglePilih(id);
                                    },
                                  );
                                  if (_memilih) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppTokens.spaceS,
                                      ),
                                      child: kartu,
                                    );
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppTokens.spaceS,
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        AppTokens.radiusCard,
                                      ),
                                      child: Dismissible(
                                        key: Key('tugas-${t.id}'),
                                        confirmDismiss: (arah) =>
                                            _geser(t, arah),
                                        background: t.selesai
                                            ? _LatarGeser.kembalikan(context)
                                            : _LatarGeser.selesai(context),
                                        secondaryBackground: _LatarGeser.hapus(
                                          context,
                                        ),
                                        child: kartu,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                      if (_memilih)
                        MultiSelectActionBar(
                          selectedCount: _terpilih.length,
                          onArchive: () => unawaited(_arsipkan()),
                          onDelete: () => unawaited(_hapusTerpilih()),
                        )
                      else
                        _BarBawah(
                          onTambah: _bukaTambah,
                          onOpsi: _mulaiPilih,
                          onRiwayat: () => unawaited(_bukaArsip()),
                        ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _Kepala extends StatelessWidget {
  const new({required this.onKembali});

  final VoidCallback onKembali;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.headerEdge,
        AppTokens.spaceS,
        AppTokens.headerEdge,
        AppTokens.spaceS,
      ),
      child: Row(
        children: [
          Tooltip(
            message: 'Back',
            child: BackBtn(onPressed: onKembali),
          ),
          const SizedBox(width: AppTokens.spaceS),
          Expanded(
            child: Text(
              'Detail Mata Kuliah',
              style: TextStyle(
                color: AppTokens.textPrimary(brightness),
                fontSize: AppTokens.judulDetail,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LatarGeser extends StatelessWidget {
  const new({
    required this.warna,
    required this.tinta,
    required this.ikon,
    required this.label,
    required this.kiri,
  });

  factory selesai(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _LatarGeser(
      warna: dark ? AppTokens.darkSwipeDoneFill : AppTokens.orangeTint,
      tinta: dark ? AppTokens.primaryOrangeDark : AppTokens.orangeTintText,
      ikon: Icons.check_circle_outline,
      label: 'Selesai',
      kiri: true,
    );
  }

  factory kembalikan(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _LatarGeser(
      warna: dark ? AppTokens.courseCoolDark : AppTokens.infoSoftTint,
      tinta: AppTokens.infoBlue,
      ikon: Icons.undo_rounded,
      label: 'Kembalikan',
      kiri: true,
    );
  }

  factory hapus(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _LatarGeser(
      warna: dark ? AppTokens.darkSwipeDeleteFill : AppTokens.dangerSoftTint,
      tinta: dark ? AppTokens.dangerRed : AppTokens.dangerText,
      ikon: Icons.delete_outline,
      label: 'Hapus',
      kiri: false,
    );
  }

  final Color warna;
  final Color tinta;
  final IconData ikon;
  final String label;
  final bool kiri;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final atas = Color.lerp(warna, Colors.black, dark ? 0.28 : 0.08) ?? warna;
    return Container(
      alignment: kiri ? Alignment.centerLeft : Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [atas, warna],
        ),
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: tinta.withValues(alpha: dark ? 0.28 : 0.16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, color: tinta),
          const SizedBox(height: AppTokens.spaceXS),
          Text(
            label,
            style: TextStyle(
              color: tinta,
              fontSize: AppTokens.teksKecil,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BarBawah extends StatelessWidget {
  const new({
    required this.onTambah,
    required this.onOpsi,
    required this.onRiwayat,
  });

  final VoidCallback onTambah;
  final VoidCallback onOpsi;
  final VoidCallback onRiwayat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.spaceM,
        AppTokens.spaceS,
        AppTokens.fabEdge,
        AppTokens.spaceM,
      ),
      child: Row(
        children: [
          LiquidGlass(
            width: AppTokens.navWidth,
            height: AppTokens.navHeight,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            child: Row(
              children: [
                _TombolDock(
                  label: 'Opsi',
                  ikon: RemindlyGlyph.sliders,
                  onTap: onOpsi,
                ),
                const SizedBox(
                  width: 1,
                  height: AppTokens.headerIconSize,
                  child: ColoredBox(color: AppTokens.headerDivider),
                ),
                _TombolDock(
                  label: 'Riwayat',
                  ikon: RemindlyGlyph.history,
                  onTap: onRiwayat,
                ),
              ],
            ),
          ),
          const Spacer(),
          SquircleFAB(onPressed: onTambah),
        ],
      ),
    );
  }
}

class _TombolDock extends StatelessWidget {
  const new({required this.label, required this.ikon, required this.onTap});

  final String label;
  final RemindlyGlyph ikon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StrokeIcon(
                    icon: ikon,
                    color: AppTokens.textPrimary(brightness),
                    size: AppTokens.iconMeta,
                  ),
                  const SizedBox(width: AppTokens.spaceXS),
                  Text(
                    label,
                    style: TextStyle(
                      color: AppTokens.textPrimary(brightness),
                      fontSize: AppTokens.teksMeta,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
