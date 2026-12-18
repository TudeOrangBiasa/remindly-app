import 'package:flutter/material.dart';

import 'package:remindly_app/onboarding/tour_keys.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/liquid_glass.dart';
import 'package:remindly_app/widgets/stroke_icon.dart';
import 'package:remindly_app/widgets/theme_toggle.dart';

class HeaderActionGroup extends StatelessWidget {
  const new({required this.onOptions, required this.onHistory, super.key});

  final VoidCallback onOptions;
  final VoidCallback onHistory;

  static const groupKey = Key('header-action-group');

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LiquidGlass(
      key: groupKey,
      height: AppTokens.headerControlSize,
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _HeaderHit(
            label: 'Opsi',
            icon: RemindlyGlyph.sliders,
            onTap: onOptions,
          ),
          SizedBox(
            key: const Key('header-divider'),
            width: 1,
            height: AppTokens.headerIconSize,
            child: ColoredBox(
              color: dark
                  ? AppTokens.darkHeaderDivider
                  : AppTokens.headerDivider,
            ),
          ),
          KeyedSubtree(
            key: TourKeys.riwayatButton,
            child: _HeaderHit(
              label: 'Riwayat',
              icon: RemindlyGlyph.history,
              onTap: onHistory,
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderTrailing extends StatelessWidget {
  const new({required this.onOptions, required this.onHistory, super.key});

  final VoidCallback onOptions;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HeaderActionGroup(onOptions: onOptions, onHistory: onHistory),
        const SizedBox(width: AppTokens.headerGap),
        const ThemeToggle(),
      ],
    );
  }
}

class _HeaderHit extends StatelessWidget {
  const new({required this.label, required this.icon, required this.onTap});

  final String label;
  final RemindlyGlyph icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: AppTokens.headerControlSize,
            height: AppTokens.headerControlSize,
            child: Center(
              child: StrokeIcon(
                icon: icon,
                color: AppTokens.textPrimary(Theme.of(context).brightness),
                size: AppTokens.headerIconSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
