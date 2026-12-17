import 'package:flutter/material.dart';

import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/choice_pill.dart';
import 'package:remindly_app/widgets/delete_confirm_dialog.dart';
import 'package:remindly_app/widgets/form_sheet.dart';
import 'package:remindly_app/widgets/stacked_course_card.dart';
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

enum TutupMatkul { simpan, hapus }

class CourseFormSheet extends StatefulWidget {
  const new({required this.db, required this.ada, this.awal, super.key});

  final Database db;
  final List<MataKuliah> ada;
  final MataKuliah? awal;

  @override
  State<CourseFormSheet> createState() => _CourseFormSheetState();
}

class _CourseFormSheetState extends State<CourseFormSheet> {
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
      if (mounted) Navigator.of(context).pop(TutupMatkul.simpan);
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
    Navigator.of(context).pop(TutupMatkul.hapus);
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
