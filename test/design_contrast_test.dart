import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/theme/tokens.dart';

double _lin(double channel) {
  if (channel <= 0.04045) {
    return channel / 12.92;
  }
  return math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

double _lum(Color color) {
  return 0.2126 * _lin(color.r) +
      0.7152 * _lin(color.g) +
      0.0722 * _lin(color.b);
}

double contrast(Color foreground, Color background) {
  final lighter = math.max(_lum(foreground), _lum(background));
  final darker = math.min(_lum(foreground), _lum(background));
  return (lighter + 0.05) / (darker + 0.05);
}

Color composite(Color foreground, Color background, double alpha) {
  final ink = foreground.withValues(alpha: alpha);
  double mix(double fg, double bg) => fg * ink.a + bg * (1 - ink.a);
  return Color.from(
    alpha: 1,
    red: mix(ink.r, background.r),
    green: mix(ink.g, background.g),
    blue: mix(ink.b, background.b),
  );
}

void main() {
  test('teks utama sekunder dan permukaan lolos AA', () {
    expect(
      contrast(AppTokens.lightTextPrimary, AppTokens.lightBackground),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.lightTextSecondary, AppTokens.lightBackground),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.lightTextPrimary, AppTokens.lightSecondarySurface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.lightTextSecondary, AppTokens.lightSecondarySurface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.darkTextPrimary, AppTokens.darkBackground),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.darkTextSecondary, AppTokens.darkBackground),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.darkTextPrimary, AppTokens.darkCardSurface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.darkTextSecondary, AppTokens.darkCardSurface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.darkTextPrimary, AppTokens.courseWarmDark),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.darkTextSecondary, AppTokens.courseWarmDark),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.darkTextPrimary, AppTokens.courseCoolDark),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.orangeTintText, AppTokens.orangeTint),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.orangeTintText, AppTokens.lightBackground),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.lightTextPrimary, AppTokens.pastelOrange),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.lightTextPrimary, AppTokens.pastelBlue),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.lightTextPrimary, AppTokens.pastelGreen),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.lightTextPrimary, AppTokens.pastelIndigo),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.lightTextPrimary, AppTokens.glassFill),
      greaterThanOrEqualTo(4.5),
    );
    final lihat = composite(
      AppTokens.primaryOrangeDark,
      AppTokens.darkCardSurface,
      AppTokens.snackbarActionOpacity,
    );
    expect(
      contrast(AppTokens.primaryOrangeDark, lihat),
      greaterThanOrEqualTo(4.5),
    );
    final aktifGelap = composite(
      AppTokens.primaryOrangeDark,
      AppTokens.darkCardSurface,
      AppTokens.navActiveDarkOpacity,
    );
    expect(
      contrast(AppTokens.primaryOrangeDark, aktifGelap),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppTokens.lightTextSecondary, AppTokens.lightSecondarySurface),
      greaterThanOrEqualTo(3),
    );
    expect(
      contrast(AppTokens.lightTextPrimary, AppTokens.dangerRed),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('pasangan spec di bawah AA tidak diubah diam-diam', () {
    expect(contrast(AppTokens.onPrimary, AppTokens.primaryOrange), lessThan(3));
    expect(
      contrast(AppTokens.primaryOrange, AppTokens.orangeTint),
      lessThan(3),
    );
    expect(
      contrast(AppTokens.primaryOrangeDark, AppTokens.glassFill),
      lessThan(3),
    );
    expect(contrast(AppTokens.onPrimary, AppTokens.dangerRed), lessThan(4.5));
    expect(
      contrast(AppTokens.onPrimary, AppTokens.dangerRed),
      greaterThanOrEqualTo(3),
    );
    expect(
      contrast(AppTokens.dangerText, AppTokens.dangerSoftTint),
      lessThan(4.5),
    );
    expect(
      contrast(AppTokens.successText, AppTokens.successSoftTint),
      lessThan(4.5),
    );
    expect(
      contrast(AppTokens.successText, AppTokens.lightBackground),
      lessThan(4.5),
    );
    expect(contrast(AppTokens.infoBlue, AppTokens.infoSoftTint), lessThan(4.5));
    expect(
      contrast(AppTokens.infoBlue, AppTokens.lightBackground),
      lessThan(4.5),
    );
    expect(
      contrast(AppTokens.lightMuted, AppTokens.lightBackground),
      lessThan(4.5),
    );
    expect(
      contrast(AppTokens.lightMuted, AppTokens.lightSecondarySurface),
      lessThan(3),
    );
    expect(
      contrast(AppTokens.lightTextSecondary, AppTokens.darkCardSurface),
      lessThan(4.5),
    );
    expect(
      contrast(AppTokens.lightTextSecondary, AppTokens.darkCardSurface),
      greaterThanOrEqualTo(3),
    );
    expect(contrast(AppTokens.headerDivider, AppTokens.glassFill), lessThan(3));
  });
}
