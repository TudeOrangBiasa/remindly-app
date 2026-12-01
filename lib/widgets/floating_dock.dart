import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/floating_nav_icons.dart';
import 'package:remindly_app/widgets/squircle_fab.dart';

class FloatingDock extends StatelessWidget {
  const new({
    required this.selectedIndex,
    required this.onSelected,
    required this.onAdd,
    this.addIdentifier,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;
  final String? addIdentifier;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppTokens.fabEdge),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppTokens.navWidth),
              child: FloatingNavIcons(
                selectedIndex: selectedIndex,
                onSelected: onSelected,
              ),
            ),
          ),
          const SizedBox(width: AppTokens.headerGap),
          Semantics(
            identifier: addIdentifier ?? 'tambah-dock',
            container: true,
            explicitChildNodes: true,
            child: SquircleFAB(onPressed: onAdd),
          ),
        ],
      ),
    );
  }
}
