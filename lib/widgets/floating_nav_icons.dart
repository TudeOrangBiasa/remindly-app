import 'package:flutter/material.dart';

import 'package:remindly_app/onboarding/tour_keys.dart';
import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/pill_scrub_bar.dart';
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
            child: PillScrubBar(
              itemCount: _destinations.length,
              selectedIndex: selectedIndex,
              onSelected: onSelected,
              pillBuilder: (context, {required scrubbing}) {
                return Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: activeFill,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                      boxShadow: scrubbing
                          ? [
                              BoxShadow(
                                color: activeIcon.withValues(
                                  alpha: dark ? 0.28 : 0.22,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: const SizedBox(
                      width: AppTokens.navActiveWidth,
                      height: AppTokens.navActiveHeight,
                    ),
                  ),
                );
              },
              itemBuilder:
                  (context, i, {required activeVisual, required showSlotPill}) {
                    return _NavButton(
                      item: _destinations[i],
                      index: i,
                      selected: activeVisual,
                      showSlotPill: showSlotPill,
                      activeFill: activeFill,
                      activeIcon: activeIcon,
                      onTap: () => onSelected(i),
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
    required this.showSlotPill,
    required this.activeFill,
    required this.activeIcon,
    required this.onTap,
  });

  final _NavItem item;
  final int index;
  final bool selected;
  final bool showSlotPill;
  final Color activeFill;
  final Color activeIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = selected ? activeIcon : AppTokens.lightTextSecondary;
    return Semantics(
      key: index == 1
          ? TourKeys.dockTugas
          : index == 2
          ? TourKeys.dockMatkul
          : null,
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
              key: showSlotPill ? FloatingNavIcons.activeKey : null,
              decoration: BoxDecoration(
                color: showSlotPill ? activeFill : null,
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
