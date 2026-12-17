import 'package:remindly_app/models/tugas.dart';

const int jamPengingatHMinus1 = 8;

DateTime? jadwalPengingatHMinus1(Tugas tugas, DateTime sekarang) {
  if (tugas.selesai || tugas.isArchived) return null;
  final batas = DateTime(
    tugas.deadline.year,
    tugas.deadline.month,
    tugas.deadline.day,
  );
  final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
  if (!batas.isAfter(hariIni)) return null;
  final pengingat = DateTime(
    batas.year,
    batas.month,
    batas.day - 1,
    jamPengingatHMinus1,
  );
  if (!pengingat.isAfter(sekarang)) {
    return sekarang.add(const Duration(minutes: 1));
  }
  return pengingat;
}
