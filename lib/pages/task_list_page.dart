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
import 'package:remindly_app/widgets/delete_confirm_dialog.dart';
import 'package:remindly_app/widgets/floating_dock.dart';
import 'package:remindly_app/widgets/header_action_group.dart';
import 'package:remindly_app/widgets/multi_select_action_bar.dart';
import 'package:remindly_app/widgets/multi_select_header.dart';
import 'package:remindly_app/widgets/polished_snackbar.dart';
import 'package:remindly_app/widgets/segmented_pill_track.dart';
import 'package:remindly_app/widgets/task_card.dart';
import 'package:sqflite/sqflite.dart';

class _Daftar {
  const new({required this.tugas, required this.matkul});

  final List<Tugas> tugas;
  final Map<int, MataKuliah> matkul;
}

class TaskListPage extends StatefulWidget {
  const new({super.key, this.db, this.onPindahTab});

  final Database? db;
  final ValueChanged<int>? onPindahTab;

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  static const _labelFilter = <String>[
    'Semua',
    'Aktif',
    'Selesai',
    'Terlambat',
  ];

  late Future<Database> _db;
  _Daftar? _data;
  FilterTugas _filter = FilterTugas.belumSelesai;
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
    final tugas = await TugasRepository(db).daftar(FilterTugas.semua);
    final matkul = await MataKuliahRepository(db).semua();
    if (!mounted) return;
    setState(() {
      _data = _Daftar(
        tugas: tugas,
        matkul: <int, MataKuliah>{
          for (final m in matkul)
            if (m.id != null) m.id!: m,
        },
      );
      final ids = tugas.map((t) => t.id).whereType<int>().toSet();
      _terpilih.removeWhere((id) => !ids.contains(id));
    });
  }

  Future<void> _bukaForm({Tugas? awal}) async {
    final db = await _db;
    if (!mounted) return;
    final simpan = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (_) => TaskFormPage(db: db, awal: awal),
    );
    if (simpan ?? false) unawaited(_muat());
  }

  Future<void> _toggle(Tugas tugas, {bool snackbar = false}) async {
    final id = tugas.id;
    if (id == null) return;
    final db = await _db;
    if (!mounted) return;
    final hasil = await TugasRepository(db).toggleSelesai(id);
    if (!mounted) return;
    if (snackbar && hasil != null) {
      PolishedSnackbar.show(
        context,
        title: hasil.selesai
            ? 'Tugas ditandai selesai'
            : 'Tugas dikembalikan ke aktif',
        actionLabel: 'Urungkan',
        onAction: () => unawaited(_urungkan(id)),
      );
      unawaited(_muatNanti());
      return;
    }
    unawaited(_muat());
  }

  Future<void> _muatNanti() async {
    await Future<void>.delayed(AppTokens.motionMedium);
    await _muat();
  }

  Future<void> _urungkan(int id) async {
    final db = await _db;
    if (!mounted) return;
    await TugasRepository(db).toggleSelesai(id);
    unawaited(_muat());
  }

  Future<void> _hapus(Tugas tugas) async {
    final id = tugas.id;
    if (id == null) return;
    final db = await _db;
    if (!mounted) return;
    await TugasRepository(db).hapus(id);
  }

  Future<bool> _konfirmasiGeser(DismissDirection arah, Tugas tugas) async {
    if (arah == DismissDirection.startToEnd) {
      await _toggle(tugas, snackbar: true);
      return false;
    }
    if (!mounted) return false;
    final yakin = await mintaKonfirmasiHapus(
      context,
      nama: tugas.judul,
      pesan: 'Tugas yang dihapus tidak bisa dikembalikan lagi.',
    );
    if (!yakin || !mounted) return false;
    await _hapus(tugas);
    unawaited(_muatNanti());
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

  void _pilihSemua() {
    final data = _data;
    if (data == null) return;
    final terlihat = _saring(data.tugas, DateTime.now());
    setState(() {
      _terpilih
        ..clear()
        ..addAll(terlihat.map((t) => t.id).whereType<int>());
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

  List<Tugas> _saring(List<Tugas> semua, DateTime sekarang) {
    switch (_filter) {
      case FilterTugas.semua:
        return semua;
      case FilterTugas.belumSelesai:
        return semua.where((t) => !t.selesai).toList();
      case FilterTugas.selesai:
        return semua.where((t) => t.selesai).toList();
      case FilterTugas.terlambat:
        return semua.where((t) => t.isTerlambat(sekarang)).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final data = _data;
    final sekarang = DateTime.now();
    final semua = data?.tugas ?? const <Tugas>[];
    final aktif = semua.where((t) => !t.selesai).length;
    return Scaffold(
      extendBody: true,
      backgroundColor: AppTokens.background(brightness),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Kepala(
              aktif: aktif,
              tampilHitungan: data != null && semua.isEmpty,
              memilih: _memilih,
              jumlahPilih: _terpilih.length,
              onOptions: _mulaiPilih,
              onHistory: () => unawaited(_bukaArsip()),
              onSelectAll: _pilihSemua,
              onCancel: _batalPilih,
            ),
            if (!_memilih) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.headerEdge,
                ),
                child: SegmentedPillTrack(
                  labels: _labelFilter,
                  selectedIndex: _filter.index,
                  onSelected: (i) {
                    final filter = FilterTugas.values[i];
                    if (filter == _filter) return;
                    setState(() {
                      _filter = filter;
                      _terpilih.clear();
                    });
                  },
                ),
              ),
              const SizedBox(height: AppTokens.spaceS),
            ],
            Expanded(child: _isi(data, sekarang)),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(AppTokens.headerEdge, 0, 0, 12),
        child: _memilih
            ? MultiSelectActionBar(
                selectedCount: _terpilih.length,
                onArchive: () => unawaited(_arsipkan()),
                onDelete: () => unawaited(_hapusTerpilih()),
              )
            : FloatingDock(
                selectedIndex: 1,
                onSelected: (i) => widget.onPindahTab?.call(i),
                onAdd: () => unawaited(_bukaForm()),
              ),
      ),
    );
  }

  Widget _isi(_Daftar? data, DateTime sekarang) {
    if (data == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final terlihat = _saring(data.tugas, sekarang);
    if (terlihat.isEmpty) {
      if (_filter == FilterTugas.terlambat) {
        return const _KotakKosong(
          ikon: Icons.check,
          warnaIkon: AppTokens.successText,
          latarIkon: AppTokens.successSoftTint,
          judul: 'Tidak ada tugas terlambat',
          pesan: 'Semua tugasmu masih aman tepat waktu.',
        );
      }
      if (_filter == FilterTugas.selesai) {
        return const _KotakKosong(
          ikon: Icons.task_alt,
          warnaIkon: AppTokens.orangeTintText,
          latarIkon: AppTokens.orangeTint,
          judul: 'Belum ada tugas selesai',
          pesan: 'Tugas yang sudah selesai muncul di sini.',
        );
      }
      if (data.tugas.isNotEmpty) {
        return const _KotakKosong(
          ikon: Icons.inbox_outlined,
          warnaIkon: AppTokens.orangeTintText,
          latarIkon: AppTokens.orangeTint,
          judul: 'Tidak ada tugas aktif',
          pesan: 'Semua tugas aktif sudah selesai.',
        );
      }
      return _KotakKosong(
        ikon: Icons.inbox_outlined,
        warnaIkon: AppTokens.primaryOrange,
        latarIkon: AppTokens.orangeTint,
        judul: 'Belum ada tugas',
        pesan: 'Tekan tombol + untuk menambah.',
        tombol: '+ Tambah Tugas',
        onTap: () => unawaited(_bukaForm()),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.headerEdge,
        AppTokens.spaceXS,
        AppTokens.headerEdge,
        AppTokens.spaceXL * 3,
      ),
      itemCount: terlihat.length,
      itemBuilder: (context, i) {
        final tugas = terlihat[i];
        final id = tugas.id;
        final kartu = TaskCard(
          tugas: tugas,
          matkul: data.matkul[tugas.matkulId],
          sekarang: sekarang,
          memilih: _memilih,
          terpilih: id != null && _terpilih.contains(id),
          onToggle: () => unawaited(_toggle(tugas)),
          onBuka: () => unawaited(_bukaForm(awal: tugas)),
          onPilih: id == null ? () {} : () => _togglePilih(id),
        );
        if (_memilih) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.spaceS),
            child: kartu,
          );
        }
        final dark = Theme.of(context).brightness == Brightness.dark;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTokens.spaceS),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            child: Dismissible(
              key: ValueKey<int>(tugas.id ?? i),
              confirmDismiss: (arah) => _konfirmasiGeser(arah, tugas),
              background: tugas.selesai
                  ? _LatarGeser(
                      warna: dark
                          ? AppTokens.courseCoolDark
                          : AppTokens.infoSoftTint,
                      tinta: AppTokens.infoBlue,
                      ikon: Icons.undo_rounded,
                      label: 'Kembalikan',
                      kiri: true,
                    )
                  : _LatarGeser(
                      warna: dark
                          ? AppTokens.darkSwipeDoneFill
                          : AppTokens.orangeTint,
                      tinta: dark
                          ? AppTokens.primaryOrangeDark
                          : AppTokens.orangeTintText,
                      ikon: Icons.check_circle_outline,
                      label: 'Selesai',
                      kiri: true,
                    ),
              secondaryBackground: _LatarGeser(
                warna: dark
                    ? AppTokens.darkSwipeDeleteFill
                    : AppTokens.dangerSoftTint,
                tinta: dark ? AppTokens.dangerRed : AppTokens.dangerText,
                ikon: Icons.delete_outline,
                label: 'Hapus',
                kiri: false,
              ),
              child: kartu,
            ),
          ),
        );
      },
    );
  }
}

