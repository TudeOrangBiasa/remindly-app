import 'dart:async';

import 'package:flutter/material.dart';
import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/pages/task_form_page.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/back_btn.dart';
import 'package:remindly_app/widgets/course_summary_card.dart';
import 'package:remindly_app/widgets/delete_confirm_dialog.dart';
import 'package:remindly_app/widgets/empty_state.dart';
import 'package:remindly_app/widgets/liquid_glass.dart';
import 'package:remindly_app/widgets/polished_snackbar.dart';
import 'package:remindly_app/widgets/segmented_pill_track.dart';
import 'package:remindly_app/widgets/squircle_fab.dart';
import 'package:remindly_app/widgets/status_badge.dart';
import 'package:remindly_app/widgets/task_check.dart';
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
  Future<_Detail>? _detail;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _db = widget.db != null ? Future.value(widget.db) : AppDatabase.open();
    unawaited(_muat());
  }

  Future<void> _muat() async {
    final db = await _db;
    if (!mounted) return;
    setState(() {
      _detail = _baca(db);
    });
  }

  Future<_Detail> _baca(Database db) async {
    final matkul = await MataKuliahRepository(db).perId(widget.courseId);
    final tugas = await TugasRepository(db).daftarPerMatkul(widget.courseId);
    return _Detail(
      matkul: matkul ?? const MataKuliah(nama: 'Mata kuliah'),
      tugas: tugas,
    );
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

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      backgroundColor: AppTokens.background(brightness),
      body: SafeArea(
        child: detail == null
            ? const Center(child: CircularProgressIndicator())
            : FutureBuilder<_Detail>(
                future: detail,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final data = snapshot.data!;
                  final selesai = data.tugas.where((t) => t.selesai).length;
                  final tampil = _tab == 0
                      ? data.tugas.where((t) => !t.selesai).toList()
                      : data.tugas.where((t) => t.selesai).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Kepala(onKembali: () => Navigator.of(context).pop()),
                      Padding(
                        padding: const EdgeInsets.all(AppTokens.spaceM),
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
                          horizontal: AppTokens.spaceM,
                        ),
                        child: SegmentedPillTrack(
                          labels: const ['Aktif', 'Selesai'],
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
                                  horizontal: AppTokens.spaceM,
                                ),
                                itemCount: tampil.length,
                                itemBuilder: (context, i) {
                                  final t = tampil[i];
                                  return Dismissible(
                                    key: Key('tugas-${t.id}'),
                                    confirmDismiss: (arah) => _geser(t, arah),
                                    background: _LatarGeser.selesai(),
                                    secondaryBackground: _LatarGeser.hapus(),
                                    child: _BarisTugas(
                                      tugas: t,
                                      onToggle: () => _toggle(t),
                                      onBuka: () => _bukaUbah(t),
                                    ),
                                  );
                                },
                              ),
                      ),
                      _BarBawah(onTambah: _bukaTambah),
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
        AppTokens.spaceM,
        AppTokens.spaceS,
        AppTokens.spaceM,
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

class _BarisTugas extends StatelessWidget {
  const new({
    required this.tugas,
    required this.onToggle,
    required this.onBuka,
  });

  final Tugas tugas;
  final VoidCallback onToggle;
  final VoidCallback onBuka;

  String _tampil(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final sekarang = DateTime.now();
    final terlambat = tugas.isTerlambat(sekarang);
    final hampir = tugas.isHampir(sekarang);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.spaceXS),
      child: Material(
        color: AppTokens.card(brightness),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          side: BorderSide(color: AppTokens.border(brightness)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.spaceXS,
            AppTokens.spaceS,
            AppTokens.spaceM,
            AppTokens.spaceS,
          ),
          child: Row(
            children: [
              TaskCheck(
                key: Key('cek-${tugas.id}'),
                selesai: tugas.selesai,
                terlambat: terlambat,
                label: 'Selesai ${tugas.judul}',
                onTap: onToggle,
              ),
              Expanded(
                child: InkWell(
                  onTap: onBuka,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tugas.judul,
                              style: TextStyle(
                                color: tugas.selesai
                                    ? AppTokens.lightMuted
                                    : AppTokens.textPrimary(brightness),
                                fontSize: AppTokens.judulKartu,
                                fontWeight: FontWeight.w600,
                                decoration: tugas.selesai
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            const SizedBox(height: AppTokens.spaceXS),
                            Text(
                              _tampil(tugas.deadline),
                              style: TextStyle(
                                color: AppTokens.textSecondary(brightness),
                                fontSize: AppTokens.teksMeta,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!tugas.selesai && terlambat)
                        const StatusBadge.terlambat(),
                      if (!tugas.selesai && hampir) const StatusBadge.hampir(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LatarGeser extends StatelessWidget {
  const new({required this.selesai});

  factory selesai() => const _LatarGeser(selesai: true);
  factory hapus() => const _LatarGeser(selesai: false);

  final bool selesai;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: selesai ? Alignment.centerLeft : Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceM),
      decoration: BoxDecoration(
        color: selesai ? AppTokens.successGreen : AppTokens.dangerRed,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
      child: Text(
        selesai ? 'Selesai' : 'Hapus',
        style: const TextStyle(
          color: AppTokens.onPrimary,
          fontSize: AppTokens.teksMeta,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _BarBawah extends StatelessWidget {
  const new({required this.onTambah});

  final VoidCallback onTambah;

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
            child: const Row(
              children: [
                _TombolDock(label: 'Opsi', onTap: _BarBawah._nihil),
                SizedBox(
                  width: 1,
                  height: AppTokens.headerIconSize,
                  child: ColoredBox(color: AppTokens.headerDivider),
                ),
                _TombolDock(label: 'Riwayat', onTap: _BarBawah._nihil),
              ],
            ),
          ),
          const Spacer(),
          SquircleFAB(onPressed: onTambah),
        ],
      ),
    );
  }

  static void _nihil() {}
}

class _TombolDock extends StatelessWidget {
  const new({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: AppTokens.textPrimary(brightness),
                  fontSize: AppTokens.teksMeta,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
