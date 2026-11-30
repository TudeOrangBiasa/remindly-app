import 'dart:async';

import 'package:flutter/material.dart';
import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/pages/archive_history_page.dart';
import 'package:remindly_app/pages/course_detail_page.dart';
import 'package:remindly_app/theme/theme_mode_scope.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/choice_pill.dart';
import 'package:remindly_app/widgets/delete_confirm_dialog.dart';
import 'package:remindly_app/widgets/empty_state.dart';
import 'package:remindly_app/widgets/form_sheet.dart';
import 'package:remindly_app/widgets/header_action_group.dart';
import 'package:remindly_app/widgets/multi_select_action_bar.dart';
import 'package:remindly_app/widgets/multi_select_header.dart';
import 'package:remindly_app/widgets/polished_snackbar.dart';
import 'package:remindly_app/widgets/selection_checkbox.dart';
import 'package:remindly_app/widgets/stacked_course_card.dart';
import 'package:remindly_app/widgets/stroke_icon.dart';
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

class _Ringkasan {
  const new({required this.matkul, required this.total, required this.selesai});

  final MataKuliah matkul;
  final int total;
  final int selesai;
}

enum _TutupMatkul { simpan, hapus }

class CoursesPage extends StatefulWidget {
  const new({super.key, this.db});

  final Database? db;

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  late Future<Database> _db;
  Future<List<_Ringkasan>>? _daftar;
  List<_Ringkasan> _terlihat = const <_Ringkasan>[];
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
      pesan: 'Mata kuliah yang masih punya tugas aktif tidak bisa dihapus.',
    );
    if (!yakin || !mounted) return;
    final db = await _db;
    try {
      await MataKuliahRepository(db).hapusBatch(ids);
    } on MatkulHasTugasException catch (e) {
      if (!mounted) return;
      PolishedSnackbar.show(
        context,
        title: 'Tidak bisa hapus',
        message: 'Masih ada ${e.jumlah} tugas aktif.',
        error: true,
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
    if (mounted) unawaited(_muat());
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
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: _memilih ? false : null,
        titleSpacing: _memilih ? AppTokens.spaceM : null,
        title: _memilih
            ? MultiSelectHeader(
                count: _terpilih.length,
                onSelectAll: _pilihSemua,
                onCancel: _batalPilih,
              )
            : const Text('Mata Kuliah'),
        actions: _memilih
            ? null
            : [
                HeaderActionGroup(
                  onOptions: _mulaiPilih,
                  onHistory: () => unawaited(_bukaArsip()),
                ),
                const ThemeModeButton(),
              ],
      ),
      body: daftar == null
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<_Ringkasan>>(
              future: daftar,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final data = snapshot.data!;
                if (data.isEmpty) {
                  return EmptyState(
                    message:
                        'Belum ada mata kuliah. Tekan tombol + untuk menambah.',
                    onAdd: () => unawaited(_bukaForm(const <MataKuliah>[])),
                  );
                }
                final ada = [for (final r in data) r.matkul];
                if (_memilih) {
                  return ListView(
                    padding: const EdgeInsets.all(AppTokens.spaceM),
                    children: [
                      for (var i = 0; i < data.length; i++)
                        Transform.translate(
                          offset: Offset(
                            0,
                            i == 0 ? 0 : -AppTokens.stackedOverlap,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SelectionCheckbox(
                                selected: _terpilih.contains(data[i].matkul.id),
                                label: 'Pilih ${data[i].matkul.nama}',
                              ),
                              const SizedBox(width: AppTokens.spaceS),
                              Expanded(
                                child: _KartuTumpuk(
                                  ringkasan: data[i],
                                  onTap: () => _togglePilih(data[i].matkul.id!),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                }
                return ListView(
                  padding: const EdgeInsets.all(AppTokens.spaceM),
                  children: [
                    for (var i = 0; i < data.length; i++)
                      Transform.translate(
                        offset: Offset(
                          0,
                          i == 0 ? 0 : -AppTokens.stackedOverlap,
                        ),
                        child: _KartuTumpuk(
                          ringkasan: data[i],
                          ada: ada,
                          onTap: () =>
                              unawaited(_bukaForm(ada, awal: data[i].matkul)),
                          onDetail: _bukaDetail,
                        ),
                      ),
                  ],
                );
              },
            ),
      floatingActionButton: _memilih
          ? null
          : Semantics(
              identifier: 'tambah-matkul',
              container: true,
              explicitChildNodes: true,
              child: FloatingActionButton(
                tooltip: 'Tambah mata kuliah',
                onPressed: () => unawaited(_tambahBaru()),
                child: const Icon(Icons.add),
              ),
            ),
      bottomNavigationBar: _memilih
          ? MultiSelectActionBar(
              selectedCount: _terpilih.length,
              onArchive: () => unawaited(_arsipkan()),
              onDelete: () => unawaited(_hapusTerpilih()),
            )
          : null,
    );
  }
}

class _KartuTumpuk extends StatelessWidget {
  const new({
    required this.ringkasan,
    this.ada = const <MataKuliah>[],
    this.onTap,
    this.onDetail,
  });

  final _Ringkasan ringkasan;
  final List<MataKuliah> ada;
  final VoidCallback? onTap;
  final ValueChanged<int>? onDetail;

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
        onTap: onTap,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onDetail != null)
              Semantics(
                identifier: 'detail-matkul-${m.id}',
                container: true,
                explicitChildNodes: true,
                child: InkWell(
                  onTap: m.id == null ? null : () => onDetail!(m.id!),
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  child: const Padding(
                    padding: EdgeInsets.all(AppTokens.spaceXS),
                    child: StrokeIcon(
                      icon: RemindlyGlyph.arrowUpRight,
                      color: AppTokens.courseMeta,
                      size: AppTokens.headerIconSize,
                    ),
                  ),
                ),
              )
            else
              const StrokeIcon(
                icon: RemindlyGlyph.arrowUpRight,
                color: AppTokens.courseMeta,
                size: AppTokens.headerIconSize,
              ),
          ],
        ),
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
  switch (warna) {
    case 'blue':
      return AppTokens.infoBlue;
    case 'green':
      return AppTokens.successGreen;
    case 'indigo':
      return AppTokens.pastelIndigo;
    default:
      return AppTokens.primaryOrange;
  }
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
        key: Key('warna-$warna'),
        onTap: onTap,
        child: Container(
          width: AppTokens.swatch + AppTokens.spaceS,
          height: AppTokens.swatch + AppTokens.spaceS,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: dipilih ? tinta : Colors.transparent,
              width: 2,
            ),
          ),
          child: Container(
            width: AppTokens.swatch,
            height: AppTokens.swatch,
            decoration: BoxDecoration(shape: BoxShape.circle, color: tinta),
          ),
        ),
      ),
    );
  }
}
