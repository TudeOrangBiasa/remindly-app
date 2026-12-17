import 'package:flutter/material.dart';

abstract final class AppTokens {
  static const double radiusS = 8;
  static const double radiusM = 16;
  static const double radiusL = 28;
  static const double radiusHero = 24;
  static const double radiusPill = 999;
  static const double fabRadius = 18;
  static const double snackbarRadius = 20;

  static const double courseCardWidth = 228;
  static const double courseCardHeight = 132;
  static const double courseStackHeight = 136;
  static const double courseStackStep = 112;
  static const double courseListGap = 12;
  static const double ikonLabelGap = 2;
  static const double heroDonutSize = 86;
  static const double courseBarHeight = 5;
  static const double stackedOverlap = 40;
  static const double judulMatkul = 18;
  static const double stackedShadowY = -4;
  static const double stackedShadowBlur = 12;
  static const double judulDetail = 22;
  static const double angkaHero = 20;
  static const double spaceXS = 4;
  static const double spaceS = 8;
  static const double spaceM = 16;
  static const double spaceL = 24;
  static const double spaceXL = 32;

  static const double touchTarget = 48;

  static const Duration motionFast = Duration(milliseconds: 150);
  static const Duration motionMedium = Duration(milliseconds: 300);

  static const double radiusCard = snackbarRadius;
  static const double radiusField = radiusM;
  static const double radiusCalendar = radiusL;
  static const double checkbox = 22;
  static const double swatch = 32;
  static const double trackDeadline = 196;
  static const double tombolTanggal = 116;
  static const double kalenderLebar = 320;
  static const double handleWidth = headerControlSize;
  static const double handleHeight = spaceXS;
  static const double iconMeta = 14;
  static const double judulHalaman = 28;
  static const double judulKartu = 15;
  static const double teksBadge = snackbarDetailSize;
  static const double teksKecil = segmentFontSize;
  static const double teksMeta = snackbarTitleSize;
  static const double closeButton = 36;
  static const double trackTinggi = segmentHeight;

  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSecondarySurface = Color(0xFFF2F2F7);
  static const Color lightBorder = Color(0xFFE5E5EA);
  static const Color lightTextPrimary = Color(0xFF1C1C1E);
  static const Color lightTextSecondary = Color(0xFF6E6E73);
  static const Color lightMuted = Color(0xFF8E8E93);

