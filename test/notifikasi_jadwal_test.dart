import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/notifications/jadwal_pengingat.dart';

Tugas tugasPada(
  DateTime deadline, {
  bool selesai = false,
  bool isArchived = false,
}) {
  return Tugas(
    matkulId: 1,
    judul: 'PR Kalkulus',
    deadline: deadline,
    selesai: selesai,
    isArchived: isArchived,
  );
}

void main() {
  group('jadwalPengingatHMinus1', () {
    test('tugas besok dijadwalkan hari ini jam delapan pagi', () {
      final sekarang = DateTime(2026, 12, 16, 7);
      final tugas = tugasPada(DateTime(2026, 12, 17, 23, 59));
      expect(
        jadwalPengingatHMinus1(tugas, sekarang),
        DateTime(2026, 12, 16, jamPengingatHMinus1),
      );
    });

    test('tugas lusa dijadwalkan besok jam delapan pagi', () {
      final sekarang = DateTime(2026, 12, 16, 10);
      final tugas = tugasPada(DateTime(2026, 12, 18));
      expect(
        jadwalPengingatHMinus1(tugas, sekarang),
        DateTime(2026, 12, 17, jamPengingatHMinus1),
      );
    });

    test('tugas hari ini tidak dijadwalkan H-1', () {
      final sekarang = DateTime(2026, 12, 16, 7);
      final tugas = tugasPada(DateTime(2026, 12, 16, 20));
      expect(jadwalPengingatHMinus1(tugas, sekarang), isNull);
    });

    test('tugas lewat tidak dijadwalkan H-1', () {
      final sekarang = DateTime(2026, 12, 16, 7);
      final tugas = tugasPada(DateTime(2026, 12, 15));
      expect(jadwalPengingatHMinus1(tugas, sekarang), isNull);
    });

    test('tugas besok setelah lewat jam delapan diingatkan segera', () {
      final sekarang = DateTime(2026, 12, 16, 9);
      final tugas = tugasPada(DateTime(2026, 12, 17));
      expect(
        jadwalPengingatHMinus1(tugas, sekarang),
        DateTime(2026, 12, 16, 9, 1),
      );
    });

    test('tugas besok tepat jam delapan diingatkan satu menit lagi', () {
      final sekarang = DateTime(2026, 12, 16, jamPengingatHMinus1);
      final tugas = tugasPada(DateTime(2026, 12, 17));
      expect(
        jadwalPengingatHMinus1(tugas, sekarang),
        DateTime(2026, 12, 16, jamPengingatHMinus1, 1),
      );
    });

    test('deadline kabisat diingatkan sehari sebelumnya', () {
      final sekarang = DateTime(2028, 2, 28, 7);
      final tugas = tugasPada(DateTime(2028, 2, 29));
      expect(
        jadwalPengingatHMinus1(tugas, sekarang),
        DateTime(2028, 2, 28, jamPengingatHMinus1),
      );
    });

    test('tugas selesai besok dibatalkan secara logika', () {
      final sekarang = DateTime(2026, 12, 16, 7);
      final tugas = tugasPada(DateTime(2026, 12, 17), selesai: true);
      expect(jadwalPengingatHMinus1(tugas, sekarang), isNull);
    });

    test('tugas terarsip besok dibatalkan secara logika', () {
      final sekarang = DateTime(2026, 12, 16, 7);
      final tugas = tugasPada(DateTime(2026, 12, 17), isArchived: true);
      expect(jadwalPengingatHMinus1(tugas, sekarang), isNull);
    });

    test('batas tanggal satu bulan pertama berganti tahun', () {
      final sekarang = DateTime(2026, 12, 31, 7);
      final tugas = tugasPada(DateTime(2027));
      expect(
        jadwalPengingatHMinus1(tugas, sekarang),
        DateTime(2026, 12, 31, jamPengingatHMinus1),
      );
    });
  });
}
