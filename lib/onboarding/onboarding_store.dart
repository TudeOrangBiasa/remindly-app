import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

abstract final class OnboardingStore {
  static String? _cachedDir;

  static Future<File> _prefFile() async {
    final dir = _cachedDir ??= await getDatabasesPath();
    return File(p.join(dir, 'onboarding_done.pref'));
  }

  static Future<bool> loadSelesai() async {
    try {
      final file = await _prefFile();
      if (!file.existsSync()) return false;
      return file.readAsStringSync().trim() == '1';
    } on Object catch (_) {
      return false;
    }
  }

  static Future<void> saveSelesai() async {
    try {
      final dir = _cachedDir;
      if (dir != null) {
        final file = File(p.join(dir, 'onboarding_done.pref'));
        file.parent.createSync(recursive: true);
        file.writeAsStringSync('1', flush: true);
        return;
      }
      final file = await _prefFile();
      await file.parent.create(recursive: true);
      await file.writeAsString('1', flush: true);
    } on Object catch (_) {}
  }
}
