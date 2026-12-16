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
  static Future<bool>? _proses;
  static Future<void> _antrianSinkron = Future<void>.value();

  static Future<void> inisialisasi() async {
    await _pastikanSiap();
  }

  static Future<void> jadwalkanUlangDariDb(Database db) {
    final berikut = _antrianSinkron.then((_) => _sinkronkanDariDb(db));
    _antrianSinkron = berikut.then<void>((_) {}, onError: (Object _) {});
    return berikut;
  }

  static Future<void> _sinkronkanDariDb(Database db) async {
    if (!await _pastikanSiap()) return;
    try {
      await _plugin.cancelAll();
    } on Object catch (_) {
      return;
    }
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
        await _jadwalkan(tugas, jadwal, namaPerId[tugas.matkulId]);
      }
    } on Object catch (_) {}
  }

  static Future<bool> _pastikanSiap() {
    if (_siap) return Future<bool>.value(true);
    if (_gagal) return Future<bool>.value(false);
    return _proses ??= _inisialisasi();
  }

  static Future<bool> _inisialisasi() async {
    try {
      tz.initializeTimeZones();
      final infoZona = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(infoZona.identifier));
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      try {
        await android?.requestNotificationsPermission();
      } on Object catch (_) {}
      try {
        if (android != null &&
            await android.canScheduleExactNotifications() == false) {
          await android.requestExactAlarmsPermission();
        }
      } on Object catch (_) {}
      _siap = true;
      return true;
    } on Object catch (_) {
      _gagal = true;
      return false;
    } finally {
      _proses = null;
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
        payload: '$id',
      );
    }

    try {
      await atur(AndroidScheduleMode.exactAllowWhileIdle);
    } on PlatformException {
      try {
        await atur(AndroidScheduleMode.inexactAllowWhileIdle);
      } on Object catch (_) {}
    } on Object catch (_) {}
  }
}
