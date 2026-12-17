import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

class ChoicePill extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final latar = selected
        ? AppTokens.orangeTint
        : AppTokens.secondary(brightness);
    final teks = selected
        ? AppTokens.orangeTintText
        : AppTokens.textPrimary(brightness);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: latar,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppTokens.touchTarget),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.spaceM,
                  vertical: AppTokens.spaceS,
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: teks,
                    fontSize: AppTokens.teksMeta,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
