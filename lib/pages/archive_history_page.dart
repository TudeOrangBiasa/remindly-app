import 'dart:async';

import 'package:flutter/material.dart';
import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/riwayat_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/notifications/notifikasi_service.dart';
import 'package:remindly_app/onboarding/tour_keys.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/app_loading_indicator.dart';
import 'package:remindly_app/widgets/back_btn.dart';
import 'package:remindly_app/widgets/delete_confirm_dialog.dart';
import 'package:remindly_app/widgets/polished_snackbar.dart';
import 'package:remindly_app/widgets/segmented_pill_track.dart';
import 'package:remindly_app/widgets/stroke_icon.dart';
import 'package:remindly_app/widgets/swipe_task_row.dart';
import 'package:sqflite/sqflite.dart';

enum _Tab { arsip, riwayat }

enum _FilterArsip { semua, tugas, matkul }

enum _FilterRiwayat { semua, selesai, dihapus }

class _ArsipItem {
  const new({
    required this.id,
    required this.title,
    required this.waktu,
    required this.isCourse,
    required this.matkul,
  });

  final int id;
  final String title;
  final DateTime? waktu;
  final bool isCourse;
  final String matkul;
}

class _RiwayatItem {
  const new({
    required this.aksi,
    required this.judul,
    required this.matkul,
    required this.waktu,
  });

  final String aksi;
  final String judul;
  final String matkul;
  final DateTime waktu;
}

class _Data {
  const new({required this.arsip, required this.riwayat});

  final List<_ArsipItem> arsip;
  final List<_RiwayatItem> riwayat;
}

class ArchiveHistoryPage extends StatefulWidget {
  const new({super.key, this.db});

  final Database? db;

  @override
  State<ArchiveHistoryPage> createState() => _ArchiveHistoryPageState();
}

