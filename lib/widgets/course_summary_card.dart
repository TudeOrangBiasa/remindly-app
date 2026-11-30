import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

/// Ringkasan matkul di halaman detail (spec 07): nama, X dari Y selesai,
/// progress bar, pill Dosen & Hari. Radius 20.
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.spaceM),
      decoration: BoxDecoration(
        color: AppTokens.card(brightness),
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppTokens.border(brightness)),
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
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            child: LinearProgressIndicator(
              value: persen,
              minHeight: AppTokens.courseBarHeight,
              backgroundColor: AppTokens.secondary(brightness),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppTokens.primaryOrange,
              ),
            ),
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
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.spaceS,
        vertical: AppTokens.spaceXS,
      ),
      decoration: BoxDecoration(
        color: AppTokens.secondary(brightness),
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: AppTokens.textPrimary(brightness),
          fontSize: AppTokens.segmentFontSize,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