  static const Color darkBackground = Color(0xFF000000);
  static const Color darkCardSurface = Color(0xFF1C1C1E);
  static const Color darkElevated = Color(0xFF2C2C2E);
  static const Color darkBorder = Color(0xFF2C2C2E);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFAEAEB2);

  static const Color primaryOrange = Color(0xFFFF9500);
  static const Color primaryOrangeDark = Color(0xFFFF9F0A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color orangeTint = Color(0xFFFFF1DB);
  static const Color orangeTintText = Color(0xFF994D00);

  static const Color courseMeta = Color(0xFF48484A);
  static const Color indigoAccent = Color(0xFF5E5CE6);
  static const Color dangerRed = Color(0xFFFF3B30);
  static const Color dangerSoftTint = Color(0xFFFFECEB);
  static const Color dangerText = Color(0xFFD92B26);
  static const Color darkOnDanger = Color(0xFF1C1C1E);

  static const Color successGreen = Color(0xFF34C759);
  static const Color successSoftTint = Color(0xFFE8F9EE);
  static const Color successText = Color(0xFF248A3D);

  static const Color infoBlue = Color(0xFF007AFF);
  static const Color infoSoftTint = Color(0xFFE5F1FF);

  static const Color pastelOrange = Color(0xFFFFE9C7);
  static const Color pastelBlue = Color(0xFFDCEBFF);
  static const Color pastelGreen = Color(0xFFD6F5E3);
  static const Color pastelIndigo = Color(0xFFE2E0FF);

  static const Color courseWarmDark = Color(0xFF382414);
  static const Color courseCoolDark = Color(0xFF142438);

  static const Color glassFill = Color(0xFFEAEAF0);
  static const double glassFillOpacity = 0.95;
  static const Color glassStroke = Color(0xFFD1D1D6);
  static const double glassStrokeOpacity = 0.85;
  static const double glassStrokeWidth = 1;
  static const double glassShadowY = 2;
  static const double glassShadowBlur = 8;
  static const Color glassDropShadow = Color.from(
    alpha: 0.05,
    red: 0,
    green: 0,
    blue: 0,
  );
  static const double glassHighlightY = 1.5;
  static const double glassHighlightBlur = 2;
  static const Color glassInnerHighlight = Color.from(
    alpha: 0.95,
    red: 1,
    green: 1,
    blue: 1,
  );

  static const Color headerDivider = Color(0xFFAEAEB2);
  static const Color darkGlassFill = Color(0xFF292A2D);
  static const Color darkGlassStroke = Color(0xFF424448);
  static const Color darkGlassInnerHighlight = Color(0x2E797A7D);
  static const Color darkHeaderDivider = Color(0xFF48484A);
  static const Color darkSwipeDoneFill = Color(0xFF3D2202);
  static const Color darkSwipeDeleteFill = Color(0xFF431614);
  static const Color snackbarError = Color(0xFFFF453A);

  static const Color selectedSurface = Color(0xFFFFF9F0);
  static const Color selectionTrack = Color(0xFFC7C7CC);
  static const Color archivedCourseIcon = Color(0xFFFFE8C2);
  static const Color archiveActionText = Color(0xFFCC7700);
  static const Color dangerSurfaceDark = Color(0xFF3A1210);

  static const double selectionBorderWidth = 1.5;
  static const double selectionBoxSize = 22;
  static const double selectionIconSize = 14;
  static const double multiBarWidth = 320;
  static const double multiBarHeight = 62;
  static const double multiBarPaddingH = 8;
  static const double multiBarPaddingV = 7;
  static const double multiBarGap = 8;
  static const double multiActionHeight = 48;
  static const double multiActionFontSize = 13;
  static const double multiHeaderFontSize = 24;
  static const double pageTitleFontSize = 22;
  static const double teksIsi = 16;
  static const double archiveCardRadius = 20;
  static const double archiveInfoRadius = 16;
  static const double archiveIconSize = 48;
  static const double archiveGlyphSize = 22;
  static const double pillTextSize = 13;
  static const double cardBorderWidth = 1;
  static const double restorePillPaddingH = 12;
  static const double restorePillHeight = touchTarget;

  static const double navWidth = 244;
  static const double navHeight = 62;
  static const double navPaddingH = 8;
  static const double navPaddingV = 7;
  static const double navActiveWidth = 72;
  static const double navActiveHeight = 48;
  static const double navIconSize = 22;
  static const double navActiveDarkOpacity = 0.22;

  static const double fabSize = 56;
  static const double fabIconSize = 26;
  static const double fabEdge = 20;

  static const double headerControlSize = touchTarget;
  static const double headerIconSize = 18;
  static const double headerGap = 8;
  static const double headerEdge = 20;

  static const double segmentHeight = touchTarget;
  static const double segmentPadding = 4;
  static const double segmentFontSize = 12;
  static const double segmentShadowY = 1;
  static const double segmentShadowBlur = 3;
  static const Color segmentShadow = Color.from(
    alpha: 0.08,
    red: 0,
    green: 0,
    blue: 0,
  );

  static const double snackbarTitleSize = 13;
  static const double snackbarDetailSize = 11;
  static const double snackbarActionSize = 12;
  static const double snackbarErrorMark = 34;
  static const double snackbarErrorOpacity = 0.2;
  static const double snackbarActionOpacity = 0.2;
  static const double snackbarShadowY = 8;
  static const double snackbarShadowBlur = 24;
  static const Color snackbarShadow = Color.from(
    alpha: 0.22,
    red: 0,
    green: 0,
    blue: 0,
  );
  static const Color snackbarStroke = Color.from(
    alpha: 0.1,
    red: 1,
    green: 1,
    blue: 1,
  );

  static Color textPrimary(Brightness brightness) {
    return brightness == Brightness.dark ? darkTextPrimary : lightTextPrimary;
  }

  static Color textSecondary(Brightness brightness) {
    return brightness == Brightness.dark
        ? darkTextSecondary
        : lightTextSecondary;
  }

  static Color background(Brightness brightness) {
    return brightness == Brightness.dark ? darkBackground : lightBackground;
  }

  static Color card(Brightness brightness) {
    return brightness == Brightness.dark ? darkCardSurface : lightBackground;
  }

  static Color secondary(Brightness brightness) {
    return brightness == Brightness.dark ? darkElevated : lightSecondarySurface;
  }

  static Color border(Brightness brightness) {
    return brightness == Brightness.dark ? darkBorder : lightBorder;
  }

  static Color selectionAccent(Brightness brightness) {
    return brightness == Brightness.dark ? primaryOrangeDark : primaryOrange;
  }

  static Color selectionFill(Brightness brightness) {
    return brightness == Brightness.dark ? courseWarmDark : selectedSurface;
  }

  static Color selectionIdleBorder(Brightness brightness) {
    return brightness == Brightness.dark ? darkBorder : lightBorder;
  }

  static Color cardSurface(Brightness brightness) {
    return brightness == Brightness.dark ? darkCardSurface : lightBackground;
  }

  static Color solidPill(Brightness brightness) {
    return brightness == Brightness.dark ? darkTextPrimary : lightTextPrimary;
  }

  static Color onSolidPill(Brightness brightness) {
    return brightness == Brightness.dark ? darkBackground : lightBackground;
  }

  static Color actionPillSurface(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF4E3419)
        : lightBackground;
  }

  static Color archiveActionInk(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFFFFB040)
        : archiveActionText;
  }

  static Color archivedTaskTile(Brightness brightness) {
    return brightness == Brightness.dark ? darkElevated : lightSecondarySurface;
  }

  static Color archivedCourseTile(Brightness brightness) {
    return brightness == Brightness.dark ? courseWarmDark : archivedCourseIcon;
  }

  static Color bannerSurface(Brightness brightness) {
    return brightness == Brightness.dark ? darkElevated : lightSecondarySurface;
  }

  static Color restoreFill(Brightness brightness) {
    return brightness == Brightness.dark ? courseWarmDark : orangeTint;
  }

  static Color restoreInk(Brightness brightness) {
    return brightness == Brightness.dark ? primaryOrangeDark : orangeTintText;
  }

  static Color successFill(Brightness brightness) {
    return brightness == Brightness.dark ? courseCoolDark : successSoftTint;
  }

  static Color successInk(Brightness brightness) {
    return brightness == Brightness.dark ? successGreen : successText;
  }

  static Color dangerFill(Brightness brightness) {
    return brightness == Brightness.dark ? dangerSurfaceDark : dangerSoftTint;
  }

  static Color dangerInk(Brightness brightness) {
    return brightness == Brightness.dark ? dangerRed : dangerText;
  }
}