class _ArchiveHistoryPageState extends State<ArchiveHistoryPage> {
  static const _bulan = <String>[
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

  static const _bannerArsip =
      'Item di arsip disembunyikan dari Beranda dan pengingat aktif. '
      'Kamu bisa memulihkannya kapan saja.';
  static const _bannerRiwayat =
      'Riwayat mencatat tugas yang sudah selesai atau dihapus '
      'dalam 30 hari terakhir.';

  static const _labelArsip = <_FilterArsip, String>{
    _FilterArsip.semua: 'Semua',
    _FilterArsip.tugas: 'Tugas',
    _FilterArsip.matkul: 'Mata Kuliah',
  };

  static const _labelRiwayat = <_FilterRiwayat, String>{
    _FilterRiwayat.semua: 'Semua',
    _FilterRiwayat.selesai: 'Selesai',
    _FilterRiwayat.dihapus: 'Dihapus',
  };

  late Future<Database> _db;
  _Data? _data;
  _Tab _tab = _Tab.arsip;
  _FilterArsip _filterArsip = _FilterArsip.semua;
  _FilterRiwayat _filterRiwayat = _FilterRiwayat.semua;

  @override
  void initState() {
    super.initState();
    _db = widget.db != null ? Future.value(widget.db) : AppDatabase.open();
    unawaited(_muat());
  }

  Future<void> _muat() async {
    final db = await _db;
    final tugasArsip = await TugasRepository(db).daftarArsip();
    final matkulArsip = await MataKuliahRepository(db).daftarArsip();
    final semuaMatkul = await MataKuliahRepository(db)
        .semua(termasukArsip: true);
    final nama = <int, String>{
      for (final m in semuaMatkul)
        if (m.id != null) m.id!: m.nama,
    };
    final arsip =
        <_ArsipItem>[
          for (final t in tugasArsip)
            _ArsipItem(
              id: t.id!,
              title: t.judul,
              waktu: t.archivedAt,
              isCourse: false,
              matkul: nama[t.matkulId] ?? '',
            ),
          for (final m in matkulArsip)
            _ArsipItem(
              id: m.id!,
              title: m.nama,
              waktu: m.archivedAt,
              isCourse: true,
              matkul: '',
            ),
        ]..sort((a, b) {
          final x = a.waktu;
          final y = b.waktu;
          if (x == null && y == null) return b.id.compareTo(a.id);
          if (x == null) return 1;
          if (y == null) return -1;
          return y.compareTo(x);
        });
    final rows = await RiwayatRepository(db).daftar();
    final riwayat = <_RiwayatItem>[];
    for (final row in rows) {
      final aksi = row['aksi'] as String? ?? '';
      if (aksi != 'Selesai' && aksi != 'Dihapus') continue;
      final waktu = DateTime.tryParse(row['waktu'] as String? ?? '');
      if (waktu == null) continue;
      final matkulId = row['matkul_id'] as int?;
      riwayat.add(
        _RiwayatItem(
          aksi: aksi,
          judul: row['judul'] as String? ?? '',
          matkul: matkulId == null ? '' : (nama[matkulId] ?? ''),
          waktu: waktu,
        ),
      );
    }
    if (!mounted) return;
    setState(() {
      _data = _Data(arsip: arsip, riwayat: riwayat);
    });
    unawaited(NotifikasiService.jadwalkanUlangDariDb(db));
  }

  int get _jumlahArsipTugas =>
      _data?.arsip.where((a) => !a.isCourse).length ?? 0;

  int get _jumlahArsipMatkul =>
      _data?.arsip.where((a) => a.isCourse).length ?? 0;

  int get _jumlahArsip => _data?.arsip.length ?? 0;

  int get _jumlahSelesai =>
      _data?.riwayat.where((r) => r.aksi == 'Selesai').length ?? 0;

  int get _jumlahDihapus =>
      _data?.riwayat.where((r) => r.aksi == 'Dihapus').length ?? 0;

  int get _jumlahRiwayat => _data?.riwayat.length ?? 0;

  List<_ArsipItem> get _arsipTerfilter {
    final semua = _data?.arsip ?? const <_ArsipItem>[];
    switch (_filterArsip) {
      case _FilterArsip.semua:
        return semua;
      case _FilterArsip.tugas:
        return semua.where((a) => !a.isCourse).toList();
      case _FilterArsip.matkul:
        return semua.where((a) => a.isCourse).toList();
    }
  }

  List<_RiwayatItem> get _riwayatTerfilter {
    final semua = _data?.riwayat ?? const <_RiwayatItem>[];
    switch (_filterRiwayat) {
      case _FilterRiwayat.semua:
        return semua;
      case _FilterRiwayat.selesai:
        return semua.where((r) => r.aksi == 'Selesai').toList();
      case _FilterRiwayat.dihapus:
        return semua.where((r) => r.aksi == 'Dihapus').toList();
    }
  }

  String _dua(int nilai) => nilai.toString().padLeft(2, '0');

  String _tanggal(DateTime? d) {
    if (d == null) return '-';
    return '${d.day} ${_bulan[d.month - 1]}';
  }

  String _waktuRiwayat(DateTime d) {
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    final hari = DateTime(d.year, d.month, d.day);
    if (hari == hariIni) {
      return 'hari ini · ${_dua(d.hour)}:${_dua(d.minute)}';
    }
    if (hariIni.difference(hari).inDays == 1) return 'kemarin';
    return '${d.day} ${_bulan[d.month - 1]}';
  }

  String _subjudulArsip(_ArsipItem item) {
    if (item.isCourse) {
      return 'Mata Kuliah · ${_tanggal(item.waktu)}';
    }
    final tanggal = _tanggal(item.waktu);
    if (item.matkul.isEmpty) return 'Diarsipkan $tanggal';
    return 'Diarsipkan $tanggal · ${item.matkul}';
  }

  String _subjudulRiwayat(_RiwayatItem item) {
    final bagian = <String>['${item.aksi} ${_waktuRiwayat(item.waktu)}'];
    if (item.matkul.isNotEmpty) bagian.add(item.matkul);
    return bagian.join(' · ');
  }

  Future<void> _pulihkan(_ArsipItem item) async {
    final db = await _db;
    if (item.isCourse) {
      await MataKuliahRepository(db).pulihkan(item.id);
    } else {
      await TugasRepository(db).pulihkan(item.id);
    }
    if (!mounted) return;
    unawaited(_muat());
  }

  Future<void> _hapusArsip(_ArsipItem item) async {
    if (!mounted) return;
    final yakin = await mintaKonfirmasiHapus(
      context,
      nama: item.title,
      pesan: 'Item yang dihapus dari arsip tidak bisa dikembalikan lagi.',
    );
    if (!yakin || !mounted) return;
    final db = await _db;
    try {
      if (item.isCourse) {
        await MataKuliahRepository(db).hapus(item.id);
      } else {
        await TugasRepository(db).hapus(item.id);
      }
      if (!mounted) return;
      unawaited(_muat());
    } on MatkulHasTugasException catch (err) {
      if (!mounted) return;
      PolishedSnackbar.show(
        context,
        title: 'Gagal hapus ${item.title}',
        message: 'Masih ada ${err.jumlah} tugas aktif',
        error: true,
      );
    }
  }

  Future<bool> _geserArsip(DismissDirection arah, _ArsipItem item) async {
    if (arah == DismissDirection.startToEnd) {
      await _pulihkan(item);
      return false;
    }
    await _hapusArsip(item);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.headerEdge,
            AppTokens.spaceS,
            AppTokens.headerEdge,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  BackBtn(onPressed: () => Navigator.of(context).maybePop()),
                  const SizedBox(width: AppTokens.spaceM),
                  Text(
                    'Arsip & Riwayat',
                    style: TextStyle(
                      color: AppTokens.textPrimary(brightness),
                      fontSize: AppTokens.pageTitleFontSize,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.spaceL),
              KeyedSubtree(
                key: TourKeys.archiveSegment,
                child: SegmentedPillTrack(
                  labels: [
                    'Arsip ($_jumlahArsip)',
                    'Riwayat ($_jumlahRiwayat)',
                  ],
                  selectedIndex: _tab.index,
                  onSelected: (i) => setState(() => _tab = _Tab.values[i]),
                ),
              ),
              const SizedBox(height: AppTokens.spaceM),
              Expanded(child: _isi()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _isi() {
    if (_data == null) {
      return const Center(child: AppLoadingIndicator());
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: AppTokens.spaceL),
      children: _tab == _Tab.arsip ? _anakArsip() : _anakRiwayat(),
    );
  }

  List<Widget> _anakArsip() {
    final items = _arsipTerfilter;
    return [
      _barisFilterArsip(),
      const SizedBox(height: AppTokens.spaceM),
      if (items.isEmpty)
        _kosong('Belum ada item di arsip.')
      else
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.spaceS),
            child: SwipeTaskRow(
              dismissKey: ValueKey<String>(
                'arsip-${item.isCourse ? 'm' : 't'}-${item.id}',
              ),
              selesai: true,
              startLabel: 'Pulihkan',
              startIcon: Icons.undo_rounded,
              onConfirm: (arah) => _geserArsip(arah, item),
              child: _ArsipCard(
                item: item,
                subtitle: _subjudulArsip(item),
                onRestore: () => _pulihkan(item),
              ),
            ),
          ),
      const SizedBox(height: AppTokens.spaceS),
      _banner(_bannerArsip),
    ];
  }

  List<Widget> _anakRiwayat() {
    final items = _riwayatTerfilter;
    return [
      _barisFilterRiwayat(),
      const SizedBox(height: AppTokens.spaceM),
      if (items.isEmpty)
        _kosong('Belum ada riwayat aktivitas.')
      else
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.spaceS),
            child: _RiwayatCard(item: item, subtitle: _subjudulRiwayat(item)),
          ),
      const SizedBox(height: AppTokens.spaceS),
      _banner(_bannerRiwayat),
    ];
  }

  Widget _barisFilterArsip() {
    return Wrap(
      spacing: AppTokens.spaceS,
      runSpacing: AppTokens.spaceS,
      children: [
        for (final f in _FilterArsip.values)
          _chip(
            key: Key('arsip-filter-${f.name}'),
            label: '${_labelArsip[f]} (${_jumlahFilterArsip(f)})',
            selected: _filterArsip == f,
            onTap: () => setState(() => _filterArsip = f),
          ),
      ],
    );
  }

  Widget _barisFilterRiwayat() {
    return Wrap(
      spacing: AppTokens.spaceS,
      runSpacing: AppTokens.spaceS,
      children: [
        for (final f in _FilterRiwayat.values)
          _chip(
            key: Key('riwayat-filter-${f.name}'),
            label: '${_labelRiwayat[f]} (${_jumlahFilterRiwayat(f)})',
            selected: _filterRiwayat == f,
            onTap: () => setState(() => _filterRiwayat = f),
          ),
      ],
    );
  }

  int _jumlahFilterArsip(_FilterArsip f) {
    switch (f) {
      case _FilterArsip.semua:
        return _jumlahArsip;
      case _FilterArsip.tugas:
        return _jumlahArsipTugas;
      case _FilterArsip.matkul:
        return _jumlahArsipMatkul;
    }
  }

  int _jumlahFilterRiwayat(_FilterRiwayat f) {
    switch (f) {
      case _FilterRiwayat.semua:
        return _jumlahRiwayat;
      case _FilterRiwayat.selesai:
        return _jumlahSelesai;
      case _FilterRiwayat.dihapus:
        return _jumlahDihapus;
    }
  }

  Widget _chip({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final brightness = Theme.of(context).brightness;
    final tema = Theme.of(context);
    return Theme(
      data: tema.copyWith(
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
      ),
      child: ChoiceChip(
        key: key,
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
        backgroundColor: AppTokens.bannerSurface(brightness),
        selectedColor: AppTokens.restoreFill(brightness),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        chipAnimationStyle: ChipAnimationStyle(
          enableAnimation: AnimationStyle.noAnimation,
          selectAnimation: AnimationStyle.noAnimation,
          avatarDrawerAnimation: AnimationStyle.noAnimation,
          deleteDrawerAnimation: AnimationStyle.noAnimation,
        ),
        labelStyle: TextStyle(
          color: selected
              ? AppTokens.restoreInk(brightness)
              : AppTokens.textSecondary(brightness),
          fontSize: AppTokens.pillTextSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _kosong(String teks) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.spaceL),
      child: Center(
        child: Text(
          teks,
          style: TextStyle(
            color: AppTokens.textSecondary(Theme.of(context).brightness),
          ),
        ),
      ),
    );
  }

  Widget _banner(String teks) {
    final brightness = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.all(AppTokens.spaceM),
      decoration: BoxDecoration(
        color: AppTokens.bannerSurface(brightness),
        borderRadius: BorderRadius.circular(AppTokens.archiveInfoRadius),
      ),
      child: Text(
        teks,
        style: TextStyle(
          color: AppTokens.textSecondary(brightness),
          fontSize: AppTokens.pillTextSize,
          height: 1.4,
        ),
      ),
    );
  }
}

