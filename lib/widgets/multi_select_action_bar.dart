import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';
import 'package:remindly_app/widgets/liquid_glass.dart';
import 'package:remindly_app/widgets/shell_chrome.dart';
import 'package:remindly_app/widgets/stroke_icon.dart';

class MultiSelectActionBar extends StatefulWidget {
  const new({
    required this.selectedCount,
    required this.onArchive,
    required this.onDelete,
    super.key,
  });

  final int selectedCount;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  static const barKey = Key('multi-select-action-bar');
  static const archiveKey = Key('multi-select-archive');
  static const deleteKey = Key('multi-select-delete');

  @override
  State<MultiSelectActionBar> createState() => _MultiSelectActionBarState();
}

class _MultiSelectActionBarState extends State<MultiSelectActionBar> {
  ShellChrome? _chrome;
  var _navDisembunyikan = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final chrome = ShellChrome.maybeOf(context);
    _chrome = chrome;
    if (chrome == null || _navDisembunyikan) return;
    _navDisembunyikan = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      chrome.setNavigationHidden(true);
    });
  }

  @override
  void dispose() {
    final atur = _chrome?.setNavigationHidden;
    if (atur != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => atur(false));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spaceM,
          0,
          AppTokens.spaceM,
          AppTokens.spaceM,
        ),
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTokens.multiBarWidth,
            ),
            child: SizedBox(
              width: double.infinity,
              height: AppTokens.multiBarHeight,
              child: LiquidGlass(
                key: MultiSelectActionBar.barKey,
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.multiBarPaddingH,
                    vertical: AppTokens.multiBarPaddingV,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _BarButton(
                          buttonKey: MultiSelectActionBar.archiveKey,
                          label: 'Arsipkan',
                          semanticsLabel: 'Arsipkan',
                          icon: RemindlyGlyph.archive,
                          background: AppTokens.actionPillSurface(brightness),
                          foreground: AppTokens.archiveActionInk(brightness),
                          onTap: widget.onArchive,
                        ),
                      ),
                      const SizedBox(width: AppTokens.multiBarGap),
                      Expanded(
                        child: _BarButton(
                          buttonKey: MultiSelectActionBar.deleteKey,
                          label: 'Hapus (${widget.selectedCount})',
                          semanticsLabel: 'Hapus (${widget.selectedCount})',
                          icon: RemindlyGlyph.trash,
                          background: AppTokens.dangerRed,
                          foreground: AppTokens.onPrimary,
                          onTap: widget.onDelete,
                        ),
                      ),
                    ],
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

class _BarButton extends StatelessWidget {
  const new({
    required this.buttonKey,
    required this.label,
    required this.semanticsLabel,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final Key buttonKey;
  final String label;
  final String semanticsLabel;
  final RemindlyGlyph icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        key: buttonKey,
        color: background,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          child: SizedBox(
            height: AppTokens.multiActionHeight,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.spaceS,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StrokeIcon(
                      icon: icon,
                      color: foreground,
                      size: AppTokens.headerIconSize,
                    ),
                    const SizedBox(width: AppTokens.spaceXS),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground,
                          fontSize: AppTokens.multiActionFontSize,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
