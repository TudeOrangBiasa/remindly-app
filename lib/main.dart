import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'package:remindly_app/app.dart';
import 'package:remindly_app/notifications/notifikasi_service.dart';
import 'package:remindly_app/onboarding/onboarding_store.dart';
import 'package:remindly_app/theme/theme_mode_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kDebugMode) {
    SemanticsBinding.instance.ensureSemantics();
  }
  final initialMode = await ThemeModeController.loadSaved();
  final onboardingDone = await OnboardingStore.loadSelesai();
  unawaited(NotifikasiService.inisialisasi());
  runApp(
    RemindlyApp(
      initialThemeMode: initialMode,
      initialOnboardingDone: onboardingDone,
    ),
  );
  if (onboardingDone) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(NotifikasiService.mintaIzinNotifikasi());
    });
  }
}
