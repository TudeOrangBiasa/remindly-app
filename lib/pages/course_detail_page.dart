import 'dart:async';

import 'package:flutter/material.dart';
import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/pages/archive_history_page.dart';
import 'package:remindly_app/theme/theme_mode_scope.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/empty_state.dart';
import 'package:remindly_app/widgets/header_action_group.dart';
import 'package:remindly_app/widgets/multi_select_action_bar.dart';
import 'package:remindly_app/widgets/multi_select_header.dart';
import 'package:remindly_app/widgets/selection_checkbox.dart';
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
  _Detail? _detail;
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
    final matkul = await MataKuliahRepository(db).perId(widget.courseId);
    final tugas = await TugasRepository(db).daftarPerMatkul(widget.courseId);
    if (!mounted) return;
    setState(() {
      _detail = _Detail(
        matkul: matkul ?? const MataKuliah(nama: 'Mata kuliah'),
        tugas: tugas,
      );
      final ids = tugas.map((t) => t.id).whereType<int>().toSet();
      _selected.removeWhere((id) => !ids.contains(id));
    });
  }

  Future<void> _toggle(Tugas tugas) async {
    final db = await _db;
    if (!mounted) return;
    await TugasRepository(db).toggleSelesai(tugas.id!);
    unawaited(_muat());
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
    final data = _detail?.tugas ?? const <Tugas>[];
    setState(() {
      _selected
        ..clear()
        ..addAll(data.map((t) => t.id).whereType<int>());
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
    await TugasRepository(db).arsipkanBatch(ids);
    if (!mounted) return;
    _batalPilih();
    unawaited(_muat());
  }

  Future<void> _hapusTerpilih() async {
    final ids = _selected.toList();
    if (ids.isEmpty) return;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Hapus ${ids.length} tugas?'),
        content: const Text('Tugas yang dihapus tidak bisa dikembalikan.'),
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
    if (yakin != true || !mounted) return;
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

  String _tampil(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !_selecting,
        title: _selecting
            ? _judulPilih(context)
            : const Text('Detail Mata Kuliah'),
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
      body: _isi(_detail),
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

  Widget _isi(_Detail? data) {
    if (data == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final selesai = data.tugas.where((t) => t.selesai).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTokens.spaceM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.matkul.nama,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text('$selesai dari ${data.tugas.length} tugas selesai'),
            ],
          ),
        ),
        Expanded(
          child: data.tugas.isEmpty
              ? const EmptyState(message: _kosong, onAdd: _tidakAda)
              : ListView.builder(
                  padding: _selecting
                      ? const EdgeInsets.symmetric(
                          horizontal: AppTokens.spaceM,
                          vertical: AppTokens.spaceS,
                        )
                      : EdgeInsets.zero,
                  itemCount: data.tugas.length,
                  itemBuilder: (context, i) => _baris(data.tugas[i]),
                ),
        ),
      ],
    );
  }

  Widget _baris(Tugas t) {
    final id = t.id!;
    if (!_selecting) {
      return ListTile(
        key: Key('tugas-$id'),
        leading: Checkbox(
          semanticLabel: 'Selesai ${t.judul}',
          value: t.selesai,
          onChanged: (_) => _toggle(t),
        ),
        title: Text(t.judul),
        subtitle: Text(_tampil(t.deadline)),
      );
    }
    final terpilih = _selected.contains(id);
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.spaceS),
      child: Material(
        color: terpilih
            ? AppTokens.selectionFill(brightness)
            : Theme.of(context).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.archiveCardRadius),
          side: BorderSide(
            color: terpilih
                ? AppTokens.selectionAccent(brightness)
                : AppTokens.selectionIdleBorder(brightness),
            width: terpilih
                ? AppTokens.selectionBorderWidth
                : AppTokens.cardBorderWidth,
          ),
        ),
        child: ListTile(
          key: Key('tugas-$id'),
          leading: SelectionCheckbox(
            selected: terpilih,
            label: 'Pilih ${t.judul}',
          ),
          title: Text(t.judul),
          subtitle: Text(_tampil(t.deadline)),
          onTap: () => _togglePilih(id),
        ),
      ),
    );
  }
}
