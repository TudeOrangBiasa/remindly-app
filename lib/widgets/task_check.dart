import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

class TaskCheck extends StatelessWidget {
  const new({
    required this.selesai,
    required this.terlambat,
    required this.onTap,
    this.label,
    super.key,
  });

  final bool selesai;
  final bool terlambat;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final warna = terlambat && !selesai
        ? AppTokens.dangerRed
        : AppTokens.primaryOrange;
    return Semantics(
      button: true,
      checked: selesai,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: AppTokens.touchTarget,
          height: AppTokens.touchTarget,
          child: Center(
            child: Container(
              width: AppTokens.checkbox,
              height: AppTokens.checkbox,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selesai ? AppTokens.primaryOrange : Colors.transparent,
                border: Border.all(color: warna, width: 1.6),
              ),
              child: selesai
                  ? const Icon(
                      Icons.check,
                      size: AppTokens.iconMeta,
                      color: AppTokens.onPrimary,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
