import 'dart:async';

import 'package:flutter/material.dart';
import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/pages/task_form_page.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/delete_confirm_dialog.dart';
import 'package:remindly_app/widgets/header_action_group.dart';
import 'package:remindly_app/widgets/polished_snackbar.dart';
import 'package:remindly_app/widgets/segmented_pill_track.dart';
import 'package:remindly_app/widgets/status_badge.dart';
import 'package:remindly_app/widgets/task_check.dart';
import 'package:sqflite/sqflite.dart';

class _Daftar {
  const new({required this.tugas, required this.matkul});

  final List<Tugas> tugas;
  final Map<int, MataKuliah> matkul;
}

class TaskListPage extends StatefulWidget {
  const new({super.key, this.db});

  final Database? db;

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
    if (snackbar && hasil != null && hasil.selesai) {
      PolishedSnackbar.show(
        context,
        title: 'Tugas ditandai selesai',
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
      backgroundColor: AppTokens.background(brightness),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Kepala(
              aktif: aktif,
              tampilHitungan: data != null && semua.isEmpty,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceM),
              child: SegmentedPillTrack(
                labels: _labelFilter,
                selectedIndex: _filter.index,
                onSelected: (i) {
                  final filter = FilterTugas.values[i];
                  if (filter == _filter) return;
                  setState(() => _filter = filter);
                },
              ),
            ),
            const SizedBox(height: AppTokens.spaceS),
            Expanded(child: _isi(data, sekarang)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah tugas',
        backgroundColor: AppTokens.primaryOrange,
        foregroundColor: AppTokens.onPrimary,
        onPressed: () => unawaited(_bukaForm()),
        child: const Icon(Icons.add),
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
        AppTokens.spaceM,
        AppTokens.spaceXS,
        AppTokens.spaceM,
        AppTokens.spaceXL * 3,
      ),
      itemCount: terlihat.length,
      itemBuilder: (context, i) {
        final tugas = terlihat[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTokens.spaceS),
          child: Dismissible(
            key: ValueKey<int>(tugas.id ?? i),
            direction: tugas.selesai
                ? DismissDirection.endToStart
                : DismissDirection.horizontal,
            confirmDismiss: (arah) => _konfirmasiGeser(arah, tugas),
            background: const _LatarGeser(
              warna: AppTokens.orangeTint,
              tinta: AppTokens.orangeTintText,
              ikon: Icons.check_circle_outline,
              label: 'Selesai',
              kiri: true,
            ),
            secondaryBackground: const _LatarGeser(
              warna: AppTokens.dangerSoftTint,
              tinta: AppTokens.dangerText,
              ikon: Icons.delete_outline,
              label: 'Hapus',
              kiri: false,
            ),
            child: _KartuTugas(
              tugas: tugas,
              matkul: data.matkul[tugas.matkulId],
              sekarang: sekarang,
              onToggle: () => unawaited(_toggle(tugas)),
              onBuka: () => unawaited(_bukaForm(awal: tugas)),
            ),
          ),
        );
      },
    );
  }
}

class _Kepala extends StatelessWidget {
  const new({required this.aktif, required this.tampilHitungan});

  final int aktif;
  final bool tampilHitungan;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.spaceM,
        AppTokens.spaceS,
        AppTokens.spaceM,
        AppTokens.spaceM,
      ),
      child: Row(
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
          const HeaderTrailing(onOptions: _tanpaAksi, onHistory: _tanpaAksi),
        ],
      ),
    );
  }
}

class _KartuTugas extends StatelessWidget {
  const new({
    required this.tugas,
    required this.sekarang,
    required this.onToggle,
    required this.onBuka,
    this.matkul,
  });

  final Tugas tugas;
  final MataKuliah? matkul;
  final DateTime sekarang;
  final VoidCallback onToggle;
  final VoidCallback onBuka;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final terlambat = tugas.isTerlambat(sekarang);
    final hampir = tugas.isHampir(sekarang);
    final latar = tugas.selesai
        ? AppTokens.secondary(brightness)
        : AppTokens.card(brightness);
    return Material(
      color: latar,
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
                key: Key('tugas-${tugas.id}'),
                onTap: onBuka,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tugas.judul,
                            key: ValueKey<String>('judul-${tugas.id}'),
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
                          _Meta(
                            tugas: tugas,
                            matkul: matkul,
                            sekarang: sekarang,
                            terlambat: terlambat,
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
    );
  }
}

class _Meta extends StatelessWidget {
  const new({
    required this.tugas,
    required this.sekarang,
    required this.terlambat,
    this.matkul,
  });

  final Tugas tugas;
  final MataKuliah? matkul;
  final DateTime sekarang;
  final bool terlambat;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final warnaTanggal = terlambat
        ? AppTokens.dangerRed
        : AppTokens.textSecondary(brightness);
    return Row(
      children: [
        Icon(
          Icons.calendar_today_outlined,
          size: AppTokens.iconMeta,
          color: warnaTanggal,
        ),
        const SizedBox(width: AppTokens.spaceXS),
        Text(
          _tanggalRelatif(tugas.deadline, sekarang),
          style: TextStyle(color: warnaTanggal, fontSize: AppTokens.teksKecil),
        ),
        if (matkul != null) ...[
          const SizedBox(width: AppTokens.spaceS),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.spaceS,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: _latarMatkul(matkul!.warna),
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              ),
              child: Text(
                matkul!.nama,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _teksMatkul(matkul!.warna),
                  fontSize: AppTokens.teksBadge,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ],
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
    return Container(
      alignment: kiri ? Alignment.centerLeft : Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceL),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        boxShadow: const [
          BoxShadow(
            color: AppTokens.glassDropShadow,
            offset: Offset(0, AppTokens.glassShadowY),
            blurRadius: AppTokens.glassShadowBlur,
          ),
        ],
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
        padding: const EdgeInsets.all(AppTokens.spaceM),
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
    );
  }
}

void _tanpaAksi() {}

Color _latarMatkul(String warna) {
  switch (warna) {
    case 'blue':
      return AppTokens.pastelBlue;
    case 'green':
      return AppTokens.pastelGreen;
    case 'indigo':
      return AppTokens.pastelIndigo;
    default:
      return AppTokens.orangeTint;
  }
}

Color _teksMatkul(String warna) {
  switch (warna) {
    case 'blue':
      return AppTokens.infoBlue;
    case 'green':
      return AppTokens.successText;
    case 'indigo':
      return AppTokens.lightTextPrimary;
    default:
      return AppTokens.orangeTintText;
  }
}

String _tanggalRelatif(DateTime batas, DateTime sekarang) {
  final hari = DateTime(sekarang.year, sekarang.month, sekarang.day);
  final jatuh = DateTime(batas.year, batas.month, batas.day);
  final selisih = jatuh.difference(hari).inDays;
  if (selisih == 0) return 'Hari ini';
  if (selisih == 1) return 'Besok';
  if (selisih == -1) return 'Kemarin';
  if (selisih > 1) return '$selisih hari lagi';
  return '${-selisih} hari lalu';
}
