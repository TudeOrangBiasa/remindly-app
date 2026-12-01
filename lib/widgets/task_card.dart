import 'package:flutter/material.dart';

import 'package:remindly_app/models/mata_kuliah.dart';
import 'package:remindly_app/models/tugas.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/status_badge.dart';
import 'package:remindly_app/widgets/task_check.dart';

Color latarMatkul(String warna) {
  switch (warna) {
    case 'blue':
      return AppTokens.pastelBlue;
    case 'green':
      return AppTokens.pastelGreen;
    case 'indigo':
      return AppTokens.pastelIndigo;
    default:
      return AppTokens.orangeTint;
  }
}

Color teksMatkul(String warna) {
  switch (warna) {
    case 'blue':
      return AppTokens.infoBlue;
    case 'green':
      return AppTokens.successText;
    case 'indigo':
      return AppTokens.lightTextPrimary;
    default:
      return AppTokens.orangeTintText;
  }
}

String tanggalRelatif(DateTime batas, DateTime sekarang) {
  final hari = DateTime(sekarang.year, sekarang.month, sekarang.day);
  final jatuh = DateTime(batas.year, batas.month, batas.day);
  final selisih = jatuh.difference(hari).inDays;
  if (selisih == 0) return 'Hari ini';
  if (selisih == 1) return 'Besok';
  if (selisih == -1) return 'Kemarin';
  if (selisih > 1) return '$selisih hari lagi';
  return '${-selisih} hari lalu';
}

class TaskCard extends StatelessWidget {
  const new({
    required this.tugas,
    required this.sekarang,
    required this.onToggle,
    required this.onBuka,
    this.matkul,
    super.key,
  });

  final Tugas tugas;
  final MataKuliah? matkul;
  final DateTime sekarang;
  final VoidCallback onToggle;
  final VoidCallback onBuka;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final terlambat = tugas.isTerlambat(sekarang);
    final hampir = tugas.isHampir(sekarang);
    final latar = tugas.selesai
        ? AppTokens.secondary(brightness)
        : brightness == Brightness.dark
        ? AppTokens.darkCardSurface
        : AppTokens.orangeTint;
    return Material(
      color: latar,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spaceXS,
          AppTokens.spaceS,
          AppTokens.spaceM,
          AppTokens.spaceS,
        ),
        child: Row(
          children: [
            TaskCheck(
              key: Key('cek-${tugas.id}'),
              selesai: tugas.selesai,
              terlambat: terlambat,
              label: 'Selesai ${tugas.judul}',
              onTap: onToggle,
            ),
            Expanded(
              child: InkWell(
                key: Key('tugas-${tugas.id}'),
                onTap: onBuka,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tugas.judul,
                            key: ValueKey<String>('judul-${tugas.id}'),
                            style: TextStyle(
                              color: tugas.selesai
                                  ? AppTokens.lightMuted
                                  : AppTokens.textPrimary(brightness),
                              fontSize: AppTokens.judulKartu,
                              fontWeight: FontWeight.w600,
                              decoration: tugas.selesai
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: AppTokens.spaceXS),
                          _Meta(
                            tugas: tugas,
                            matkul: matkul,
                            sekarang: sekarang,
                            terlambat: terlambat,
                          ),
                        ],
                      ),
                    ),
                    if (!tugas.selesai && terlambat)
                      const StatusBadge.terlambat(),
                    if (!tugas.selesai && hampir) const StatusBadge.hampir(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const new({
    required this.tugas,
    required this.sekarang,
    required this.terlambat,
    this.matkul,
  });

  final Tugas tugas;
  final MataKuliah? matkul;
  final DateTime sekarang;
  final bool terlambat;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final gelap = brightness == Brightness.dark;
    final warnaTanggal = terlambat
        ? AppTokens.dangerRed
        : AppTokens.textSecondary(brightness);
    final chipLatar = gelap
        ? AppTokens.courseWarmDark
        : latarMatkul(matkul?.warna ?? 'orange');
    final chipTinta = gelap
        ? AppTokens.primaryOrangeDark
        : teksMatkul(matkul?.warna ?? 'orange');
    return Row(
      children: [
        Icon(
          Icons.calendar_today_outlined,
          size: AppTokens.iconMeta,
          color: warnaTanggal,
        ),
        const SizedBox(width: AppTokens.spaceXS),
        Text(
          tanggalRelatif(tugas.deadline, sekarang),
          style: TextStyle(color: warnaTanggal, fontSize: AppTokens.teksKecil),
        ),
        if (matkul != null) ...[
          const SizedBox(width: AppTokens.spaceS),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.spaceS,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: chipLatar,
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              ),
              child: Text(
                matkul!.nama,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: chipTinta,
                  fontSize: AppTokens.teksBadge,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