class _ArsipCard extends StatelessWidget {
  const new({
    required this.item,
    required this.subtitle,
    required this.onRestore,
  });

  final _ArsipItem item;
  final String subtitle;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final accent = AppTokens.selectionAccent(brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: item.isCourse
            ? AppTokens.restoreFill(brightness)
            : AppTokens.cardSurface(brightness),
        borderRadius: BorderRadius.circular(AppTokens.archiveCardRadius),
        border: Border.all(
          color: item.isCourse
              ? accent.withValues(alpha: 0.4)
              : AppTokens.selectionIdleBorder(brightness),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceM),
        child: Row(
          children: [
            Container(
              width: AppTokens.archiveIconSize,
              height: AppTokens.archiveIconSize,
              decoration: BoxDecoration(
                color: item.isCourse
                    ? AppTokens.archivedCourseTile(brightness)
                    : AppTokens.archivedTaskTile(brightness),
                borderRadius: BorderRadius.circular(AppTokens.radiusM),
              ),
              child: Center(
                child: StrokeIcon(
                  icon: item.isCourse
                      ? RemindlyGlyph.book
                      : RemindlyGlyph.archive,
                  color: item.isCourse
                      ? AppTokens.restoreInk(brightness)
                      : AppTokens.textSecondary(brightness),
                  size: AppTokens.archiveGlyphSize,
                ),
              ),
            ),
            const SizedBox(width: AppTokens.spaceM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTokens.textPrimary(brightness),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceXS),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTokens.textSecondary(brightness),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.spaceS),
            _RestorePill(
              key: Key(
                'pulihkan-${item.isCourse ? 'matkul' : 'tugas'}-${item.id}',
              ),
              onTap: onRestore,
              isCourse: item.isCourse,
            ),
          ],
        ),
      ),
    );
  }
}

