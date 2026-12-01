import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/liquid_glass.dart';

class MultiSelectHeader extends StatelessWidget {
  const new({
    required this.count,
    required this.onSelectAll,
    required this.onCancel,
    super.key,
  });

  final int count;
  final VoidCallback onSelectAll;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$count Dipilih',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppTokens.textPrimary(brightness),
                fontSize: AppTokens.multiHeaderFontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppTokens.headerGap),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: MultiSelectHeaderActions(
                onSelectAll: onSelectAll,
                onCancel: onCancel,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MultiSelectHeaderActions extends StatelessWidget {
  const new({required this.onSelectAll, required this.onCancel, super.key});

  final VoidCallback onSelectAll;
  final VoidCallback onCancel;

  static const selectAllKey = Key('multi-select-all');
  static const cancelKey = Key('multi-select-cancel');

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: 'Pilih semua',
          child: LiquidGlass(
            key: selectAllKey,
            height: AppTokens.headerControlSize,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onSelectAll,
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.spaceS,
                  ),
                  child: Center(
                    child: Text(
                      'Pilih semua',
                      style: TextStyle(
                        color: AppTokens.textPrimary(brightness),
                        fontSize: AppTokens.pillTextSize,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppTokens.headerGap),
        Semantics(
          button: true,
          label: 'Batal',
          child: Material(
            key: cancelKey,
            color: AppTokens.solidPill(brightness),
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            child: InkWell(
              onTap: onCancel,
              borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              child: SizedBox(
                height: AppTokens.headerControlSize,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.spaceS,
                  ),
                  child: Center(
                    child: Text(
                      'Batal',
                      style: TextStyle(
                        color: AppTokens.onSolidPill(brightness),
                        fontSize: AppTokens.pillTextSize,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
