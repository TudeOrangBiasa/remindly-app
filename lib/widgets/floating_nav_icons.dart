import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/stroke_icon.dart';

class FloatingNavIcons extends StatelessWidget {
  const new({
    required this.selectedIndex,
    required this.onSelected,
    this.expand = false,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool expand;

  static const shellKey = Key('floating-nav-shell');
  static const activeKey = Key('floating-nav-active');

  static const _destinations = <_NavItem>[
    _NavItem(RemindlyGlyph.home, 'Beranda'),
    _NavItem(RemindlyGlyph.tasks, 'Tugas'),
    _NavItem(RemindlyGlyph.book, 'Mata Kuliah'),
  ];

  void _scrubTo(double dx, double width) {
    if (width <= 0) return;
    final target = ((dx / width) * _destinations.length).floor().clamp(
      0,
      _destinations.length - 1,
    );
    if (target != selectedIndex) {
      unawaited(HapticFeedback.selectionClick());
      onSelected(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fill = dark
        ? AppTokens.darkCardSurface
        : AppTokens.lightSecondarySurface;
    final stroke = dark ? AppTokens.darkBorder : AppTokens.lightBorder;
    final activeFill = dark
        ? AppTokens.primaryOrangeDark.withValues(
            alpha: AppTokens.navActiveDarkOpacity,
          )
        : AppTokens.orangeTint;
    final activeIcon = dark
        ? AppTokens.primaryOrangeDark
        : AppTokens.primaryOrange;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: expand ? double.infinity : AppTokens.navWidth,
      ),
      child: SizedBox(
        height: AppTokens.navHeight,
        child: DecoratedBox(
          key: shellKey,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            border: Border.all(color: stroke),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.navPaddingH,
              vertical: AppTokens.navPaddingV,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onLongPressStart: (details) {
                    unawaited(HapticFeedback.selectionClick());
                    _scrubTo(details.localPosition.dx, width);
                  },
                  onLongPressMoveUpdate: (details) =>
                      _scrubTo(details.localPosition.dx, width),
                  onHorizontalDragStart: (details) =>
                      _scrubTo(details.localPosition.dx, width),
                  onHorizontalDragUpdate: (details) =>
                      _scrubTo(details.localPosition.dx, width),
                  child: Row(
                    children: [
                      for (var i = 0; i < _destinations.length; i++)
                        Expanded(
                          child: _NavButton(
                            item: _destinations[i],
                            index: i,
                            selected: i == selectedIndex,
                            activeFill: activeFill,
                            activeIcon: activeIcon,
                            onTap: () => onSelected(i),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const new(this.icon, this.label);

  final RemindlyGlyph icon;
  final String label;
}

class _NavButton extends StatelessWidget {
  const new({
    required this.item,
    required this.index,
    required this.selected,
    required this.activeFill,
    required this.activeIcon,
    required this.onTap,
  });

  final _NavItem item;
  final int index;
  final bool selected;
  final Color activeFill;
  final Color activeIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = selected ? activeIcon : AppTokens.lightTextSecondary;
    return Semantics(
      identifier: 'nav-$index',
      container: true,
      explicitChildNodes: true,
      button: true,
      selected: selected,
      label: item.label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          child: Center(
            child: DecoratedBox(
              key: selected ? FloatingNavIcons.activeKey : null,
              decoration: BoxDecoration(
                color: selected ? activeFill : null,
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              ),
              child: SizedBox(
                width: AppTokens.navActiveWidth,
                height: AppTokens.navActiveHeight,
                child: Center(
                  child: StrokeIcon(
                    icon: item.icon,
                    color: iconColor,
                    size: AppTokens.navIconSize,
                    filled: selected,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