class _RestorePill extends StatelessWidget {
  const new({required this.onTap, required this.isCourse, super.key});

  final VoidCallback onTap;
  final bool isCourse;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final fill = isCourse
        ? AppTokens.actionPillSurface(brightness)
        : AppTokens.restoreFill(brightness);
    final ink = AppTokens.restoreInk(brightness);
    return Semantics(
      button: true,
      label: 'Pulihkan',
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          child: SizedBox(
            height: AppTokens.restorePillHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.restorePillPaddingH,
              ),
              child: Center(
                child: Text(
                  'Pulihkan',
                  style: TextStyle(
                    color: ink,
                    fontSize: AppTokens.pillTextSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RiwayatCard extends StatelessWidget {
  const new({required this.item, required this.subtitle});

  final _RiwayatItem item;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final selesai = item.aksi == 'Selesai';
    final fill = selesai
        ? AppTokens.successFill(brightness)
        : AppTokens.dangerFill(brightness);
    final ink = selesai
        ? AppTokens.successInk(brightness)
        : AppTokens.dangerInk(brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.cardSurface(brightness),
        borderRadius: BorderRadius.circular(AppTokens.archiveCardRadius),
        border: Border.all(color: AppTokens.selectionIdleBorder(brightness)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceM),
        child: Row(
          children: [
            Container(
              width: AppTokens.archiveIconSize,
              height: AppTokens.archiveIconSize,
              decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
              child: Center(
                child: StrokeIcon(
                  icon: selesai ? RemindlyGlyph.check : RemindlyGlyph.trash,
                  color: ink,
                  size: AppTokens.archiveGlyphSize,
                ),
              ),
            ),
            const SizedBox(width: AppTokens.spaceM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTokens.textPrimary(brightness),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceXS),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTokens.textSecondary(brightness),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.spaceS),
            DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.restorePillPaddingH,
                  vertical: AppTokens.spaceXS,
                ),
                child: Text(
                  item.aksi,
                  style: TextStyle(
                    color: ink,
                    fontSize: AppTokens.pillTextSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
