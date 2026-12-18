import 'package:flutter/material.dart';

import 'package:remindly_app/pages/courses_page.dart';
import 'package:remindly_app/pages/home_page.dart';
import 'package:remindly_app/pages/onboarding_page.dart';
import 'package:remindly_app/pages/task_list_page.dart';
import 'package:remindly_app/theme/app_theme.dart';
import 'package:remindly_app/theme/theme_mode_scope.dart';

class RemindlyApp extends StatefulWidget {
  const new({
    this.initialThemeMode = ThemeMode.system,
    this.initialOnboardingDone = true,
    super.key,
  });

  final ThemeMode initialThemeMode;
  final bool initialOnboardingDone;

  @override
  State<RemindlyApp> createState() => _RemindlyAppState();
}

class _RemindlyAppState extends State<RemindlyApp> {
  late final _tema = ThemeModeController(initialMode: widget.initialThemeMode);
  late bool _onboardingSelesai = widget.initialOnboardingDone;
  int _index = 0;

  @override
  void dispose() {
    _tema.dispose();
    super.dispose();
  }

  static const _pageIds = <String>[
    'halaman-beranda',
    'halaman-tugas',
    'halaman-matkul',
  ];

  void _pindahTab(int i) => setState(() => _index = i);

  Widget _halaman() {
    switch (_index) {
      case 1:
        return TaskListPage(onPindahTab: _pindahTab);
      case 2:
        return CoursesPage(onPindahTab: _pindahTab);
      default:
        return HomePage(onPindahTab: _pindahTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _tema,
      builder: (context, _) {
        return AppThemeScope(
          controller: _tema,
          child: MaterialApp(
            title: 'Remindly',
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _tema.mode,
            home: _onboardingSelesai
                ? Scaffold(
                    extendBody: true,
                    body: Semantics(
                      identifier: _pageIds[_index],
                      container: true,
                      explicitChildNodes: true,
                      child: _halaman(),
                    ),
                  )
                : OnboardingPage(
                    onSelesai: () => setState(() => _onboardingSelesai = true),
                  ),
          ),
        );
      },
    );
  }
}
