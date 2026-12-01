import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

class SquircleFAB extends StatelessWidget {
  const new({required this.onPressed, super.key});

  final VoidCallback onPressed;

  static const fabKey = Key('squircle-fab');

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Tambah',
      excludeSemantics: true,
      child: Material(
        key: fabKey,
        color: AppTokens.primaryOrange,
        borderRadius: BorderRadius.circular(AppTokens.fabRadius),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppTokens.fabRadius),
          child: const SizedBox(
            width: AppTokens.fabSize,
            height: AppTokens.fabSize,
            child: Center(
              child: Text(
                '+',
                textHeightBehavior: TextHeightBehavior(
                  applyHeightToFirstAscent: false,
                  applyHeightToLastDescent: false,
                ),
                style: TextStyle(
                  color: AppTokens.onPrimary,
                  fontSize: AppTokens.fabIconSize,
                  fontWeight: FontWeight.w600,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
