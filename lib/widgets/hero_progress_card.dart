import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

class HeroProgressCard extends StatelessWidget {
  const new({
    required this.belum,
    required this.terlambat,
    required this.selesai,
    required this.total,
    super.key,
  });

  final int belum;
  final int terlambat;
  final int selesai;
  final int total;

  @override
  Widget build(BuildContext context) {
    final kosong = total == 0;
    final persen = total == 0 ? 0.0 : selesai / total;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final latar = gelap
        ? (kosong ? AppTokens.courseWarmDark : AppTokens.primaryOrange)
        : (kosong ? AppTokens.orangeTint : AppTokens.primaryOrange);
    final tinta = kosong && !gelap
        ? AppTokens.orangeTintText
        : AppTokens.onPrimary;
    final redup = kosong && !gelap
        ? AppTokens.orangeTintText.withValues(alpha: 0.75)
        : AppTokens.onPrimary.withValues(alpha: 0.85);
    return Container(
      padding: const EdgeInsets.all(AppTokens.spaceM),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(AppTokens.radiusHero),
      ),
      child: Row(
        children: [
          _Donut(persen: persen, tinta: tinta, redup: redup, kosong: kosong),
          const SizedBox(width: AppTokens.spaceM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Progres Hari Ini',
                        style: TextStyle(
                          color: redup,
                          fontSize: AppTokens.segmentFontSize,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (!kosong)
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: tinta.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.trending_up_rounded,
                          size: 16,
                          color: tinta,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppTokens.spaceXS),
                Text(
                  '$selesai dari $total tugas',
                  style: TextStyle(
                    color: tinta,
                    fontSize: AppTokens.angkaHero,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: AppTokens.spaceS),
                if (kosong)
                  Text(
                    'Buat tugas pertamamu hari ini',
                    style: TextStyle(
                      color: redup,
                      fontSize: AppTokens.segmentFontSize,
                    ),
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    child: LinearProgressIndicator(
                      value: persen,
                      minHeight: AppTokens.courseBarHeight,
                      backgroundColor: tinta.withValues(alpha: 0.25),
                      valueColor: AlwaysStoppedAnimation<Color>(tinta),
                    ),
                  ),
                const SizedBox(height: AppTokens.spaceS),
                Wrap(
                  spacing: AppTokens.spaceS,
                  runSpacing: AppTokens.spaceS,
                  children: [
                    _Pill(
                      angkaKey: 'angka-belum',
                      angka: belum,
                      label: 'Belum',
                      latar: kosong
                          ? (gelap
                                ? AppTokens.darkElevated
                                : AppTokens.lightBackground)
                          : AppTokens.onPrimary.withValues(alpha: 0.25),
                      tinta: kosong
                          ? (gelap
                                ? AppTokens.primaryOrangeDark
                                : AppTokens.orangeTintText)
                          : tinta,
                    ),
                    _Pill(
                      angkaKey: 'angka-terlambat',
                      angka: terlambat,
                      label: 'Terlambat',
                      latar: kosong || terlambat == 0
                          ? (gelap
                                ? AppTokens.darkElevated
                                : AppTokens.lightBackground)
                          : AppTokens.dangerRed,
                      tinta: kosong || terlambat == 0
                          ? AppTokens.textSecondary(
                              Theme.of(context).brightness,
                            )
                          : AppTokens.onPrimary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const new({
    required this.angkaKey,
    required this.angka,
    required this.label,
    required this.latar,
    required this.tinta,
  });

  final String angkaKey;
  final int angka;
  final String label;
  final Color latar;
  final Color tinta;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: angkaKey,
      container: true,
      explicitChildNodes: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spaceS,
          vertical: AppTokens.spaceXS,
        ),
        decoration: BoxDecoration(
          color: latar,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$angka',
              key: Key(angkaKey),
              style: TextStyle(
                color: tinta,
                fontSize: AppTokens.segmentFontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              ' $label',
              style: TextStyle(
                color: tinta,
                fontSize: AppTokens.segmentFontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Donut extends StatelessWidget {
  const new({
    required this.persen,
    required this.tinta,
    required this.redup,
    required this.kosong,
  });

  final double persen;
  final Color tinta;
  final Color redup;
  final bool kosong;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppTokens.heroDonutSize,
      height: AppTokens.heroDonutSize,
      child: CustomPaint(
        painter: _DonutPainter(
          persen: persen,
          track: tinta.withValues(alpha: kosong ? 0.2 : 0.3),
          isi: tinta,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(persen * 100).round()}%',
                style: TextStyle(
                  color: tinta,
                  fontSize: AppTokens.teksMeta,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
              Text(
                'Selesai',
                style: TextStyle(color: redup, fontSize: 10, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const new({required this.persen, required this.track, required this.isi});

  final double persen;
  final Color track;
  final Color isi;

  @override
  void paint(Canvas canvas, Size size) {
    final tengah = size.center(Offset.zero);
    final jari = (size.shortestSide - 10) / 2;
    final lingkar = Rect.fromCircle(center: tengah, radius: jari);
    canvas
      ..drawCircle(
        tengah,
        jari,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..color = track,
      )
      ..drawArc(
        lingkar,
        -math.pi / 2,
        persen * 2 * math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..color = isi,
      );
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => old.persen != persen;
}
