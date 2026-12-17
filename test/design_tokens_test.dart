import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindly_app/theme/app_theme.dart';
import 'package:remindly_app/theme/tokens.dart';

void main() {
  test('hex light dark brand status pastel dan kaca sesuai spec', () {
    expect(AppTokens.lightBackground, const Color(0xFFFFFFFF));
    expect(AppTokens.lightSecondarySurface, const Color(0xFFF2F2F7));
    expect(AppTokens.lightBorder, const Color(0xFFE5E5EA));
    expect(AppTokens.lightTextPrimary, const Color(0xFF1C1C1E));
    expect(AppTokens.lightTextSecondary, const Color(0xFF6E6E73));
    expect(AppTokens.lightMuted, const Color(0xFF8E8E93));

    expect(AppTokens.darkBackground, const Color(0xFF000000));
    expect(AppTokens.darkCardSurface, const Color(0xFF1C1C1E));
    expect(AppTokens.darkElevated, const Color(0xFF2C2C2E));
    expect(AppTokens.darkBorder, const Color(0xFF2C2C2E));
    expect(AppTokens.darkTextPrimary, const Color(0xFFFFFFFF));
    expect(AppTokens.darkTextSecondary, const Color(0xFFAEAEB2));

    expect(AppTokens.primaryOrange, const Color(0xFFFF9500));
    expect(AppTokens.primaryOrangeDark, const Color(0xFFFF9F0A));
    expect(AppTokens.onPrimary, const Color(0xFFFFFFFF));
    expect(AppTokens.orangeTint, const Color(0xFFFFF1DB));
    expect(AppTokens.orangeTintText, const Color(0xFF994D00));
    expect(AppTokens.dangerRed, const Color(0xFFFF3B30));
    expect(AppTokens.dangerSoftTint, const Color(0xFFFFECEB));
    expect(AppTokens.dangerText, const Color(0xFFD92B26));
    expect(AppTokens.successGreen, const Color(0xFF34C759));
    expect(AppTokens.successSoftTint, const Color(0xFFE8F9EE));
    expect(AppTokens.successText, const Color(0xFF248A3D));
    expect(AppTokens.infoBlue, const Color(0xFF007AFF));
    expect(AppTokens.infoSoftTint, const Color(0xFFE5F1FF));

    expect(AppTokens.pastelOrange, const Color(0xFFFFE9C7));
    expect(AppTokens.pastelBlue, const Color(0xFFDCEBFF));
    expect(AppTokens.pastelGreen, const Color(0xFFD6F5E3));
    expect(AppTokens.pastelIndigo, const Color(0xFFE2E0FF));
    expect(AppTokens.courseWarmDark, const Color(0xFF382414));
    expect(AppTokens.courseCoolDark, const Color(0xFF142438));

    expect(AppTokens.glassFill, const Color(0xFFEAEAF0));
    expect(AppTokens.glassFillOpacity, 0.95);
    expect(AppTokens.glassStroke, const Color(0xFFD1D1D6));
    expect(AppTokens.glassStrokeOpacity, 0.85);
    expect(AppTokens.glassStrokeWidth, 1);
    expect(AppTokens.glassShadowY, 2);
    expect(AppTokens.glassShadowBlur, 8);
    expect(AppTokens.glassDropShadow.a, closeTo(0.05, 0.001));
    expect(AppTokens.glassHighlightY, 1.5);
    expect(AppTokens.glassHighlightBlur, 2);
    expect(AppTokens.glassInnerHighlight.a, closeTo(0.95, 0.001));
    expect(AppTokens.headerDivider, const Color(0xFFAEAEB2));
    expect(AppTokens.snackbarError, const Color(0xFFFF453A));
  });

  test('ukuran nav fab header segment snackbar sesuai spec', () {
    expect(AppTokens.navWidth, 244);
    expect(AppTokens.navHeight, 62);
    expect(AppTokens.navPaddingH, 8);
    expect(AppTokens.navPaddingV, 7);
    expect(AppTokens.navActiveWidth, 72);
    expect(AppTokens.navActiveHeight, 48);
    expect(AppTokens.navActiveDarkOpacity, 0.22);
    expect(AppTokens.fabSize, 56);
    expect(AppTokens.fabRadius, 18);
    expect(AppTokens.fabIconSize, 26);
    expect(AppTokens.fabEdge, 20);
    expect(AppTokens.headerControlSize, AppTokens.touchTarget);
    expect(AppTokens.headerIconSize, 18);
    expect(AppTokens.headerGap, 8);
    expect(AppTokens.segmentHeight, AppTokens.touchTarget);
    expect(AppTokens.segmentPadding, 4);
    expect(AppTokens.segmentFontSize, 12);
    expect(AppTokens.snackbarRadius, 20);
    expect(AppTokens.snackbarTitleSize, 13);
    expect(AppTokens.snackbarDetailSize, 11);
    expect(AppTokens.snackbarActionSize, 12);
    expect(AppTokens.snackbarErrorMark, 34);
    expect(AppTokens.snackbarErrorOpacity, 0.2);
    expect(AppTokens.snackbarActionOpacity, 0.2);
    expect(AppTokens.snackbarShadowY, 8);
    expect(AppTokens.snackbarShadowBlur, 24);
    expect(AppTokens.segmentShadowY, 1);
    expect(AppTokens.segmentShadowBlur, 3);
  });

  test('ThemeData light dan dark memakai token semantik', () {
    final light = AppTheme.light().colorScheme;
    expect(light.brightness, Brightness.light);
    expect(light.primary, AppTokens.primaryOrange);
    expect(light.onPrimary, AppTokens.onPrimary);
    expect(light.surface, AppTokens.lightBackground);
    expect(light.onSurface, AppTokens.lightTextPrimary);
    expect(light.primaryContainer, AppTokens.orangeTint);
    expect(light.onPrimaryContainer, AppTokens.orangeTintText);
    expect(light.error, AppTokens.dangerRed);
    expect(light.errorContainer, AppTokens.dangerSoftTint);
    expect(light.onErrorContainer, AppTokens.dangerText);
    expect(light.tertiary, AppTokens.successGreen);
    expect(light.tertiaryContainer, AppTokens.successSoftTint);
    expect(light.onTertiaryContainer, AppTokens.successText);
    expect(light.surfaceContainer, AppTokens.lightSecondarySurface);
    expect(light.onSurfaceVariant, AppTokens.lightTextSecondary);
    expect(light.outline, AppTokens.lightBorder);
    expect(light.outlineVariant, AppTokens.lightMuted);
    expect(AppTheme.light().scaffoldBackgroundColor, AppTokens.lightBackground);

    final dark = AppTheme.dark().colorScheme;
    expect(dark.brightness, Brightness.dark);
    expect(dark.primary, AppTokens.primaryOrangeDark);
    expect(dark.onPrimary, AppTokens.onPrimary);
    expect(dark.surface, AppTokens.darkBackground);
    expect(dark.onSurface, AppTokens.darkTextPrimary);
    expect(dark.surfaceContainer, AppTokens.darkCardSurface);
    expect(dark.surfaceContainerHigh, AppTokens.darkElevated);
    expect(dark.onSurfaceVariant, AppTokens.darkTextSecondary);
    expect(dark.error, AppTokens.dangerRed);
    expect(dark.onError, AppTokens.lightTextPrimary);
    expect(dark.errorContainer, AppTokens.dangerRed);
    expect(dark.onErrorContainer, AppTokens.lightTextPrimary);
    expect(dark.outline, AppTokens.darkBorder);
    expect(dark.primaryContainer, AppTokens.courseWarmDark);
    expect(dark.tertiaryContainer, AppTokens.courseCoolDark);
    expect(AppTheme.dark().scaffoldBackgroundColor, AppTokens.darkBackground);
  });
}
