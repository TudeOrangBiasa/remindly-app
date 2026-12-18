import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/notifications/notifikasi_service.dart';
import 'package:remindly_app/onboarding/tour_keys.dart';
import 'package:remindly_app/pages/archive_history_page.dart';
import 'package:remindly_app/pages/task_form_page.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/app_loading_indicator.dart';
import 'package:remindly_app/widgets/delete_confirm_dialog.dart';
import 'package:remindly_app/widgets/floating_dock.dart';
import 'package:remindly_app/widgets/header_action_group.dart';
import 'package:remindly_app/widgets/multi_select_action_bar.dart';
import 'package:remindly_app/widgets/multi_select_header.dart';
import 'package:remindly_app/widgets/polished_snackbar.dart';
import 'package:remindly_app/widgets/segmented_pill_track.dart';
import 'package:remindly_app/widgets/swipe_task_row.dart';
import 'package:remindly_app/widgets/task_card.dart';
import 'package:sqflite/sqflite.dart';

class _Daftar {
  const new({
    required this.tugas,
    required this.hitungan,
    required this.matkul,
  });

  final List<Tugas> tugas;
  final HitunganFilter hitungan;
  final Map<int, MataKuliah> matkul;
}

class TaskListPage extends StatefulWidget {
  const new({super.key, this.db, this.onPindahTab});

  final Database? db;
  final ValueChanged<int>? onPindahTab;

  @override
  State<TaskListPage> createState() => TaskListPageState();
}

class TaskListPageState extends State<TaskListPage> {
  static const _labelFilter = <String>[
    'Semua',
    'Aktif',
    'Selesai',
    'Terlambat',
  ];

  late Future<Database> _db;
  _Daftar? _data;
  int _muatKe = 0;
  FilterTugas _filter = FilterTugas.belumSelesai;
  bool _memilih = false;
  final Set<int> _terpilih = <int>{};
  final _pengendaliCari = TextEditingController();
  String _kataCari = '';

