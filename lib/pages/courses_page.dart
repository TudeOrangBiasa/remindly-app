import 'dart:async';

import 'package:flutter/material.dart';
import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/pages/archive_history_page.dart';
import 'package:remindly_app/pages/course_detail_page.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/app_loading_indicator.dart';
import 'package:remindly_app/widgets/choice_pill.dart';
import 'package:remindly_app/widgets/delete_confirm_dialog.dart';
import 'package:remindly_app/widgets/floating_dock.dart';
import 'package:remindly_app/widgets/form_sheet.dart';
import 'package:remindly_app/widgets/header_action_group.dart';
import 'package:remindly_app/widgets/multi_select_action_bar.dart';
import 'package:remindly_app/widgets/multi_select_header.dart';
import 'package:remindly_app/widgets/polished_snackbar.dart';
import 'package:remindly_app/widgets/selection_checkbox.dart';
import 'package:remindly_app/widgets/stacked_course_card.dart';
import 'package:remindly_app/widgets/stroke_icon.dart';
import 'package:remindly_app/widgets/theme_toggle.dart';
import 'package:sqflite/sqflite.dart';

const _hariKuliah = <String>[
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const _warnaUrut = <String>['orange', 'blue', 'green', 'indigo'];

enum _TutupMatkul { simpan, hapus }

class _Ringkasan {
  const new({required this.matkul, required this.total, required this.selesai});

  final MataKuliah matkul;
  final int total;
  final int selesai;
}

class CoursesPage extends StatefulWidget {
  const new({super.key, this.db, this.onPindahTab});

  final Database? db;
  final ValueChanged<int>? onPindahTab;

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  late Future<Database> _db;
  Future<List<_Ringkasan>>? _daftar;
  List<_Ringkasan> _terlihat = const <_Ringkasan>[];
  bool _memilih = false;
  final Set<int> _terpilih = <int>{};
  double _tinggiKepala = 88;

  void _setTinggiKepala(double tinggi) {
    if (!mounted || (tinggi - _tinggiKepala).abs() < 0.5) return;
    setState(() => _tinggiKepala = tinggi);
  }

  @override
  void initState() {
    super.initState();
    _db = widget.db != null ? Future.value(widget.db) : AppDatabase.open();
    unawaited(_muat());
  }

  Future<void> _muat() async {
    final db = await _db;
    if (!mounted) return;
    final data = await _baca(db);
    if (!mounted) return;
    setState(() {
      _daftar = Future<List<_Ringkasan>>.value(data);
      _terlihat = data;
      final ids = data.map((r) => r.matkul.id).whereType<int>().toSet();
      _terpilih.removeWhere((id) => !ids.contains(id));
    });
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
    setState(() {
      _terpilih
        ..clear()
        ..addAll(_terlihat.map((r) => r.matkul.id).whereType<int>());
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
    await MataKuliahRepository(db).arsipkanBatch(ids);
    if (!mounted) return;
    _batalPilih();
    unawaited(_muat());
  }

  Future<void> _hapusTerpilih() async {
    final ids = _terpilih.toList();
    if (ids.isEmpty || !mounted) return;
    final yakin = await mintaKonfirmasiHapus(
      context,
      nama: '${ids.length} mata kuliah',
      pesan: 'Mata kuliah yang dihapus tidak bisa dikembalikan.',
    );
    if (!yakin || !mounted) return;
    final db = await _db;
    if (!mounted) return;
    try {
      await MataKuliahRepository(db).hapusBatch(ids);
    } on MatkulHasTugasException catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Tidak bisa hapus'),
          content: Text(
            'Masih ada ${e.jumlah} tugas aktif pada mata kuliah terpilih.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(),
              child: const Text('Mengerti'),
            ),
          ],
        ),
      );
      return;
    }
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
    if (!mounted) return;
    unawaited(_muat());
  }

  Future<List<_Ringkasan>> _baca(Database db) async {
    final semua = await TugasRepository(db).daftar(FilterTugas.semua);
    final matkul = await MataKuliahRepository(db).semua();
    return [
      for (final m in matkul)
        _Ringkasan(
          matkul: m,
          total: semua.where((t) => t.matkulId == m.id).length,
          selesai: semua.where((t) => t.matkulId == m.id && t.selesai).length,
        ),
    ];
  }

  Future<void> _bukaForm(List<MataKuliah> ada, {MataKuliah? awal}) async {
    final db = await _db;
    if (!mounted) return;
    final hasil = await showModalBottomSheet<_TutupMatkul>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (_) => _FormMatkul(db: db, ada: ada, awal: awal),
    );
    if (!mounted || hasil == null) return;
    if (hasil == _TutupMatkul.hapus && awal != null) {
      await _hapusDariDb(awal);
      return;
    }
    if (hasil == _TutupMatkul.simpan) unawaited(_muat());
  }

  Future<void> _hapus(MataKuliah matkul) async {
    if (!mounted) return;
    final yakin = await mintaKonfirmasiHapus(
      context,
      nama: matkul.nama,
      pesan: 'Mata kuliah yang dihapus tidak bisa dikembalikan.',
    );
    if (!yakin || !mounted) return;
    await _hapusDariDb(matkul);
  }

  Future<void> _hapusDariDb(MataKuliah matkul) async {
    final id = matkul.id;
    if (id == null) return;
    final db = await _db;
    if (!mounted) return;
    try {
      await MataKuliahRepository(db).hapus(id);
    } on MatkulHasTugasException catch (e) {
      if (!mounted) return;
      _tolakHapus(matkul, e.jumlah);
      return;
    }
    unawaited(_muat());
  }

  void _tolakHapus(MataKuliah matkul, int jumlah) {
    final id = matkul.id;
    PolishedSnackbar.show(
      context,
      title: 'Gagal hapus ${matkul.nama}',
      message: 'Masih ada $jumlah tugas aktif',
      actionLabel: 'Lihat',
      onAction: () {
        if (id == null) return;
        unawaited(_bukaDetail(id));
      },
      error: true,
    );
  }

  Future<void> _bukaDetail(int id) async {
    final db = await _db;
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CourseDetailPage(courseId: id, db: db),
      ),
    );
    if (mounted) unawaited(_muat());
  }

  Future<void> _tambahBaru() async {
    final db = await _db;
    if (!mounted) return;
    final ada = await MataKuliahRepository(db).semua();
    if (!mounted) return;
    await _bukaForm(ada);
  }

  @override
  Widget build(BuildContext context) {
    final daftar = _daftar;
    final brightness = Theme.of(context).brightness;
    final jarakDock = _memilih
        ? AppTokens.spaceM
        : MediaQuery.viewPaddingOf(context).bottom +
              AppTokens.navHeight +
              AppTokens.spaceXL +
              AppTokens.spaceS;
    return Scaffold(
      extendBody: true,
      backgroundColor: AppTokens.background(brightness),
      body: SafeArea(
        bottom: _memilih,
        child: FutureBuilder<List<_Ringkasan>>(
          future: daftar,
          builder: (context, snapshot) {
            final data = snapshot.data;
            final kepala = _memilih
                ? MultiSelectHeader(
                    count: _terpilih.length,
                    onSelectAll: _pilihSemua,
                    onCancel: _batalPilih,
                  )
                : _Kepala(
                    jumlah: data?.length ?? 0,
                    onOptions: _mulaiPilih,
                    onHistory: () => unawaited(_bukaArsip()),
                  );
            return Stack(
              children: [
                Positioned.fill(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      AppTokens.headerEdge,
                      _tinggiKepala,
                      AppTokens.headerEdge,
                      jarakDock,
                    ),
                    children: [
                      if (data == null)
                        const Padding(
                          padding: EdgeInsets.all(AppTokens.spaceL),
                          child: Center(child: AppLoadingIndicator()),
                        )
                      else if (data.isEmpty)
                        _Kosong(onTambah: () => unawaited(_tambahBaru()))
                      else if (_memilih)
                        for (var i = 0; i < data.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                SelectionCheckbox(
                                  selected: _terpilih.contains(
                                    data[i].matkul.id,
                                  ),
                                  label: 'Pilih ${data[i].matkul.nama}',
                                ),
                                const SizedBox(width: AppTokens.spaceS),
                                Expanded(
                                  child: _KartuTumpuk(
                                    ringkasan: data[i],
                                    ada: [for (final r in data) r.matkul],
                                    onUbah: _bukaForm,
                                    onHapus: _hapus,
                                    onDetail: _bukaDetail,
                                    onTap: () {
                                      final id = data[i].matkul.id;
                                      if (id != null) _togglePilih(id);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          )
                      else
                        SizedBox(
                          height: (data.length - 1) * 112.0 + 136.0,
                          child: Stack(
                            children: [
                              for (var i = 0; i < data.length; i++)
                                Positioned(
                                  top: i * 112.0,
                                  left: 0,
                                  right: 0,
                                  child: _KartuTumpuk(
                                    ringkasan: data[i],
                                    ada: [for (final r in data) r.matkul],
                                    onUbah: _bukaForm,
                                    onHapus: _hapus,
                                    onDetail: _bukaDetail,
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: ColoredBox(
                    color: AppTokens.background(brightness),
                    child: _PengukurTinggi(
                      onTinggi: _setTinggiKepala,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppTokens.headerEdge,
                          AppTokens.spaceM,
                          AppTokens.headerEdge,
                          AppTokens.headerEdge,
                        ),
                        child: kepala,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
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
                selectedIndex: 2,
                onSelected: (i) => widget.onPindahTab?.call(i),
                onAdd: () => unawaited(_tambahBaru()),
              ),
            ),
    );
  }
}

class _PengukurTinggi extends StatefulWidget {
  const new({required this.onTinggi, required this.child});

  final ValueChanged<double> onTinggi;
  final Widget child;

  @override
  State<_PengukurTinggi> createState() => _PengukurTinggiState();
}

class _PengukurTinggiState extends State<_PengukurTinggi> {
  final GlobalKey _kunci = GlobalKey();

  @override
  void initState() {
    super.initState();
    _jadwal();
  }

  @override
  void didUpdateWidget(covariant _PengukurTinggi oldWidget) {
    super.didUpdateWidget(oldWidget);
    _jadwal();
  }

  void _jadwal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final kotak = _kunci.currentContext?.findRenderObject() as RenderBox?;
      if (kotak == null || !kotak.hasSize) return;
      widget.onTinggi(kotak.size.height);
    });
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _kunci, child: widget.child);
  }
}

class _Kepala extends StatelessWidget {
  const new({
    required this.jumlah,
    required this.onOptions,
    required this.onHistory,
  });

  final int jumlah;
  final VoidCallback onOptions;
  final VoidCallback onHistory;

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
                'Mata Kuliah',
                style: TextStyle(
                  color: AppTokens.textPrimary(brightness),
                  fontSize: AppTokens.judulHalaman,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: AppTokens.spaceXS),
                child: Text(
                  '$jumlah mata kuliah terdaftar',
                  style: TextStyle(
                    color: AppTokens.textSecondary(brightness),
                    fontSize: AppTokens.segmentFontSize,
                  ),
                ),
              ),
            ],
          ),
        ),
        HeaderActionGroup(onOptions: onOptions, onHistory: onHistory),
        const SizedBox(width: AppTokens.headerGap),
        const ThemeToggle(),
      ],
    );
  }
}

class _KartuTumpuk extends StatelessWidget {
  const new({
    required this.ringkasan,
    required this.ada,
    required this.onUbah,
    required this.onHapus,
    required this.onDetail,
    this.onTap,
  });

  final _Ringkasan ringkasan;
  final List<MataKuliah> ada;
  final void Function(List<MataKuliah>, {MataKuliah? awal}) onUbah;
  final ValueChanged<MataKuliah> onHapus;
  final ValueChanged<int> onDetail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final m = ringkasan.matkul;
    final meta = [
      m.dosen,
      m.hari,
    ].where((s) => s.trim().isNotEmpty).join(' · ');
    return Semantics(
      identifier: 'baris-matkul-${m.id}',
      container: true,
      explicitChildNodes: true,
      child: StackedCourseCard(
        key: Key('matkul-${m.id}'),
        nama: m.nama,
        meta: meta,
        total: ringkasan.total,
        selesai: ringkasan.selesai,
        warna: m.warna,
        tinggi: 136,
        stacked: true,
        onTap: onTap ?? (m.id == null ? null : () => onDetail(m.id!)),
        onLongPress: onTap == null ? () => onUbah(ada, awal: m) : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              identifier: 'detail-matkul-${m.id}',
              container: true,
              explicitChildNodes: true,
              child: InkWell(
                onTap: m.id == null ? null : () => onDetail(m.id!),
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceXS),
                  child: StrokeIcon(
                    icon: RemindlyGlyph.arrowUpRight,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppTokens.darkTextSecondary
                        : AppTokens.courseMeta,
                    size: AppTokens.headerIconSize,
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

class _Kosong extends StatelessWidget {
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
            'Belum ada mata kuliah',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTokens.textPrimary(brightness),
              fontSize: AppTokens.judulKartu,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTokens.spaceXS),
          Text(
            'Tekan tombol + untuk menambah.',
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
                child: Text(
                  '+ Tambah Mata Kuliah',
                  style: TextStyle(
                    color: AppTokens.onPrimary,
                    fontSize: AppTokens.teksMeta,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormMatkul extends StatefulWidget {
  const new({required this.db, required this.ada, this.awal});

  final Database db;
  final List<MataKuliah> ada;
  final MataKuliah? awal;

  @override
  State<_FormMatkul> createState() => _FormMatkulState();
}

class _FormMatkulState extends State<_FormMatkul> {
  final _kunci = GlobalKey<FormState>();
  final _namaKey = GlobalKey<FormFieldState<String>>();
  final _nama = TextEditingController();
  final _dosen = TextEditingController();
  String _hari = '';
  String _warna = 'orange';
  bool _menyimpan = false;
  bool _pernahCoba = false;

  bool get _ubah => widget.awal != null;

  @override
  void initState() {
    super.initState();
    final awal = widget.awal;
    if (awal != null) {
      _nama.text = awal.nama;
      _dosen.text = awal.dosen;
      _hari = awal.hari;
      _warna = awal.warna;
    } else if (widget.ada.isNotEmpty) {
      _warna = _warnaUrut[widget.ada.length % _warnaUrut.length];
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _dosen.dispose();
    super.dispose();
  }

  String? _cekNama(String? nilai) {
    final teks = (nilai ?? '').trim();
    if (teks.isEmpty) return 'Nama wajib diisi';
    for (final m in widget.ada) {
      final sama =
          m.id != widget.awal?.id &&
          m.namaTrim.toLowerCase() == teks.toLowerCase();
      if (sama) return 'Mata kuliah "${m.namaTrim}" sudah ada';
    }
    return null;
  }

  Future<void> _simpan() async {
    if (!_kunci.currentState!.validate()) {
      setState(() => _pernahCoba = true);
      return;
    }
    setState(() => _menyimpan = true);
    final repo = MataKuliahRepository(widget.db);
    final awal = widget.awal;
    try {
      if (awal == null) {
        await repo.tambah(
          MataKuliah(
            nama: _nama.text,
            dosen: _dosen.text,
            hari: _hari,
            warna: _warna,
          ),
        );
      } else {
        await repo.ubah(
          MataKuliah(
            id: awal.id,
            nama: _nama.text,
            dosen: _dosen.text,
            hari: _hari,
            warna: _warna,
            isArchived: awal.isArchived,
            archivedAt: awal.archivedAt,
          ),
        );
      }
      if (mounted) Navigator.of(context).pop(_TutupMatkul.simpan);
    } on DatabaseException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan, coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Future<void> _hapus() async {
    final awal = widget.awal;
    if (awal == null) return;
    final yakin = await mintaKonfirmasiHapus(
      context,
      nama: awal.nama,
      pesan: 'Mata kuliah yang dihapus tidak bisa dikembalikan.',
    );
    if (!yakin || !mounted) return;
    Navigator.of(context).pop(_TutupMatkul.hapus);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final salahNama = _namaKey.currentState?.hasError ?? false;
    final mode = _pernahCoba
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled;
    return FormSheet(
      judul: _ubah ? 'Ubah Mata Kuliah' : 'Tambah Mata Kuliah',
      aksi: _aksi(),
      child: Form(
        key: _kunci,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabelBidang('Nama mata kuliah', salah: salahNama),
            Semantics(
              identifier: 'nama-matkul',
              container: true,
              explicitChildNodes: true,
              child: KeyedSubtree(
                key: const Key('nama-matkul'),
                child: TextFormField(
                  key: _namaKey,
                  controller: _nama,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  autovalidateMode: mode,
                  decoration: hiasanBidang(
                    brightness: brightness,
                    petunjuk: 'Nama mata kuliah',
                    salah: salahNama,
                  ),
                  validator: _cekNama,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
            const SizedBox(height: AppTokens.spaceM),
            const LabelBidang('Dosen pengampu (opsional)'),
            Semantics(
              identifier: 'dosen-matkul',
              container: true,
              explicitChildNodes: true,
              child: TextFormField(
                key: const Key('dosen-matkul'),
                controller: _dosen,
                decoration: hiasanBidang(
                  brightness: brightness,
                  petunjuk: 'Nama dosen',
                  salah: false,
                ),
              ),
            ),
            const SizedBox(height: AppTokens.spaceM),
            const LabelBidang('Hari kuliah (opsional)'),
            Wrap(
              spacing: AppTokens.spaceS,
              runSpacing: AppTokens.spaceS,
              children: [
                for (final hari in _hariKuliah)
                  ChoicePill(
                    label: hari,
                    selected: _hari == hari,
                    onTap: () => setState(() {
                      _hari = _hari == hari ? '' : hari;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceM),
            const LabelBidang('Warna kartu'),
            Row(
              children: [
                for (final warna in _warnaUrut) ...[
                  _Swatch(
                    warna: warna,
                    dipilih: _warna == warna,
                    onTap: () => setState(() => _warna = warna),
                  ),
                  const SizedBox(width: AppTokens.spaceS),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _aksi() {
    final simpan = Semantics(
      identifier: 'simpan-matkul',
      container: true,
      explicitChildNodes: true,
      child: FilledButton(
        key: const Key('simpan-matkul'),
        onPressed: _menyimpan ? null : _simpan,
        style: gayaUtama(),
        child: Text(_ubah ? 'Simpan Perubahan' : 'Simpan Mata Kuliah'),
      ),
    );
    if (!_ubah) return simpan;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            identifier: 'hapus-matkul',
            container: true,
            explicitChildNodes: true,
            child: FilledButton(
              onPressed: _menyimpan ? null : _hapus,
              style: gayaHapus(),
              child: const Text('Hapus'),
            ),
          ),
        ),
        const SizedBox(width: AppTokens.spaceS),
        Expanded(child: simpan),
      ],
    );
  }
}

Color _swatchWarna(String warna) {
  if (warna == 'indigo') return AppTokens.pastelIndigo;
  return aksenMatkul(warna);
}

class _Swatch extends StatelessWidget {
  const new({required this.warna, required this.dipilih, required this.onTap});

  final String warna;
  final bool dipilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tinta = _swatchWarna(warna);
    return Semantics(
      button: true,
      selected: dipilih,
      label: warna,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: AppTokens.swatch,
          height: AppTokens.swatch,
          decoration: BoxDecoration(
            color: tinta,
            shape: BoxShape.circle,
            border: dipilih
                ? Border.all(color: AppTokens.lightTextPrimary, width: 2)
                : null,
          ),
        ),
      ),
    );
  }
}
