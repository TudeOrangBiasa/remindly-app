import 'dart:async';

import 'package:flutter/material.dart';

import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/notifications/notifikasi_service.dart';
import 'package:remindly_app/onboarding/tour_keys.dart';
import 'package:remindly_app/pages/course_detail_page.dart';
import 'package:remindly_app/pages/task_form_page.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/app_loading_indicator.dart';
import 'package:remindly_app/widgets/floating_dock.dart';
import 'package:remindly_app/widgets/hero_progress_card.dart';
import 'package:remindly_app/widgets/stacked_course_card.dart';
import 'package:remindly_app/widgets/task_card.dart';
import 'package:remindly_app/widgets/theme_toggle.dart';
import 'package:sqflite/sqflite.dart';

const _namaHari = <String>[
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const _namaBulan = <String>[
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

class _MatkulHitung {
  const new({required this.matkul, required this.total, required this.selesai});

  final MataKuliah matkul;
  final int total;
  final int selesai;
}

class _Ringkas {
  const new({
    required this.belum,
    required this.terlambat,
    required this.terdekat,
    required this.selesai,
    required this.total,
    required this.matkul,
    required this.dihitungPada,
  });

  final int belum;
  final int terlambat;
  final List<Tugas> terdekat;
  final int selesai;
  final int total;
  final List<_MatkulHitung> matkul;
  final DateTime dihitungPada;
}

bool _tanggalSama(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class HomePage extends StatefulWidget {
  const new({super.key, this.db, this.onPindahTab});

  final Database? db;
  final ValueChanged<int>? onPindahTab;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Future<Database> _db;
  late Future<_Ringkas> _ringkas;
  bool _muatBerjadwal = false;

  @override
  void initState() {
    super.initState();
    _db = widget.db != null ? Future.value(widget.db) : AppDatabase.open();
    _ringkas = _hitung(DateTime.now());
    unawaited(_jadwalkanUlang());
  }

  Future<void> _jadwalkanUlang() async {
    final db = await _db;
    await NotifikasiService.jadwalkanUlangDariDb(db);
  }

  void _muatUlang() {
    if (!mounted) return;
    setState(() {
      _ringkas = _hitung(DateTime.now());
    });
  }

  Future<_Ringkas> _hitung(DateTime sekarang) async {
    final db = await _db;
    final semua = await TugasRepository(db).daftar(FilterTugas.semua);
    final daftarMatkul = await MataKuliahRepository(db).semua();
    var belum = 0;
    var terlambat = 0;
    var selesai = 0;
    final terdekat = <Tugas>[];
    final totalPerMatkul = <int, int>{};
    final selesaiPerMatkul = <int, int>{};
    for (final t in semua) {
      totalPerMatkul[t.matkulId] = (totalPerMatkul[t.matkulId] ?? 0) + 1;
      if (t.selesai) {
        selesai++;
        selesaiPerMatkul[t.matkulId] = (selesaiPerMatkul[t.matkulId] ?? 0) + 1;
      } else {
        belum++;
        if (terdekat.length < 3) terdekat.add(t);
        if (t.isTerlambat(sekarang)) terlambat++;
      }
    }
    return _Ringkas(
      belum: belum,
      terlambat: terlambat,
      terdekat: terdekat,
      selesai: selesai,
      total: semua.length,
      dihitungPada: sekarang,
      matkul: [
        for (final m in daftarMatkul)
          if (m.id != null)
            _MatkulHitung(
              matkul: m,
              total: totalPerMatkul[m.id] ?? 0,
              selesai: selesaiPerMatkul[m.id] ?? 0,
            ),
      ],
    );
  }

  Future<void> _bukaForm() async {
    final db = await _db;
    if (!mounted) return;
    final simpan = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute<bool>(builder: (_) => TaskFormPage(db: db)));
    if (simpan ?? false) _muatUlang();
  }

  Future<void> _bukaDetail(int id) async {
    final db = await _db;
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CourseDetailPage(courseId: id, db: db),
      ),
    );
    _muatUlang();
  }

  void _bukaMatkul() {
    widget.onPindahTab?.call(2);
  }

  void _lihatSemua() {
    widget.onPindahTab?.call(1);
  }

  MataKuliah? _matkulOf(List<_MatkulHitung> semua, int matkulId) {
    for (final m in semua) {
      if (m.matkul.id == matkulId) return m.matkul;
    }
    return null;
  }

  Future<void> _toggle(Tugas tugas) async {
    final id = tugas.id;
    if (id == null) return;
    final db = await _db;
    if (!mounted) return;
    await TugasRepository(db).toggleSelesai(id);
    unawaited(NotifikasiService.jadwalkanUlangDariDb(db));
    if (!mounted) return;
    _muatUlang();
  }

  String _kepalaTanggal(DateTime d) {
    return '${_namaHari[d.weekday - 1]}, ${d.day} ${_namaBulan[d.month - 1]}'
        ' ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final sekarang = DateTime.now();
    final brightness = Theme.of(context).brightness;
    final jarakDock =
        MediaQuery.viewPaddingOf(context).bottom +
        AppTokens.navHeight +
        AppTokens.spaceXL +
        AppTokens.spaceS;
    return Scaffold(
      extendBody: true,
      backgroundColor: AppTokens.background(brightness),
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<_Ringkas>(
          future: _ringkas,
          builder: (context, snapshot) {
            final data = snapshot.data;
            if (data != null) {
              if (_tanggalSama(data.dihitungPada, sekarang)) {
                _muatBerjadwal = false;
              } else if (!_muatBerjadwal) {
                _muatBerjadwal = true;
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _muatUlang(),
                );
              }
            }
            return ListView(
              padding: EdgeInsets.fromLTRB(
                AppTokens.headerEdge,
                AppTokens.spaceM,
                AppTokens.headerEdge,
                jarakDock,
              ),
              children: [
                _Kepala(
                  tanggal: _kepalaTanggal(sekarang),
                  aktif: data?.belum ?? 0,
                ),
                if (data == null)
                  const Padding(
                    padding: EdgeInsets.all(AppTokens.spaceL),
                    child: Center(child: AppLoadingIndicator()),
                  )
                else ...[
                  const SizedBox(height: AppTokens.spaceM),
                  HeroProgressCard(
                    key: TourKeys.heroCard,
                    belum: data.belum,
                    terlambat: data.terlambat,
                    selesai: data.selesai,
                    total: data.total,
                  ),
                  if (data.matkul.isNotEmpty) ...[
                    const SizedBox(height: AppTokens.spaceL),
                    _JudulSeksi(
                      judul: 'Mata Kuliah',
                      aksi: 'Baru',
                      ikon: Icons.add_rounded,
                      ikonDiDepan: true,
                      onAksi: _bukaMatkul,
                    ),
                    const SizedBox(height: AppTokens.spaceS),
                    _KorselMatkul(
                      matkul: data.matkul,
                      onBuka: _bukaDetail,
                      onTambah: _bukaMatkul,
                    ),
                  ],
                  const SizedBox(height: AppTokens.spaceL),
                  if (data.matkul.isEmpty && data.terdekat.isEmpty)
                    _KotakKosong(onTambah: _bukaForm)
                  else ...[
                    _JudulSeksi(
                      judul: 'Tugas Terdekat',
                      aksi: 'Lihat semua',
                      ikon: Icons.chevron_right_rounded,
                      ikonDiDepan: false,
                      onAksi: _lihatSemua,
                    ),
                    const SizedBox(height: AppTokens.spaceS),
                    if (data.terdekat.isEmpty)
                      _KotakKosong(onTambah: _bukaForm)
                    else
                      for (final t in data.terdekat)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppTokens.spaceS,
                          ),
                          child: Semantics(
                            identifier: 'beranda-${t.id}',
                            container: true,
                            explicitChildNodes: true,
                            child: TaskCard(
                              tugas: t,
                              sekarang: sekarang,
                              matkul: _matkulOf(data.matkul, t.matkulId),
                              showChevron: true,
                              onToggle: () => unawaited(_toggle(t)),
                              onBuka: () => _bukaDetail(t.matkulId),
                            ),
                          ),
                        ),
                  ],
                ],
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(AppTokens.headerEdge, 0, 0, 12),
        child: FloatingDock(
          selectedIndex: 0,
          onSelected: (i) => widget.onPindahTab?.call(i),
          onAdd: _bukaForm,
        ),
      ),
    );
  }
}

