import 'dart:async';

import 'package:flutter/material.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/notifications/notifikasi_service.dart';
import 'package:remindly_app/theme/theme_mode_scope.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/app_loading_indicator.dart';
import 'package:remindly_app/widgets/choice_pill.dart';
import 'package:remindly_app/widgets/delete_confirm_dialog.dart';
import 'package:remindly_app/widgets/form_sheet.dart';
import 'package:remindly_app/widgets/segmented_pill_track.dart';
import 'package:sqflite/sqflite.dart';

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

const _bulanPanjang = <String>[
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const _hariPendek = <String>['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

DateTime _hariSaja(DateTime tanggal) {
  return DateTime(tanggal.year, tanggal.month, tanggal.day);
}

enum _PilihCepat { hariIni, besok }

class TaskFormPage extends StatefulWidget {
  const new({required this.db, super.key, this.awal, this.matkulId});

  final Database db;
  final Tugas? awal;
  final int? matkulId;

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _judulKey = GlobalKey<FormFieldState<String>>();
  final _deadlineKey = GlobalKey<FormFieldState<DateTime>>();
  final _judul = TextEditingController();
  final _deskripsi = TextEditingController();
  late final Future<List<MataKuliah>> _matkul;
  int? _matkulId;
  DateTime? _tanggal;
  Prioritas _prioritas = Prioritas.sedang;
  bool _menyimpan = false;
  bool _salahMatkul = false;
  bool _pernahCoba = false;

  bool get _ubah => widget.awal != null;
  bool get _matkulTerkunci => !_ubah && widget.matkulId != null;

  @override
  void initState() {
    super.initState();
    _matkul = MataKuliahRepository(widget.db).semua();
    final awal = widget.awal;
    final besok = _hariSaja(DateTime.now()).add(const Duration(days: 1));
    if (awal != null) {
      _matkulId = awal.matkulId;
      _judul.text = awal.judul;
      _deskripsi.text = awal.deskripsi;
      _tanggal = _hariSaja(awal.deadline);
      _prioritas = awal.prioritas;
    } else {
      _tanggal = besok;
      _matkulId = widget.matkulId;
    }
  }

  @override
  void dispose() {
    _judul.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  _PilihCepat? _cepat(DateTime? tanggal) {
    if (tanggal == null) return null;
    final hari = _hariSaja(DateTime.now());
    final jatuh = _hariSaja(tanggal);
    if (jatuh == hari) return _PilihCepat.hariIni;
    if (jatuh == hari.add(const Duration(days: 1))) return _PilihCepat.besok;
    return null;
  }

  void _setTanggal(DateTime hari) {
    final bersih = _hariSaja(hari);
    setState(() => _tanggal = bersih);
    _deadlineKey.currentState?.didChange(bersih);
  }

  Future<void> _pilihTanggal() async {
    final awal = _tanggal ?? _hariSaja(DateTime.now());
    final pilih = await showDialog<DateTime>(
      context: context,
      builder: (dialog) => _KalenderDialog(awal: awal),
    );
    if (pilih != null) _setTanggal(pilih);
  }

  Future<void> _simpan() async {
    final valid = _formKey.currentState!.validate();
    final adaMatkul = _matkulId != null;
    if (!valid || !adaMatkul) {
      setState(() {
        _pernahCoba = true;
        _salahMatkul = !adaMatkul;
      });
      return;
    }
    setState(() => _menyimpan = true);
    try {
      final repo = TugasRepository(widget.db);
      final awal = widget.awal;
      final tugas = Tugas(
        id: awal?.id,
        matkulId: _matkulId!,
        judul: _judul.text,
        deskripsi: _deskripsi.text,
        deadline: _tanggal!,
        prioritas: _prioritas,
        selesai: awal?.selesai ?? false,
        isArchived: awal?.isArchived ?? false,
        archivedAt: awal?.archivedAt,
        completedAt: awal?.completedAt,
      );
      if (awal == null) {
        await repo.tambah(tugas);
      } else {
        await repo.ubah(tugas);
      }
      unawaited(NotifikasiService.jadwalkanUlangDariDb(widget.db));
      if (mounted) Navigator.of(context).pop(true);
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
    final id = awal?.id;
    if (awal == null || id == null) return;
    final yakin = await mintaKonfirmasiHapus(
      context,
      nama: awal.judul,
      pesan: 'Tugas yang dihapus tidak bisa dikembalikan lagi.',
    );
    if (!yakin || !mounted) return;
    await TugasRepository(widget.db).hapus(id);
    unawaited(NotifikasiService.jadwalkanUlangDariDb(widget.db));
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final sheet = ModalRoute.of(context) is ModalBottomSheetRoute<bool>;
    final judul = _ubah ? 'Ubah Tugas' : 'Tambah Tugas';
    return FutureBuilder<List<MataKuliah>>(
      future: _matkul,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          const tunggu = SizedBox(
            height: 160,
            child: Center(child: AppLoadingIndicator()),
          );
          if (sheet) {
            return FormSheet(
              judul: judul,
              aksi: const SizedBox.shrink(),
              child: tunggu,
            );
          }
          return Scaffold(
            appBar: AppBar(
              title: Text(judul),
              actions: const [ThemeModeButton()],
            ),
            body: tunggu,
          );
        }
        final data = snapshot.data!;
        final isi = data.isEmpty
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: AppTokens.spaceL),
                child: Text(
                  'Belum ada mata kuliah. Tambah dulu di halaman Matkul.',
                  textAlign: TextAlign.center,
                ),
              )
            : _form(data);
        final aksi = data.isEmpty ? const SizedBox.shrink() : _aksi();
        if (sheet) return FormSheet(judul: judul, aksi: aksi, child: isi);
        return Scaffold(
          appBar: AppBar(
            title: Text(judul),
            actions: const [ThemeModeButton()],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppTokens.headerEdge),
            children: [isi],
          ),
          bottomNavigationBar: data.isEmpty
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.headerEdge),
                    child: aksi,
                  ),
                ),
        );
      },
    );
  }

  Widget _form(List<MataKuliah> matkul) {
    final brightness = Theme.of(context).brightness;
    final salahJudul = _judulKey.currentState?.hasError ?? false;
    final mode = _pernahCoba
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabelBidang('Judul tugas', salah: salahJudul),
          KeyedSubtree(
            key: const Key('judul'),
            child: TextFormField(
              key: _judulKey,
              controller: _judul,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              autovalidateMode: mode,
              decoration: hiasanBidang(
                brightness: brightness,
                petunjuk: 'Masukkan judul tugas...',
                salah: salahJudul,
              ),
              validator: (nilai) => nilai == null || nilai.trim().isEmpty
                  ? 'Judul wajib diisi'
                  : null,
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: AppTokens.spaceM),
          const LabelBidang('Deskripsi (opsional)'),
          TextFormField(
            key: const Key('deskripsi'),
            controller: _deskripsi,
            minLines: 2,
            maxLines: 2,
            decoration: hiasanBidang(
              brightness: brightness,
              petunjuk: 'Tambahkan catatan atau instruksi...',
              salah: false,
            ),
          ),
          const SizedBox(height: AppTokens.spaceM),
          LabelBidang('Mata Kuliah', salah: _salahMatkul),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final m in matkul)
                  if (!_matkulTerkunci || m.id == _matkulId) ...[
                    ChoicePill(
                      key: Key('matkul-${m.id}'),
                      label: m.nama,
                      selected: _matkulId == m.id,
                      onTap: _matkulTerkunci
                          ? () {}
                          : () => setState(() {
                              _matkulId = m.id;
                              _salahMatkul = false;
                            }),
                    ),
                    const SizedBox(width: AppTokens.spaceS),
                  ],
              ],
            ),
          ),
          if (_salahMatkul)
            const Padding(
              padding: EdgeInsets.only(top: AppTokens.spaceXS),
              child: Text(
                'Pilih mata kuliah.',
                style: TextStyle(color: AppTokens.dangerRed),
              ),
            ),
          const SizedBox(height: AppTokens.spaceM),
          const LabelBidang('Deadline'),
          FormField<DateTime>(
            key: _deadlineKey,
            initialValue: _tanggal,
            autovalidateMode: mode,
            validator: (nilai) {
              if (nilai == null) return 'Pilih batas waktu.';
              final hari = _hariSaja(DateTime.now());
              if (_hariSaja(nilai).isBefore(hari)) {
                return 'Tanggal lewat ditolak.';
              }
              return null;
            },
            builder: (state) {
              final nilai = state.value;
              final cepat = _cepat(nilai);
              final kustom = nilai != null && cepat == null;
              final labelTanggal = nilai == null || cepat != null
                  ? 'Tanggal'
                  : '${nilai.day} ${_bulanPendek[nilai.month - 1]}';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          width: AppTokens.trackDeadline,
                          child: SegmentedPillTrack(
                            labels: const ['Hari ini', 'Besok'],
                            selectedIndex: switch (cepat) {
                              _PilihCepat.hariIni => 0,
                              _PilihCepat.besok => 1,
                              null => -1,
                            },
                            activeFill: AppTokens.primaryOrange,
                            activeLabel: AppTokens.onPrimary,
                            onSelected: (i) {
                              final hari = _hariSaja(DateTime.now());
                              _setTanggal(
                                i == 0
                                    ? hari
                                    : hari.add(const Duration(days: 1)),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTokens.spaceS),
                      Expanded(
                        flex: 1,
                        child: _TombolTanggal(
                          aktif: kustom,
                          label: labelTanggal,
                          onTap: _pilihTanggal,
                        ),
                      ),
                    ],
                  ),
                  if (state.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: AppTokens.spaceXS),
                      child: Text(
                        state.errorText!,
                        style: const TextStyle(color: AppTokens.dangerRed),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: AppTokens.spaceM),
          const LabelBidang('Prioritas'),
          SegmentedPillTrack(
            labels: const ['Rendah', 'Sedang', 'Tinggi'],
            selectedIndex: _prioritas.index,
            onSelected: (i) => setState(() => _prioritas = Prioritas.values[i]),
          ),
        ],
      ),
    );
  }

  Widget _aksi() {
    final simpan = FilledButton(
      key: const Key('simpan'),
      onPressed: _menyimpan ? null : _simpan,
      style: gayaUtama(),
      child: Text(_ubah ? 'Simpan Perubahan' : 'Simpan Tugas'),
    );
    if (!_ubah) return simpan;
    return Row(
      children: [
        Expanded(
          child: FilledButton(
            key: const Key('hapus-tugas'),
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

class _TombolTanggal extends StatelessWidget {
  const new({required this.onTap, required this.aktif, required this.label});

  final VoidCallback onTap;
  final bool aktif;
  final String label;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final tinta = aktif
        ? AppTokens.onPrimary
        : AppTokens.textPrimary(brightness);
    return Material(
      color: aktif ? AppTokens.primaryOrange : AppTokens.secondary(brightness),
      shape: StadiumBorder(
        side: aktif
            ? BorderSide.none
            : BorderSide(color: AppTokens.border(brightness)),
      ),
      child: InkWell(
        key: const Key('deadline'),
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          width: AppTokens.tombolTanggal,
          height: AppTokens.trackTinggi,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: AppTokens.iconMeta,
                color: tinta,
              ),
              const SizedBox(width: AppTokens.spaceXS),
              Text(
                label,
                style: TextStyle(
                  color: tinta,
                  fontSize: AppTokens.teksMeta,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KalenderDialog extends StatefulWidget {
  const new({required this.awal});

  final DateTime awal;

  @override
  State<_KalenderDialog> createState() => _KalenderDialogState();
}

class _KalenderDialogState extends State<_KalenderDialog> {
  late DateTime _pilih;
  late DateTime _bulan;

  @override
  void initState() {
    super.initState();
    _pilih = _hariSaja(widget.awal);
    _bulan = DateTime(_pilih.year, _pilih.month);
  }

  bool _lewat(DateTime hari) {
    return _hariSaja(hari).isBefore(_hariSaja(DateTime.now()));
  }

  bool get _bolehMaju {
    final batas = DateTime.now().add(const Duration(days: 365 * 5));
    final berikutnya = DateTime(_bulan.year, _bulan.month + 1);
    return !berikutnya.isAfter(DateTime(batas.year, batas.month));
  }

  List<DateTime> _sel() {
    final awal = DateTime(_bulan.year, _bulan.month);
    final lead = awal.weekday - DateTime.monday;
    final mulai = awal.subtract(Duration(days: lead));
    final akhir = DateTime(_bulan.year, _bulan.month + 1, 0);
    final jumlah = (((lead + akhir.day) / 7).ceil()) * 7;
    return [for (var i = 0; i < jumlah; i++) mulai.add(Duration(days: i))];
  }

  String _judul(DateTime tanggal) {
    final hari = _hariPendek[tanggal.weekday - DateTime.monday];
    final bulan = _bulanPendek[tanggal.month - 1];
    return '$hari, ${tanggal.day} $bulan ${tanggal.year}';
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final lebarLayar = MediaQuery.sizeOf(context).width - AppTokens.spaceXL;
    final lebar = lebarLayar > AppTokens.kalenderLebar
        ? AppTokens.kalenderLebar
        : lebarLayar;
    return Dialog(
      backgroundColor: AppTokens.background(brightness),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusCalendar),
      ),
      child: SizedBox(
        width: lebar,
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceM),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih Batas Waktu',
                style: TextStyle(
                  color: AppTokens.textSecondary(brightness),
                  fontSize: AppTokens.teksKecil,
                ),
              ),
              Text(
                _judul(_pilih),
                style: TextStyle(
                  color: AppTokens.textPrimary(brightness),
                  fontSize: AppTokens.pageTitleFontSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppTokens.spaceM),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_bulanPanjang[_bulan.month - 1]} ${_bulan.year}',
                      style: TextStyle(
                        color: AppTokens.textPrimary(brightness),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Bulan sebelumnya',
                    onPressed: () => setState(() {
                      _bulan = DateTime(_bulan.year, _bulan.month - 1);
                    }),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: 'Bulan berikutnya',
                    onPressed: _bolehMaju
                        ? () => setState(() {
                            _bulan = DateTime(_bulan.year, _bulan.month + 1);
                          })
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              Row(
                children: [
                  for (final nama in _hariPendek)
                    Expanded(
                      child: Center(
                        child: Text(
                          nama,
                          style: TextStyle(
                            color: AppTokens.textSecondary(brightness),
                            fontSize: AppTokens.teksKecil,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppTokens.spaceS),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [for (final hari in _sel()) _selHari(hari)],
              ),
              const SizedBox(height: AppTokens.spaceM),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        backgroundColor: AppTokens.secondary(brightness),
                        foregroundColor: AppTokens.textPrimary(brightness),
                        shape: const StadiumBorder(),
                        minimumSize: const Size(
                          AppTokens.touchTarget,
                          AppTokens.touchTarget,
                        ),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: AppTokens.spaceS),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _lewat(_pilih)
                          ? null
                          : () => Navigator.of(context).pop(_pilih),
                      style: gayaUtama(),
                      child: const Text('Pilih Tanggal'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _selHari(DateTime hari) {
    final brightness = Theme.of(context).brightness;
    final bersih = _hariSaja(hari);
    final lewat = _lewat(bersih);
    final dipilih = bersih == _pilih;
    final hariIni = bersih == _hariSaja(DateTime.now());
    final diBulan = hari.month == _bulan.month;
    final warnaTeks = dipilih
        ? AppTokens.onPrimary
        : lewat || !diBulan
        ? AppTokens.lightMuted
        : AppTokens.textPrimary(brightness);
    return InkWell(
      key: ValueKey<String>('hari-${hari.year}-${hari.month}-${hari.day}'),
      customBorder: const CircleBorder(),
      onTap: lewat ? null : () => setState(() => _pilih = bersih),
      child: Center(
        child: Container(
          width: AppTokens.spaceXL,
          height: AppTokens.spaceXL,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dipilih
                ? AppTokens.primaryOrange
                : hariIni
                ? AppTokens.orangeTint
                : Colors.transparent,
          ),
          child: Text(
            '${hari.day}',
            style: TextStyle(
              color: warnaTeks,
              fontWeight: dipilih ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
