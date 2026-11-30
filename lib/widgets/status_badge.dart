import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

/// Selalu ada label teks, bukan warna saja.
class StatusBadge extends StatelessWidget {
  const new hampir({super.key}) : _kind = _Kind.hampir;
  const new terlambat({super.key}) : _kind = _Kind.terlambat;

  final _Kind _kind;

  @override
  Widget build(BuildContext context) {
    final bg = _kind == _Kind.hampir
        ? AppTokens.primaryOrange
        : AppTokens.dangerRed;
    final label = _kind == _Kind.hampir ? 'Besok' : 'Terlambat';
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.spaceS,
        vertical: AppTokens.spaceXS,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.badgeRadius),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTokens.onPrimary,
          fontWeight: FontWeight.w700,
          fontSize: AppTokens.teksBadge,
        ),
      ),
    );
  }
}

enum _Kind { hampir, terlambat }
