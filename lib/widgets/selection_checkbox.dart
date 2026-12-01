import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/stroke_icon.dart';

class SelectionCheckbox extends StatelessWidget {
  const new({required this.selected, this.label, super.key});

  final bool selected;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final accent = AppTokens.selectionAccent(brightness);
    return Semantics(
      checked: selected,
      label: label,
      child: Container(
        width: AppTokens.selectionBoxSize,
        height: AppTokens.selectionBoxSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? accent : null,
          border: selected
              ? null
              : Border.all(
                  color: AppTokens.selectionTrack,
                  width: AppTokens.selectionBorderWidth,
                ),
        ),
        child: selected
            ? const Center(
                child: StrokeIcon(
                  icon: RemindlyGlyph.check,
                  color: AppTokens.onPrimary,
                  size: AppTokens.selectionIconSize,
                ),
              )
            : null,
      ),
    );
  }
}
