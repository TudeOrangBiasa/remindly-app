import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:remindly_app/database/mata_kuliah_repo.dart';
import 'package:remindly_app/database/tugas_repo.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/notifications/jadwal_pengingat.dart';
import 'package:sqflite/sqflite.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

abstract final class NotifikasiService {
  static const String _idKanal = 'pengingat_tugas_hminus1';
  static const String _namaKanal = 'Pengingat Tugas H-1';
  static const String _deskripsiKanal =
      'Pengingat tugas dengan batas waktu besok';

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _siap = false;
  static bool _gagal = false;
  static bool _izinExactDiminta = false;
  static Future<bool>? _proses;
  static Future<void> _antrianSinkron = Future<void>.value();

  static Future<void> inisialisasi() async {
    await _pastikanSiap();
  }

  static Future<void> mintaIzinNotifikasi() async {
    if (!await _pastikanSiap()) return;
    try {
      await _android()?.requestNotificationsPermission();
    } on Object catch (e) {
      _catat('izin notifikasi: $e');
    }
  }

  static AndroidFlutterLocalNotificationsPlugin? _android() {
    return _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
  }

  static void _catat(String pesan) {
    if (kDebugMode) debugPrint('[NotifikasiService] $pesan');
  }

  static Future<void> jadwalkanUlangDariDb(Database db) {
    final berikut = _antrianSinkron.then((_) => _sinkronkanDariDb(db));
    _antrianSinkron = berikut.then<void>((_) {}, onError: (Object _) {});
    return berikut;
  }

  static Future<void> _sinkronkanDariDb(Database db) async {
    if (!await _pastikanSiap()) return;
    final kandidat = <(Tugas, DateTime, String?)>[];
    try {
      final semua = await TugasRepository(db).daftar(FilterTugas.semua);
      final matkul = await MataKuliahRepository(db).semua(termasukArsip: true);
      final namaPerId = <int, String>{
        for (final m in matkul)
          if (m.id != null) m.id!: m.nama,
      };
      final sekarang = DateTime.now();
      for (final tugas in semua) {
        final jadwal = jadwalPengingatHMinus1(tugas, sekarang);
        if (jadwal == null) continue;
        kandidat.add((tugas, jadwal, namaPerId[tugas.matkulId]));
      }
    } on Object catch (e) {
      _catat('baca jadwal dari db: $e');
      return;
    }
    try {
      await _plugin.cancelAll();
    } on Object catch (e) {
      _catat('cancelAll: $e');
    }
    if (kandidat.isEmpty) return;
    await _mintaIzinExactBilaPerlu();
    for (final (tugas, jadwal, namaMatkul) in kandidat) {
      await _jadwalkan(tugas, jadwal, namaMatkul);
    }
  }

  static Future<void> _mintaIzinExactBilaPerlu() async {
    if (_izinExactDiminta) return;
    _izinExactDiminta = true;
    try {
      final android = _android();
      if (android != null &&
          await android.canScheduleExactNotifications() == false) {
        await android.requestExactAlarmsPermission();
      }
    } on Object catch (e) {
      _catat('izin exact alarm: $e');
    }
  }

  static Future<bool> _pastikanSiap() {
    if (_siap) return Future<bool>.value(true);
    if (_gagal) return Future<bool>.value(false);
    return _proses ??= _inisialisasi();
  }

  static Future<bool> _inisialisasi() async {
    try {
      tz.initializeTimeZones();
      await _muatZonaWaktu();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _siap = true;
      return true;
    } on Object catch (e) {
      _catat('inisialisasi: $e');
      _gagal = true;
      return false;
    } finally {
      _proses = null;
    }
  }

  static Future<void> _muatZonaWaktu() async {
    try {
      final infoZona = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(infoZona.identifier));
    } on Object catch (e) {
      _catat('zona waktu: $e');
      try {
        tz.setLocalLocation(tz.UTC);
      } on Object catch (_) {}
    }
  }

  static Future<void> _jadwalkan(
    Tugas tugas,
    DateTime jadwal,
    String? namaMatkul,
  ) async {
    final id = tugas.id;
    if (id == null) return;
    final nama = namaMatkul?.trim() ?? '';
    final isi = nama.isEmpty
        ? 'Batas waktu besok'
        : '$nama - batas waktu besok';
    const detail = NotificationDetails(
      android: AndroidNotificationDetails(
        _idKanal,
        _namaKanal,
        channelDescription: _deskripsiKanal,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    final tanggal = tz.TZDateTime(
      tz.local,
      jadwal.year,
      jadwal.month,
      jadwal.day,
      jadwal.hour,
      jadwal.minute,
    );
    Future<void> atur(AndroidScheduleMode mode) {
      return _plugin.zonedSchedule(
        id: id,
        title: tugas.judul,
        body: isi,
        scheduledDate: tanggal,
        notificationDetails: detail,
        androidScheduleMode: mode,
      );
    }

    try {
      await atur(AndroidScheduleMode.exactAllowWhileIdle);
    } on PlatformException catch (e) {
      _catat('exact alarm ditolak, fallback inexact: $e');
      try {
        await atur(AndroidScheduleMode.inexactAllowWhileIdle);
      } on Object catch (e) {
        _catat('jadwal inexact: $e');
      }
    } on Object catch (e) {
      _catat('jadwalkan notifikasi: $e');
    }
  }
}
