import 'dart:async';

import 'package:flutter/material.dart';

import 'package:remindly_app/database/app_database.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/notifications/notifikasi_service.dart';
import 'package:remindly_app/onboarding/onboarding_store.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/choice_pill.dart';
import 'package:remindly_app/widgets/form_sheet.dart';
import 'package:remindly_app/widgets/segmented_pill_track.dart';
import 'package:sqflite/sqflite.dart';

const _hariPilihan = <String>['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat'];

const _bulanPendek = <String>[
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

class OnboardingPage extends StatefulWidget {
  const new({required this.onSelesai, this.db, super.key});

  final Database? db;
  final VoidCallback onSelesai;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _page = PageController();
  final _formMatkul = GlobalKey<FormState>();
  final _formTugas = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _judul = TextEditingController();

  late final Future<Database> _db;
  int _langkah = 0;
  int? _matkulId;
  String _hari = '';
  int _pilihanDeadline = 1;
  late DateTime _deadline;
  Prioritas _prioritas = Prioritas.sedang;
  bool _memproses = false;

  static DateTime _hariSaja(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    _db = widget.db != null ? Future.value(widget.db) : AppDatabase.open();
    _deadline = _hariSaja(DateTime.now().add(const Duration(days: 1)));
  }

  @override
  void dispose() {
    _page.dispose();
    _nama.dispose();
    _judul.dispose();
    super.dispose();
  }

  void _ke(int langkah) {
    FocusScope.of(context).unfocus();
    _page.animateToPage(
      langkah,
      duration: AppTokens.motionMedium,
      curve: Curves.easeOutCubic,
    );
  }

  void _gagalSimpan() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gagal menyimpan, coba lagi.')),
    );
  }

  Future<void> _lanjutMatkul() async {
    if (_memproses || !_formMatkul.currentState!.validate()) return;
    setState(() => _memproses = true);
    try {
      final db = await _db;
      final id = await MataKuliahRepository(db)
          .tambah(MataKuliah(nama: _nama.text.trim(), hari: _hari));
      if (!mounted) return;
      setState(() => _matkulId = id);
      _ke(1);
    } on Object catch (_) {
      if (mounted) _gagalSimpan();
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
  }

  Future<void> _lanjutTugas() async {
    final matkulId = _matkulId;
    if (_memproses || matkulId == null) return;
    if (!_formTugas.currentState!.validate()) return;
    setState(() => _memproses = true);
    try {
      final db = await _db;
      await TugasRepository(db).tambah(
        Tugas(
          matkulId: matkulId,
          judul: _judul.text,
          deadline: _deadline,
          prioritas: _prioritas,
        ),
      );
      unawaited(NotifikasiService.jadwalkanUlangDariDb(db));
      if (!mounted) return;
      _ke(2);
    } on Object catch (_) {
      if (mounted) _gagalSimpan();
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
  }

  Future<void> _pilihDeadline(int i) async {
    if (i != 2) {
      final offset = i == 0 ? 0 : 1;
      setState(() {
        _pilihanDeadline = i;
        _deadline = _hariSaja(DateTime.now().add(Duration(days: offset)));
      });
      return;
    }
    final awal = _hariSaja(DateTime.now());
    final pilih = await showDatePicker(
      context: context,
      initialDate: _deadline.isBefore(awal) ? awal : _deadline,
      firstDate: awal,
      lastDate: awal.add(const Duration(days: 365)),
    );
    if (pilih == null || !mounted) return;
    setState(() {
      _deadline = _hariSaja(pilih);
      _pilihanDeadline = 2;
    });
  }

  Future<void> _selesai({required bool izinkan}) async {
    if (_memproses) return;
    setState(() => _memproses = true);
    if (izinkan) unawaited(NotifikasiService.mintaIzinNotifikasi());
    unawaited(OnboardingStore.saveSelesai());
    if (!mounted) return;
    widget.onSelesai();
  }

  String _labelTanggal() {
    if (_pilihanDeadline != 2) return 'Tanggal';
    return '${_deadline.day} ${_bulanPendek[_deadline.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      backgroundColor: AppTokens.background(brightness),
      body: SafeArea(
        child: Semantics(
          identifier: 'halaman-onboarding',
          container: true,
          explicitChildNodes: true,
          child: PageView(
            controller: _page,
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: (i) => setState(() => _langkah = i),
            children: [
              _langkahMatkul(brightness),
              _langkahTugas(brightness),
              _langkahIzin(brightness),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kepala(Brightness brightness) {
    return Row(
      children: [
        SizedBox(
          width: 96,
          child: _langkah > 0
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AppTokens.textSecondary(brightness),
                      minimumSize: const Size(
                        AppTokens.touchTarget,
                        AppTokens.touchTarget,
                      ),
                    ),
                    onPressed: () => _ke(_langkah - 1),
                    child: const Text('Kembali', softWrap: false),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Expanded(
          child: Semantics(
            label: 'Langkah ${_langkah + 1} dari 3',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  AnimatedContainer(
                    duration: AppTokens.motionFast,
                    width: i == _langkah ? 22 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppTokens.ikonLabelGap,
                    ),
                    decoration: BoxDecoration(
                      color: i == _langkah
                          ? AppTokens.primaryOrange
                          : AppTokens.selectionTrack,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: 96,
          child: _langkah < 2
              ? Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AppTokens.textSecondary(brightness),
                      minimumSize: const Size(
                        AppTokens.touchTarget,
                        AppTokens.touchTarget,
                      ),
                    ),
                    onPressed: () => unawaited(_selesai(izinkan: false)),
                    child: const Text('Lewati'),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _bingkai({
    required Brightness brightness,
    required Widget isi,
    required Widget tombol,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.headerEdge,
        AppTokens.spaceS,
        AppTokens.headerEdge,
        AppTokens.spaceM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _kepala(brightness),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [isi],
              ),
            ),
          ),
          tombol,
        ],
      ),
    );
  }

  Widget _judulSub(String judul, String sub, Brightness brightness) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppTokens.spaceL),
        Text(
          judul,
          style: TextStyle(
            color: AppTokens.textPrimary(brightness),
            fontSize: AppTokens.judulHalaman,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
        const SizedBox(height: AppTokens.spaceS),
        Text(
          sub,
          style: TextStyle(
            color: AppTokens.textSecondary(brightness),
            fontSize: AppTokens.teksMeta,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _label(String teks, Brightness brightness) {
    return Text(
      teks,
      style: TextStyle(
        color: AppTokens.textSecondary(brightness),
        fontSize: AppTokens.teksMeta,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _langkahMatkul(Brightness brightness) {
    return _bingkai(
      brightness: brightness,
      isi: Form(
        key: _formMatkul,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _judulSub(
              'Mulai dari mata kuliahmu',
              'Satu mata kuliah dulu. Sisanya bisa ditambah '
                  'kapan saja dari tab Mata Kuliah.',
              brightness,
            ),
            const SizedBox(height: AppTokens.spaceL),
            TextFormField(
              controller: _nama,
              style: TextStyle(
                color: AppTokens.textPrimary(brightness),
                fontSize: AppTokens.teksIsi,
              ),
              decoration: hiasanBidang(
                brightness: brightness,
                petunjuk: 'cth. Kalkulus',
                salah: false,
              ),
              textInputAction: TextInputAction.next,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Nama mata kuliah wajib diisi'
                  : null,
              onFieldSubmitted: (_) => unawaited(_lanjutMatkul()),
            ),
            const SizedBox(height: AppTokens.spaceL),
            _label('Hari kuliah (opsional)', brightness),
            const SizedBox(height: AppTokens.spaceS),
            Wrap(
              spacing: AppTokens.spaceS,
              runSpacing: AppTokens.spaceS,
              children: [
                for (final hari in _hariPilihan)
                  ChoicePill(
                    label: hari,
                    selected: _hari == hari,
                    onTap: () =>
                        setState(() => _hari = _hari == hari ? '' : hari),
                  ),
              ],
            ),
          ],
        ),
      ),
      tombol: FilledButton(
        style: gayaUtama(),
        onPressed: _memproses ? null : () => unawaited(_lanjutMatkul()),
        child: Text(_memproses ? 'Menyimpan...' : 'Lanjut'),
      ),
    );
  }

  Widget _langkahTugas(Brightness brightness) {
    return _bingkai(
      brightness: brightness,
      isi: Form(
        key: _formTugas,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _judulSub(
              'Satu tugas pertama',
              'Tugas dari mata kuliah yang baru kamu buat. '
                  'Deadline dan prioritas bisa diubah kapan saja.',
              brightness,
            ),
            const SizedBox(height: AppTokens.spaceL),
            TextFormField(
              controller: _judul,
              style: TextStyle(
                color: AppTokens.textPrimary(brightness),
                fontSize: AppTokens.teksIsi,
              ),
              decoration: hiasanBidang(
                brightness: brightness,
                petunjuk: 'cth. PR 1 Bab 3',
                salah: false,
              ),
              textInputAction: TextInputAction.done,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Judul tugas wajib diisi'
                  : null,
              onFieldSubmitted: (_) => unawaited(_lanjutTugas()),
            ),
            const SizedBox(height: AppTokens.spaceL),
            _label('Deadline', brightness),
            const SizedBox(height: AppTokens.spaceS),
            SegmentedPillTrack(
              labels: ['Hari ini', 'Besok', _labelTanggal()],
              selectedIndex: _pilihanDeadline,
              onSelected: (i) => unawaited(_pilihDeadline(i)),
            ),
            const SizedBox(height: AppTokens.spaceL),
            _label('Prioritas', brightness),
            const SizedBox(height: AppTokens.spaceS),
            SegmentedPillTrack(
              labels: const ['Rendah', 'Sedang', 'Tinggi'],
              selectedIndex: _prioritas.index,
              onSelected: (i) =>
                  setState(() => _prioritas = Prioritas.values[i]),
            ),
          ],
        ),
      ),
      tombol: FilledButton(
        style: gayaUtama(),
        onPressed: _memproses ? null : () => unawaited(_lanjutTugas()),
        child: Text(_memproses ? 'Menyimpan...' : 'Lanjut'),
      ),
    );
  }

  Widget _langkahIzin(Brightness brightness) {
    return _bingkai(
      brightness: brightness,
      isi: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppTokens.spaceXL),
          Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: AppTokens.primaryOrange,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_rounded,
                size: 40,
                color: AppTokens.darkBackground,
              ),
            ),
          ),
          const SizedBox(height: AppTokens.spaceL),
          Text(
            'Ingatkan sebelum deadline',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTokens.textPrimary(brightness),
              fontSize: AppTokens.judulHalaman,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
          const SizedBox(height: AppTokens.spaceS),
          Text(
            'Remindly memberi tahu satu hari sebelumnya, '
            'jadi tidak ada tugas yang terlewat diam-diam.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTokens.textSecondary(brightness),
              fontSize: AppTokens.teksMeta,
              height: 1.4,
            ),
          ),
        ],
      ),
      tombol: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            style: gayaUtama(),
            onPressed: _memproses
                ? null
                : () => unawaited(_selesai(izinkan: true)),
            child: const Text('Izinkan notifikasi'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppTokens.textSecondary(brightness),
              minimumSize: const Size.fromHeight(AppTokens.touchTarget),
            ),
            onPressed: _memproses
                ? null
                : () => unawaited(_selesai(izinkan: false)),
            child: const Text('Lewati dulu'),
          ),
        ],
      ),
    );
  }
}
