import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class ThemeModeController extends ChangeNotifier {
  new({ThemeMode initialMode = ThemeMode.system}) : mode = initialMode;

  ThemeMode mode;
  static String? _cachedDir;

  static Future<File> _prefFile() async {
    final dir = _cachedDir ??= await getDatabasesPath();
    return File(p.join(dir, 'theme_mode.pref'));
  }

  static Future<ThemeMode> loadSaved() async {
    try {
      final file = await _prefFile();
      if (!file.existsSync()) return ThemeMode.system;
      final raw = file.readAsStringSync().trim();
      for (final value in ThemeMode.values) {
        if (value.name == raw) return value;
      }
      return ThemeMode.system;
    } on Object catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> _save(ThemeMode next) async {
    try {
      final dir = _cachedDir;
      if (dir != null) {
        final file = File(p.join(dir, 'theme_mode.pref'));
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(next.name, flush: true);
        return;
      }
      final file = await _prefFile();
      await file.parent.create(recursive: true);
      await file.writeAsString(next.name, flush: true);
    } on Object catch (_) {}
  }

  void toggle() {
    final platformDark =
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
    final currentlyDark =
        mode == ThemeMode.dark || (mode == ThemeMode.system && platformDark);
    mode = currentlyDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    unawaited(_save(mode));
  }

  void useSystem() {
    if (mode == ThemeMode.system) return;
    mode = ThemeMode.system;
    notifyListeners();
    unawaited(_save(mode));
  }
}

class AppThemeScope extends InheritedNotifier<ThemeModeController> {
  const new({
    required ThemeModeController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static ThemeModeController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AppThemeScope>()
        ?.notifier;
  }
}

class ThemeModeButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppThemeScope.maybeOf(context);
    if (controller == null) {
      return const SizedBox.shrink();
    }
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: gelap ? 'Mode terang' : 'Mode gelap',
      onPressed: controller.toggle,
      icon: Icon(gelap ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
    );
  }
}
