import 'dart:async';

import 'package:flutter/material.dart';
import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/pages/course_detail_page.dart';
import 'package:remindly_app/theme/theme_mode_scope.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/choice_pill.dart';
import 'package:remindly_app/widgets/delete_confirm_dialog.dart';
import 'package:remindly_app/widgets/empty_state.dart';
import 'package:remindly_app/widgets/form_sheet.dart';
import 'package:remindly_app/widgets/polished_snackbar.dart';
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

class CoursesPage extends StatefulWidget {
  const new({super.key, this.db});

  final Database? db;

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  late Future<Database> _db;
  Future<List<MataKuliah>>? _daftar;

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
      _daftar = MataKuliahRepository(db).semua();
    });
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
        title: const Text('Mata Kuliah'),
        actions: const [ThemeModeButton()],
      ),
      body: daftar == null
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<MataKuliah>>(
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
                    onAdd: () => unawaited(_bukaForm(data)),
                  );
                }
                return ListView(
                  children: [
                    for (final m in data)
                      Semantics(
                        identifier: 'baris-matkul-${m.id}',
                        container: true,
                        explicitChildNodes: true,
                        child: ListTile(
                          key: Key('matkul-${m.id}'),
                          title: Text(m.nama),
                          subtitle: Text(
                            [
                              m.dosen,
                              m.hari,
                            ].where((s) => s.trim().isNotEmpty).join(' · '),
                          ),
                          onTap: () => unawaited(_bukaForm(data, awal: m)),
                          trailing: Semantics(
                            identifier: 'hapus-matkul-${m.id}',
                            container: true,
                            explicitChildNodes: true,
                            child: IconButton(
                              tooltip: 'Hapus ${m.nama}',
                              icon: const Icon(Icons.delete_outlined),
                              onPressed: () => unawaited(_hapus(m)),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
      floatingActionButton: Semantics(
        identifier: 'tambah-matkul',
        container: true,
        explicitChildNodes: true,
        child: FloatingActionButton(
          tooltip: 'Tambah mata kuliah',
          onPressed: () => unawaited(_tambahBaru()),
          child: const Icon(Icons.add),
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
            KeyedSubtree(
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
            const SizedBox(height: AppTokens.spaceM),
            const LabelBidang('Dosen pengampu (opsional)'),
            TextFormField(
              key: const Key('dosen-matkul'),
              controller: _dosen,
              decoration: hiasanBidang(
                brightness: brightness,
                petunjuk: 'Nama dosen',
                salah: false,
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
    final simpan = FilledButton(
      key: const Key('simpan-matkul'),
      onPressed: _menyimpan ? null : _simpan,
      style: gayaUtama(),
      child: Text(_ubah ? 'Simpan Perubahan' : 'Simpan Mata Kuliah'),
    );
    if (!_ubah) return simpan;
    return Row(
      children: [
        Expanded(
          child: FilledButton(
            onPressed: _menyimpan ? null : _hapus,
            style: gayaHapus(),
            child: const Text('Hapus'),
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