class _Kepala extends StatelessWidget {
  const new({
    required this.aktif,
    required this.tampilHitungan,
    required this.memilih,
    required this.jumlahPilih,
    required this.onOptions,
    required this.onHistory,
    required this.onSelectAll,
    required this.onCancel,
  });

  final int aktif;
  final bool tampilHitungan;
  final bool memilih;
  final int jumlahPilih;
  final VoidCallback onOptions;
  final VoidCallback onHistory;
  final VoidCallback onSelectAll;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.headerEdge,
        AppTokens.spaceS,
        AppTokens.headerEdge,
        AppTokens.spaceM,
      ),
      child: memilih
          ? MultiSelectHeader(
              count: jumlahPilih,
              onSelectAll: onSelectAll,
              onCancel: onCancel,
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tugas',
                        style: TextStyle(
                          color: AppTokens.textPrimary(brightness),
                          fontSize: AppTokens.judulHalaman,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      if (tampilHitungan)
                        Text(
                          '$aktif tugas aktif',
                          style: TextStyle(
                            color: AppTokens.textSecondary(brightness),
                            fontSize: AppTokens.teksKecil,
                          ),
                        ),
                    ],
                  ),
                ),
                HeaderTrailing(onOptions: onOptions, onHistory: onHistory),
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

class _KotakKosong extends StatelessWidget {
  const new({
    required this.ikon,
    required this.warnaIkon,
    required this.latarIkon,
    required this.judul,
    required this.pesan,
    this.tombol,
    this.onTap,
  });

  final IconData ikon;
  final Color warnaIkon;
  final Color latarIkon;
  final String judul;
  final String pesan;
  final String? tombol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.headerEdge,
          vertical: AppTokens.spaceM,
        ),
        child: SizedBox(
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppTokens.secondary(brightness),
              borderRadius: BorderRadius.circular(AppTokens.radiusCalendar),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.spaceL),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: AppTokens.spaceXL * 2,
                    height: AppTokens.spaceXL * 2,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: latarIkon,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(ikon, color: warnaIkon),
                  ),
                  const SizedBox(height: AppTokens.spaceM),
                  Text(
                    judul,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTokens.textPrimary(brightness),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceXS),
                  Text(
                    pesan,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTokens.textSecondary(brightness),
                      fontSize: AppTokens.teksMeta,
                    ),
                  ),
                  if (tombol != null && onTap != null) ...[
                    const SizedBox(height: AppTokens.spaceM),
                    FilledButton(
                      onPressed: onTap,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTokens.primaryOrange,
                        foregroundColor: AppTokens.onPrimary,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(tombol!),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
