import 'dart:async';

import 'package:flutter/material.dart';
import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/pages/archive_history_page.dart';
import 'package:remindly_app/theme/theme_mode_scope.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/empty_state.dart';
import 'package:remindly_app/widgets/header_action_group.dart';
import 'package:remindly_app/widgets/multi_select_action_bar.dart';
import 'package:remindly_app/widgets/multi_select_header.dart';
import 'package:remindly_app/widgets/selection_checkbox.dart';
import 'package:sqflite/sqflite.dart';

class CoursesPage extends StatefulWidget {
  const new({super.key, this.db});

  final Database? db;

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  late Future<Database> _db;
  List<MataKuliah>? _daftar;
  bool _selecting = false;
  final Set<int> _selected = <int>{};

  @override
  void initState() {
    super.initState();
    _db = widget.db != null ? Future.value(widget.db) : AppDatabase.open();
    unawaited(_muat());
  }

  Future<void> _muat() async {
    final db = await _db;
    final data = await MataKuliahRepository(db).semua();
    if (!mounted) return;
    setState(() {
      _daftar = data;
      final ids = data.map((m) => m.id).whereType<int>().toSet();
      _selected.removeWhere((id) => !ids.contains(id));
    });
  }

  Future<void> _bukaForm(List<MataKuliah> ada, {MataKuliah? awal}) async {
    final db = await _db;
    if (!mounted) return;
    final nama = TextEditingController(text: awal?.nama ?? '');
    final dosen = TextEditingController(text: awal?.dosen ?? '');
    final hari = TextEditingController(text: awal?.hari ?? '');
    final kunci = GlobalKey<FormState>();
    final simpan = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(awal == null ? 'Mata kuliah baru' : 'Ubah mata kuliah'),
        content: Form(
          key: kunci,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nama,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (nilai) {
                  final teks = (nilai ?? '').trim();
                  if (teks.isEmpty) return 'Nama wajib diisi';
                  final dobel = ada.any(
                    (m) =>
                        m.id != awal?.id &&
                        m.namaTrim.toLowerCase() == teks.toLowerCase(),
                  );
                  if (dobel) return 'Nama sudah ada';
                  return null;
                },
              ),
              TextFormField(
                controller: dosen,
                decoration: const InputDecoration(labelText: 'Dosen'),
              ),
              TextFormField(
                controller: hari,
                decoration: const InputDecoration(labelText: 'Hari'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              if (kunci.currentState!.validate()) {
                final repo = MataKuliahRepository(db);
                if (awal == null) {
                  await repo.tambah(
                    MataKuliah(
                      nama: nama.text,
                      dosen: dosen.text,
                      hari: hari.text,
                    ),
                  );
                } else {
                  await repo.ubah(
                    MataKuliah(
                      id: awal.id,
                      nama: nama.text,
                      dosen: dosen.text,
                      hari: hari.text,
                    ),
                  );
                }
                if (dialog.mounted) Navigator.of(dialog).pop(true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (simpan == true) unawaited(_muat());
  }

  Future<void> _hapus(MataKuliah matkul) async {
    final db = await _db;
    if (!mounted) return;
    final yakin = await _konfirmasi(
      'Hapus ${matkul.nama}?',
      'Mata kuliah yang masih punya tugas tidak bisa dihapus.',
    );
    if (yakin != true || !mounted) return;
    try {
      await MataKuliahRepository(db).hapus(matkul.id!);
    } on MatkulHasTugasException catch (e) {
      if (!mounted) return;
      _pesan('Tidak bisa hapus: masih ada ${e.jumlah} tugas di ${matkul.nama}');
      return;
    }
    unawaited(_muat());
  }

  Future<bool?> _konfirmasi(String judul, String isi) {
    return showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _tambahBaru() async {
    final db = await _db;
    if (!mounted) return;
    unawaited(MataKuliahRepository(db).semua().then(_bukaForm));
  }

  void _mulaiPilih() {
    setState(() {
      _selecting = true;
      _selected.clear();
    });
  }

  void _batalPilih() {
    setState(() {
      _selecting = false;
      _selected.clear();
    });
  }

  void _pilihSemua() {
    final data = _daftar ?? const <MataKuliah>[];
    setState(() {
      _selected
        ..clear()
        ..addAll(data.map((m) => m.id).whereType<int>());
    });
  }

  void _togglePilih(int id) {
    setState(() {
      if (!_selected.add(id)) _selected.remove(id);
    });
  }

  Future<void> _arsipkan() async {
    final ids = _selected.toList();
    if (ids.isEmpty) return;
    final db = await _db;
    await MataKuliahRepository(db).arsipkanBatch(ids);
    if (!mounted) return;
    _batalPilih();
    unawaited(_muat());
  }

  Future<void> _hapusTerpilih() async {
    final ids = _selected.toList();
    if (ids.isEmpty) return;
    final yakin = await _konfirmasi(
      'Hapus ${ids.length} mata kuliah?',
      'Mata kuliah yang masih punya tugas aktif tidak bisa dihapus.',
    );
    if (yakin != true || !mounted) return;
    final db = await _db;
    try {
      await MataKuliahRepository(db).hapusBatch(ids);
    } on MatkulHasTugasException catch (e) {
      if (!mounted) return;
      _pesan('Tidak bisa hapus: masih ada ${e.jumlah} tugas aktif.');
      unawaited(_muat());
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: _selecting ? _judulPilih(context) : const Text('Mata Kuliah'),
        actions: _selecting
            ? [
                MultiSelectHeaderActions(
                  onSelectAll: _pilihSemua,
                  onCancel: _batalPilih,
                ),
              ]
            : [
                HeaderActionGroup(
                  onOptions: _mulaiPilih,
                  onHistory: _bukaArsip,
                ),
                const ThemeModeButton(),
              ],
      ),
      body: _isi(_daftar),
      floatingActionButton: _selecting
          ? null
          : Semantics(
              identifier: 'tambah-matkul',
              container: true,
              explicitChildNodes: true,
              child: FloatingActionButton(
                tooltip: 'Tambah mata kuliah',
                onPressed: _tambahBaru,
                child: const Icon(Icons.add),
              ),
            ),
      bottomNavigationBar: _selecting
          ? MultiSelectActionBar(
              selectedCount: _selected.length,
              onArchive: _arsipkan,
              onDelete: _hapusTerpilih,
            )
          : null,
    );
  }

  Widget _judulPilih(BuildContext context) {
    return Text(
      '${_selected.length} Dipilih',
      style: TextStyle(
        fontSize: AppTokens.multiHeaderFontSize,
        fontWeight: FontWeight.w700,
        color: AppTokens.textPrimary(Theme.of(context).brightness),
      ),
    );
  }

  Widget _isi(List<MataKuliah>? data) {
    if (data == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (data.isEmpty) {
      return EmptyState(
        message: 'Belum ada mata kuliah. Tekan tombol + untuk menambah.',
        onAdd: () => _bukaForm(data),
      );
    }
    return ListView(
      padding: _selecting
          ? const EdgeInsets.symmetric(
              horizontal: AppTokens.spaceM,
              vertical: AppTokens.spaceS,
            )
          : EdgeInsets.zero,
      children: [for (final m in data) _baris(m, data)],
    );
  }

  Widget _baris(MataKuliah m, List<MataKuliah> ada) {
    final id = m.id!;
    final subjudul = [
      m.dosen,
      m.hari,
    ].where((s) => s.trim().isNotEmpty).join(' · ');
    if (!_selecting) {
      return Semantics(
        identifier: 'baris-matkul-$id',
        container: true,
        explicitChildNodes: true,
        child: ListTile(
          key: Key('matkul-$id'),
          title: Text(m.nama),
          subtitle: Text(subjudul),
          onTap: () => _bukaForm(ada, awal: m),
          trailing: Semantics(
            identifier: 'hapus-matkul-$id',
            container: true,
            explicitChildNodes: true,
            child: IconButton(
              tooltip: 'Hapus ${m.nama}',
              icon: const Icon(Icons.delete_outlined),
              onPressed: () => _hapus(m),
            ),
          ),
        ),
      );
    }
    final terpilih = _selected.contains(id);
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.spaceS),
      child: Material(
        key: Key('matkul-$id'),
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _togglePilih(id),
          borderRadius: BorderRadius.circular(AppTokens.archiveCardRadius),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: terpilih
                  ? AppTokens.selectionFill(brightness)
                  : AppTokens.cardSurface(brightness),
              borderRadius: BorderRadius.circular(AppTokens.archiveCardRadius),
              border: Border.all(
                color: terpilih
                    ? AppTokens.selectionAccent(brightness)
                    : AppTokens.selectionIdleBorder(brightness),
                width: terpilih
                    ? AppTokens.selectionBorderWidth
                    : AppTokens.cardBorderWidth,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.spaceM),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.nama,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (subjudul.isNotEmpty) ...[
                          const SizedBox(height: AppTokens.spaceXS),
                          Text(
                            subjudul,
                            style: TextStyle(
                              color: AppTokens.textSecondary(brightness),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTokens.spaceS),
                  SelectionCheckbox(
                    selected: terpilih,
                    label: 'Pilih ${m.nama}',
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
