import 'package:flutter/material.dart';
import 'package:material_3_expressive/material_3_expressive.dart';

class AppLoadingIndicator extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return M3ELoadingIndicator(color: Theme.of(context).colorScheme.primary);
  }
}
