import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/liquid_glass.dart';
import 'package:remindly_app/widgets/stroke_icon.dart';

class BackBtn extends StatelessWidget {
  const new({required this.onPressed, super.key});

  final VoidCallback onPressed;

  static const backKey = Key('back-btn');

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      key: backKey,
      width: AppTokens.headerControlSize,
      height: AppTokens.headerControlSize,
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      child: Semantics(
        button: true,
        label: 'Kembali',
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: const Center(
              child: StrokeIcon(
                icon: RemindlyGlyph.chevronLeft,
                color: AppTokens.lightTextPrimary,
                size: AppTokens.headerIconSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
