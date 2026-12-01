import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:remindly_app/theme/theme_mode_scope.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/liquid_glass.dart';
import 'package:remindly_app/widgets/polished_snackbar.dart';
import 'package:remindly_app/widgets/stroke_icon.dart';

class ThemeToggle extends StatelessWidget {
  const new({this.onPressed, super.key});

  final VoidCallback? onPressed;

  static const toggleKey = Key('theme-toggle');

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final controller = AppThemeScope.maybeOf(context);
    return LiquidGlass(
      key: toggleKey,
      width: AppTokens.headerControlSize,
      height: AppTokens.headerControlSize,
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      child: Semantics(
        identifier: 'toggle-tema',
        container: true,
        explicitChildNodes: true,
        button: true,
        label: dark ? 'Mode terang' : 'Mode gelap',
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed ?? controller?.toggle,
            onLongPress: onPressed == null && controller != null
                ? () {
                    unawaited(HapticFeedback.selectionClick());
                    controller.useSystem();
                    PolishedSnackbar.show(
                      context,
                      title: 'Mengikuti tema sistem',
                    );
                  }
                : null,
            customBorder: const CircleBorder(),
            child: Center(
              child: StrokeIcon(
                icon: dark ? RemindlyGlyph.sun : RemindlyGlyph.moon,
                color: dark
                    ? AppTokens.primaryOrangeDark
                    : AppTokens.lightTextPrimary,
                size: AppTokens.headerIconSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
