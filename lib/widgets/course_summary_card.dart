import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

class CourseSummaryCard extends StatelessWidget {
  const new({
    required this.nama,
    required this.selesai,
    required this.total,
    required this.dosen,
    required this.hari,
    super.key,
  });

  final String nama;
  final int selesai;
  final int total;
  final String dosen;
  final String hari;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final persen = total == 0 ? 0.0 : selesai / total;
    final tags = <String>[
      if (dosen.trim().isNotEmpty) dosen.trim(),
      if (hari.trim().isNotEmpty) hari.trim(),
    ];
    final kartu = brightness == Brightness.dark
        ? AppTokens.courseWarmDark
        : AppTokens.orangeTint;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.spaceM),
      decoration: BoxDecoration(
        color: kartu,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        boxShadow: const [
          BoxShadow(
            color: AppTokens.segmentShadow,
            offset: Offset(0, AppTokens.stackedShadowY),
            blurRadius: AppTokens.stackedShadowBlur,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            nama,
            style: TextStyle(
              color: AppTokens.textPrimary(brightness),
              fontSize: AppTokens.judulMatkul,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTokens.spaceXS),
          Text(
            '$selesai dari $total tugas selesai',
            style: TextStyle(
              color: AppTokens.textSecondary(brightness),
              fontSize: AppTokens.teksMeta,
            ),
          ),
          const SizedBox(height: AppTokens.spaceS),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  child: LinearProgressIndicator(
                    value: persen,
                    minHeight: AppTokens.courseBarHeight,
                    backgroundColor: brightness == Brightness.dark
                        ? AppTokens.darkElevated
                        : AppTokens.onPrimary,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      brightness == Brightness.dark
                          ? AppTokens.primaryOrangeDark
                          : AppTokens.primaryOrange,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTokens.spaceS),
              Text(
                '${(persen * 100).round()}%',
                style: TextStyle(
                  color: brightness == Brightness.dark
                      ? AppTokens.primaryOrangeDark
                      : AppTokens.primaryOrange,
                  fontSize: AppTokens.snackbarDetailSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: AppTokens.spaceS),
            Wrap(
              spacing: AppTokens.spaceS,
              children: [for (final tag in tags) _Tag(label: tag)],
            ),
          ],
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final gelap = brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.spaceS,
        vertical: AppTokens.spaceXS,
      ),
      decoration: BoxDecoration(
        color: gelap ? AppTokens.darkElevated : AppTokens.pastelOrange,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: gelap ? AppTokens.primaryOrangeDark : AppTokens.orangeTintText,
          fontSize: AppTokens.segmentFontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
