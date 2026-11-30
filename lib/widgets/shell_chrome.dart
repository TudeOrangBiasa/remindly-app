import 'package:flutter/material.dart';

class ShellChrome extends InheritedWidget {
  const new({
    required this.navigationHidden,
    required this.setNavigationHidden,
    required super.child,
    super.key,
  });

  final bool navigationHidden;
  final ValueChanged<bool> setNavigationHidden;

  static ShellChrome? maybeOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<ShellChrome>();
  }

  @override
  bool updateShouldNotify(ShellChrome oldWidget) {
    return navigationHidden != oldWidget.navigationHidden;
  }
}
