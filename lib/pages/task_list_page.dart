import 'dart:async';

import 'package:flutter/material.dart';

import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/pages/archive_history_page.dart';
import 'package:remindly_app/pages/task_form_page.dart';
import 'package:remindly_app/theme/theme_mode_scope.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/empty_state.dart';
import 'package:remindly_app/widgets/header_action_group.dart';
import 'package:remindly_app/widgets/multi_select_action_bar.dart';
import 'package:remindly_app/widgets/multi_select_header.dart';
import 'package:remindly_app/widgets/selection_checkbox.dart';
import 'package:remindly_app/widgets/status_badge.dart';
import 'package:sqflite/sqflite.dart';

class TaskListPage extends StatefulWidget {
  const new({super.key, this.db});

  final Database? db;

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  late Future<Database> _db;
  List<Tugas>? _tugas;
  FilterTugas _filter = FilterTugas.semua;
  bool _selecting = false;
  final Set<int> _selected = <int>{};

  static const Map<FilterTugas, String> _labelFilter = <FilterTugas, String>{
    FilterTugas.semua: 'Semua',
    FilterTugas.belumSelesai: 'Belum Selesai',
    FilterTugas.selesai: 'Selesai',
    FilterTugas.terlambat: 'Terlambat',
  };

  @override
  void initState() {
    super.initState();
    _db = widget.db != null ? Future.value(widget.db) : AppDatabase.open();
    unawaited(_muat());
  }

  Future<void> _muat() async {
    final db = await _db;
    final data = await TugasRepository(db).daftar(_filter);
    if (!mounted) return;
    setState(() {
      _tugas = data;
      final ids = data.map((t) => t.id).whereType<int>().toSet();
      _selected.removeWhere((id) => !ids.contains(id));
    });
  }

  Future<void> _bukaForm() async {
    final db = await _db;
    if (!mounted) return;
    final simpan = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute<bool>(builder: (_) => TaskFormPage(db: db)));
    if (simpan == true) unawaited(_muat());
  }

  Future<void> _ubah(Tugas tugas) async {
    final db = await _db;
    if (!mounted) return;
    final simpan = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskFormPage(db: db, awal: tugas),
      ),
    );
    if (simpan == true) unawaited(_muat());
  }

  Future<void> _toggle(Tugas tugas) async {
    final db = await _db;
    if (!mounted) return;
    await TugasRepository(db).toggleSelesai(tugas.id!);
    unawaited(_muat());
  }

  Future<void> _hapus(Tugas tugas) async {
    final db = await _db;
    if (!mounted) return;
    final yakin = await _konfirmasi(
      'Hapus ${tugas.judul}?',
      'Tugas yang dihapus tidak bisa dikembalikan.',
    );
    if (yakin != true || !mounted) return;
    await TugasRepository(db).hapus(tugas.id!);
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

  void _pilihFilter(FilterTugas filter) {
    if (filter == _filter) return;
    setState(() {
      _filter = filter;
      _selected.clear();
    });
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
    final data = _tugas ?? const <Tugas>[];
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
    final yakin = await _konfirmasi(
      'Hapus ${ids.length} tugas?',
      'Tugas yang dihapus tidak bisa dikembalikan.',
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

  Widget _barisFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.spaceM,
        vertical: AppTokens.spaceS,
      ),
      child: Row(
        children: [
          for (final f in FilterTugas.values)
            Padding(
              padding: const EdgeInsets.only(right: AppTokens.spaceS),
              child: ChoiceChip(
                key: Key('filter-${f.name}'),
                label: Text(_labelFilter[f]!),
                selected: _filter == f,
                onSelected: (_) => _pilihFilter(f),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: _selecting ? _judulPilih(context) : const Text('Tugas'),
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
      body: Column(
        children: [
          _barisFilter(),
          Expanded(child: _isi(_tugas)),
        ],
      ),
      floatingActionButton: _selecting
          ? null
          : FloatingActionButton(
              tooltip: 'Tambah tugas',
              onPressed: _bukaForm,
              child: const Icon(Icons.add),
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

  Widget _isi(List<Tugas>? tugas) {
    if (tugas == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (tugas.isEmpty && _filter != FilterTugas.semua) {
      return const Center(child: Text('Tidak ada tugas untuk filter ini.'));
    }
    if (tugas.isEmpty) {
      return EmptyState(
        message: 'Belum ada tugas. Tekan tombol + untuk menambah.',
        onAdd: _bukaForm,
      );
    }
    final sekarang = DateTime.now();
    return ListView.builder(
      padding: _selecting
          ? const EdgeInsets.symmetric(
              horizontal: AppTokens.spaceM,
              vertical: AppTokens.spaceS,
            )
          : EdgeInsets.zero,
      itemCount: tugas.length,
      itemBuilder: (context, i) => _baris(tugas[i], sekarang),
    );
  }

  Widget _baris(Tugas t, DateTime sekarang) {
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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (t.isTerlambat(sekarang)) const StatusBadge.terlambat(),
            if (!t.isTerlambat(sekarang) && t.isHampir(sekarang))
              const StatusBadge.hampir(),
            Semantics(
              identifier: 'hapus-tugas-$id',
              container: true,
              explicitChildNodes: true,
              child: IconButton(
                tooltip: 'Hapus ${t.judul}',
                icon: const Icon(Icons.delete_outlined),
                onPressed: () => _hapus(t),
              ),
            ),
          ],
        ),
        onTap: () => _ubah(t),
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
          trailing: terpilih ? null : _badge(t, sekarang),
          onTap: () => _togglePilih(id),
        ),
      ),
    );
  }

  Widget? _badge(Tugas t, DateTime sekarang) {
    if (t.isTerlambat(sekarang)) return const StatusBadge.terlambat();
    if (t.isHampir(sekarang)) return const StatusBadge.hampir();
    return null;
  }
}