class _Kepala extends StatelessWidget {
  const new({required this.tanggal, required this.aktif});

  final String tanggal;
  final int aktif;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Beranda',
                style: TextStyle(
                  color: AppTokens.textPrimary(brightness),
                  fontSize: AppTokens.judulHalaman,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: AppTokens.spaceXS),
              Text(
                '$tanggal · $aktif tugas aktif',
                style: TextStyle(
                  color: AppTokens.textSecondary(brightness),
                  fontSize: AppTokens.segmentFontSize,
                ),
              ),
            ],
          ),
        ),
        const ThemeToggle(),
      ],
    );
  }
}

class _JudulSeksi extends StatelessWidget {
  const new({
    required this.judul,
    required this.aksi,
    required this.ikon,
    required this.ikonDiDepan,
    required this.onAksi,
  });

  final String judul;
  final String aksi;
  final IconData ikon;
  final bool ikonDiDepan;
  final VoidCallback onAksi;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final ikonWidget = Icon(
      ikon,
      size: ikonDiDepan ? 16 : 18,
      color: AppTokens.primaryOrange,
    );
    const teksWidget = TextStyle(
      color: AppTokens.primaryOrange,
      fontSize: AppTokens.teksMeta,
      fontWeight: FontWeight.w600,
    );
    return Row(
      children: [
        Text(
          judul,
          style: TextStyle(
            color: AppTokens.textPrimary(brightness),
            fontSize: AppTokens.judulKartu,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: onAksi,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS),
            child: SizedBox(
              height: AppTokens.touchTarget,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (ikonDiDepan) ...[
                    ikonWidget,
                    const SizedBox(width: AppTokens.ikonLabelGap),
                    Text(aksi, style: teksWidget),
                  ] else ...[
                    Text(aksi, style: teksWidget),
                    const SizedBox(width: AppTokens.ikonLabelGap),
                    ikonWidget,
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _KorselMatkul extends StatelessWidget {
  const new({
    required this.matkul,
    required this.onBuka,
    required this.onTambah,
  });

  final List<_MatkulHitung> matkul;
  final ValueChanged<int> onBuka;
  final VoidCallback onTambah;

  @override
  Widget build(BuildContext context) {
    if (matkul.isEmpty) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      height: AppTokens.courseCardHeight + AppTokens.spaceS,
      child: ListView.separated(
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(vertical: AppTokens.spaceXS),
        scrollDirection: Axis.horizontal,
        itemCount: matkul.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppTokens.spaceS),
        itemBuilder: (context, i) {
          final hitung = matkul[i];
          final m = hitung.matkul;
          final meta = [
            m.dosen,
            m.hari,
          ].where((s) => s.trim().isNotEmpty).join(' · ');
          return StackedCourseCard(
            key: Key('korsel-${m.id}'),
            nama: m.nama,
            meta: meta,
            total: hitung.total,
            selesai: hitung.selesai,
            warna: m.warna,
            lebar: AppTokens.courseCardWidth,
            tinggi: AppTokens.courseCardHeight,
            onTap: m.id == null ? null : () => onBuka(m.id!),
          );
        },
      ),
    );
  }
}

class _KotakKosong extends StatelessWidget {
  const new({required this.onTambah});

  final VoidCallback onTambah;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.all(AppTokens.spaceL),
      decoration: BoxDecoration(
        color: AppTokens.secondary(brightness),
        borderRadius: BorderRadius.circular(AppTokens.radiusHero),
      ),
      child: Column(
        children: [
          Container(
            width: AppTokens.touchTarget,
            height: AppTokens.touchTarget,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppTokens.orangeTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inbox_outlined,
              color: AppTokens.orangeTintText,
            ),
          ),
          const SizedBox(height: AppTokens.spaceM),
          Text(
            'Belum ada tugas',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTokens.textPrimary(brightness),
              fontSize: AppTokens.teksIsi,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTokens.spaceXS),
          Text(
            'Tekan tombol di bawah untuk mulai mencatat deadline kuliahmu.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTokens.textSecondary(brightness),
              fontSize: AppTokens.teksMeta,
            ),
          ),
          const SizedBox(height: AppTokens.spaceM),
          Material(
            color: AppTokens.primaryOrange,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            child: InkWell(
              onTap: onTambah,
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              child: const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppTokens.spaceM,
                  vertical: AppTokens.spaceS,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '+ ',
                      style: TextStyle(
                        color: AppTokens.onPrimary,
                        fontSize: AppTokens.teksMeta,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Tambah',
                      style: TextStyle(
                        color: AppTokens.onPrimary,
                        fontSize: AppTokens.teksMeta,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      ' Tugas',
                      style: TextStyle(
                        color: AppTokens.onPrimary,
                        fontSize: AppTokens.teksMeta,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
