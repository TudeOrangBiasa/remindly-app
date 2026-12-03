import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/pill_scrub_bar.dart';

class SegmentedPillTrack extends StatelessWidget {
  const new({
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.activeFill,
    this.activeLabel,
    super.key,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Color? activeFill;
  final Color? activeLabel;

  static const trackKey = Key('segmented-pill-track');
  static const activeKey = Key('segmented-pill-active');

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final track = dark
        ? AppTokens.darkCardSurface
        : AppTokens.lightSecondarySurface;
    final active =
        activeFill ??
        (dark ? AppTokens.darkElevated : AppTokens.lightBackground);
    final activeText = activeLabel ?? AppTokens.textPrimary(brightness);
    final idleText = AppTokens.textSecondary(brightness);

    return SizedBox(
      key: trackKey,
      height: AppTokens.segmentHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: track,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.segmentPadding),
          child: PillScrubBar(
            itemCount: labels.length,
            selectedIndex: selectedIndex,
            onSelected: onSelected,
            pillBuilder: (context, {required scrubbing}) {
              return SizedBox.expand(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: active,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    boxShadow: [
                      BoxShadow(
                        color: AppTokens.segmentShadow,
                        offset: Offset(
                          0,
                          scrubbing ? 4 : AppTokens.segmentShadowY,
                        ),
                        blurRadius: scrubbing
                            ? 10
                            : AppTokens.segmentShadowBlur,
                      ),
                    ],
                  ),
                ),
              );
            },
            itemBuilder:
                (context, i, {required activeVisual, required showSlotPill}) {
                  return _Segment(
                    label: labels[i],
                    selected: activeVisual,
                    showSlotPill: showSlotPill,
                    active: active,
                    activeText: activeText,
                    idleText: idleText,
                    onTap: () => onSelected(i),
                  );
                },
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.showSlotPill,
    required this.active,
    required this.activeText,
    required this.idleText,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool showSlotPill;
  final Color active;
  final Color activeText;
  final Color idleText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          child: DecoratedBox(
            key: showSlotPill ? SegmentedPillTrack.activeKey : null,
            decoration: BoxDecoration(
              color: showSlotPill ? active : null,
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              boxShadow: showSlotPill
                  ? const [
                      BoxShadow(
                        color: AppTokens.segmentShadow,
                        offset: Offset(0, AppTokens.segmentShadowY),
                        blurRadius: AppTokens.segmentShadowBlur,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: TextStyle(
                  color: selected ? activeText : idleText,
                  fontSize: AppTokens.segmentFontSize,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