  bool get _sedangCari => _kataCari.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _db = widget.db != null ? Future.value(widget.db) : AppDatabase.open();
    unawaited(_muat());
  }

  @override
  void dispose() {
    _pengendaliCari.dispose();
    super.dispose();
  }

  Future<void> _muat({bool jadwalkanNotifikasi = true}) async {
    final ke = ++_muatKe;
    final db = await _db;
    final repo = TugasRepository(db);
    final (tugas, hitungan, matkul) = await (
      repo.daftar(_filter, cari: _kataCari),
      repo.hitungFilter(),
      MataKuliahRepository(db).semua(),
    ).wait;
    if (!mounted || ke != _muatKe) return;
    setState(() {
      _data = _Daftar(
        tugas: tugas,
        hitungan: hitungan,
        matkul: <int, MataKuliah>{
          for (final m in matkul)
            if (m.id != null) m.id!: m,
        },
      );
      final ids = tugas.map((t) => t.id).whereType<int>().toSet();
      _terpilih.removeWhere((id) => !ids.contains(id));
    });
    if (jadwalkanNotifikasi) {
      unawaited(NotifikasiService.jadwalkanUlangDariDb(db));
    }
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
    final jadwal = ++_muatKe;
    await Future<void>.delayed(AppTokens.motionMedium);
    if (!mounted || jadwal != _muatKe) return;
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

  void _mulaiPilih([int? id]) {
    if (id != null) unawaited(HapticFeedback.mediumImpact());
    final cariAktif = _sedangCari;
    setState(() {
      _memilih = true;
      _terpilih.clear();
      _kataCari = '';
      if (id != null) _terpilih.add(id);
    });
    _pengendaliCari.clear();
    if (cariAktif) unawaited(_muat(jadwalkanNotifikasi: false));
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
    setState(() {
      _terpilih
        ..clear()
        ..addAll(data.tugas.map((t) => t.id).whereType<int>());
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

  Future<void> bukaArsipDariTur() => _bukaArsip();

  void _hapusKataCari() {
    _pengendaliCari.clear();
    setState(() => _kataCari = '');
    unawaited(_muat(jadwalkanNotifikasi: false));
  }

  Widget _kolomCari() {
    final skema = Theme.of(context).colorScheme;
    return Semantics(
      key: TourKeys.searchBar,
      identifier: 'cari-tugas',
      container: true,
      explicitChildNodes: true,
      child: M3ESearchBar(
        key: const Key('cari-tugas'),
        controller: _pengendaliCari,
        hintText: 'Cari tugas berdasarkan judul...',
        leading: Icon(Icons.search, color: skema.onSurfaceVariant),
        trailing: _sedangCari
            ? <Widget>[
                IconButton(
                  key: const Key('hapus-pencarian'),
                  tooltip: 'Hapus kata kunci',
                  onPressed: _hapusKataCari,
                  icon: Icon(Icons.clear, color: skema.onSurfaceVariant),
                ),
              ]
            : null,
        textInputAction: TextInputAction.search,
        margin: 0,
        focusedMargin: 0,
        backgroundColor: WidgetStatePropertyAll(skema.surfaceContainerHigh),
        focusIndicatorColor: skema.primary,
        textStyle: WidgetStatePropertyAll(TextStyle(color: skema.onSurface)),
        hintStyle: WidgetStatePropertyAll(
          TextStyle(color: skema.onSurfaceVariant),
        ),
        onChanged: (nilai) {
          setState(() => _kataCari = nilai);
          unawaited(_muat(jadwalkanNotifikasi: false));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final data = _data;
    final sekarang = DateTime.now();
    final aktif = data?.hitungan.belumSelesai ?? 0;
    return Scaffold(
      extendBody: true,
      backgroundColor: AppTokens.background(brightness),
      body: SafeArea(
        bottom: _memilih,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Kepala(
              aktif: aktif,
              tampilHitungan: data != null && data.hitungan.semua == 0,
              memilih: _memilih,
              jumlahPilih: _terpilih.length,
              onOptions: _mulaiPilih,
              onHistory: () => unawaited(_bukaArsip()),
              onSelectAll: _pilihSemua,
              onCancel: _batalPilih,
            ),
            if (!_memilih) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.headerEdge,
                  0,
                  AppTokens.headerEdge,
                  AppTokens.spaceS,
                ),
                child: _kolomCari(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.headerEdge,
                ),
                child: KeyedSubtree(
                  key: TourKeys.filterBar,
                  child: SegmentedPillTrack(
                    labels: _labelFilter,
                    selectedIndex: _filter.index,
                    onSelected: (i) {
                      final filter = FilterTugas.values[i];
                      if (filter == _filter) return;
                      setState(() {
                        _filter = filter;
                        _terpilih.clear();
                        _data = null;
                      });
                      unawaited(_muat());
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.spaceS),
            ],
            Expanded(child: _isi(data, sekarang)),
          ],
        ),
      ),
      bottomNavigationBar: _memilih
          ? MultiSelectActionBar(
              selectedCount: _terpilih.length,
              onArchive: () => unawaited(_arsipkan()),
              onDelete: () => unawaited(_hapusTerpilih()),
            )
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(
                AppTokens.headerEdge,
                0,
                0,
                12,
              ),
              child: FloatingDock(
                selectedIndex: 1,
                onSelected: (i) => widget.onPindahTab?.call(i),
                onAdd: () => unawaited(_bukaForm()),
              ),
            ),
    );
  }

  Widget _isi(_Daftar? data, DateTime sekarang) {
    if (data == null) {
      return const Center(child: AppLoadingIndicator());
    }
    final terlihat = data.tugas;
    if (terlihat.isEmpty) {
      if (_sedangCari) {
        return _KotakKosong(
          ikon: Icons.search_off,
          warnaIkon: AppTokens.orangeTintText,
          latarIkon: AppTokens.orangeTint,
          judul: 'Tidak ada tugas ditemukan',
          pesan:
              'Tidak ada tugas dengan judul "${_kataCari.trim()}" '
              'di filter ${_labelFilter[_filter.index]}. '
              'Coba kata kunci lain.',
        );
      }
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
      if (_filter == FilterTugas.belumSelesai && data.hitungan.semua > 0) {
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
    final jarakDock = _memilih
        ? AppTokens.spaceM
        : MediaQuery.viewPaddingOf(context).bottom +
              AppTokens.navHeight +
              AppTokens.spaceXL +
              AppTokens.spaceS;
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        AppTokens.headerEdge,
        AppTokens.spaceXS,
        AppTokens.headerEdge,
        jarakDock,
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
          onLongPress: id == null ? null : () => _mulaiPilih(id),
        );
        if (_memilih) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.spaceS),
            child: kartu,
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTokens.spaceS),
          child: SwipeTaskRow(
            dismissKey: ValueKey<int>(tugas.id ?? i),
            selesai: tugas.selesai,
            onConfirm: (arah) => _konfirmasiGeser(arah, tugas),
            child: kartu,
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
                      fontSize: AppTokens.teksIsi,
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
