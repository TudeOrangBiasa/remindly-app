import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/stroke_icon.dart';

Color aksenMatkul(String warna) {
  switch (warna) {
    case 'blue':
      return AppTokens.infoBlue;
    case 'green':
      return AppTokens.successGreen;
    case 'indigo':
      return AppTokens.indigoAccent;
    case 'orange':
    default:
      return AppTokens.primaryOrange;
  }
}

Color pastelMatkul(String warna) {
  switch (warna) {
    case 'blue':
      return AppTokens.pastelBlue;
    case 'green':
      return AppTokens.pastelGreen;
    case 'indigo':
      return AppTokens.pastelIndigo;
    case 'orange':
    default:
      return AppTokens.pastelOrange;
  }
}

Color latarMatkul(String warna, Brightness brightness) {
  if (brightness == Brightness.dark) {
    switch (warna) {
      case 'blue':
      case 'indigo':
        return AppTokens.courseCoolDark;
      case 'green':
      case 'orange':
      default:
        return AppTokens.courseWarmDark;
    }
  }
  return pastelMatkul(warna);
}

class StackedCourseCard extends StatelessWidget {
  const new({
    required this.nama,
    required this.meta,
    required this.total,
    required this.selesai,
    required this.warna,
    this.lebar,
    this.tinggi,
    this.stacked = false,
    this.onTap,
    this.onLongPress,
    this.trailing,
    super.key,
  });

  final String nama;
  final String meta;
  final int total;
  final int selesai;
  final String warna;
  final double? lebar;
  final double? tinggi;
  final bool stacked;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final titleColor = AppTokens.textPrimary(brightness);
    final metaColor = dark ? AppTokens.darkTextSecondary : AppTokens.courseMeta;
    final metaStyle = TextStyle(color: metaColor, fontSize: AppTokens.teksMeta);
    final persen = total == 0 ? 0.0 : selesai / total;
    return Container(
      width: lebar,
      height: tinggi,
      padding: const EdgeInsets.all(AppTokens.spaceM),
      decoration: BoxDecoration(
        color: latarMatkul(warna, brightness),
        borderRadius: BorderRadius.circular(AppTokens.radiusHero),
        boxShadow: [
          BoxShadow(
            color: AppTokens.segmentShadow,
            offset: Offset(
              0,
              stacked ? AppTokens.stackedShadowY : AppTokens.glassShadowY,
            ),
            blurRadius: stacked
                ? AppTokens.stackedShadowBlur
                : AppTokens.glassShadowBlur,
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(AppTokens.radiusHero),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: stacked
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: AppTokens.judulMatkul,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.spaceS,
                      vertical: AppTokens.spaceXS,
                    ),
                    decoration: BoxDecoration(
                      color: dark
                          ? AppTokens.darkElevated
                          : AppTokens.onPrimary.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    ),
                    child: Text(
                      '$selesai Selesai',
                      style: TextStyle(
                        color: titleColor,
                        fontSize: AppTokens.snackbarDetailSize,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.spaceXS),
              Row(
                children: [
                  Text('$total Tugas', style: metaStyle),
                  if (meta.isNotEmpty) Text(' · ', style: metaStyle),
                  if (meta.isNotEmpty)
                    Expanded(
                      child: Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: metaStyle,
                      ),
                    ),
                  if (meta.isEmpty) const Spacer(),
                  trailing ??
                      StrokeIcon(
                        icon: RemindlyGlyph.arrowUpRight,
                        color: metaColor,
                        size: AppTokens.headerIconSize,
                      ),
                ],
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
                        backgroundColor: AppTokens.onPrimary.withValues(
                          alpha: 0.6,
                        ),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          aksenMatkul(warna),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.spaceS),
                  Text(
                    '${(persen * 100).round()}%',
                    style: TextStyle(
                      color: aksenMatkul(warna),
                      fontSize: AppTokens.snackbarDetailSize,
                      fontWeight: FontWeight.w600,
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
}
