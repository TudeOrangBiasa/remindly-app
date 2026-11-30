import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

class PolishedSnackbar extends StatelessWidget {
  const new({
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.error = false,
    super.key,
  });

  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool error;

  static const barKey = Key('polished-snackbar');
  static const errorKey = Key('polished-snackbar-error');

  static void show(
    BuildContext context, {
    required String title,
    String? message,
    String? actionLabel,
    VoidCallback? onAction,
    bool error = false,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          behavior: SnackBarBehavior.floating,
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.fromLTRB(
            AppTokens.spaceM,
            0,
            AppTokens.spaceM,
            AppTokens.spaceM,
          ),
          content: PolishedSnackbar(
            title: title,
            message: message,
            actionLabel: actionLabel,
            onAction: () {
              messenger.hideCurrentSnackBar();
              onAction?.call();
            },
            error: error,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: barKey,
      decoration: BoxDecoration(
        color: AppTokens.darkCardSurface,
        borderRadius: BorderRadius.circular(AppTokens.snackbarRadius),
        border: Border.all(color: AppTokens.snackbarStroke),
        boxShadow: const [
          BoxShadow(
            color: AppTokens.snackbarShadow,
            offset: Offset(0, AppTokens.snackbarShadowY),
            blurRadius: AppTokens.snackbarShadowBlur,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spaceS,
          vertical: AppTokens.spaceS,
        ),
        child: Row(
          children: [
            if (error) const _ErrorMark(),
            if (error) const SizedBox(width: AppTokens.spaceS),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppTokens.darkTextPrimary,
                      fontSize: AppTokens.snackbarTitleSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (message case final detail?)
                    Text(
                      detail,
                      style: const TextStyle(
                        color: AppTokens.darkTextSecondary,
                        fontSize: AppTokens.snackbarDetailSize,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(width: AppTokens.spaceS),
              _ActionPill(label: actionLabel!, onTap: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorMark extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: PolishedSnackbar.errorKey,
      decoration: BoxDecoration(
        color: AppTokens.snackbarError.withValues(
          alpha: AppTokens.snackbarErrorOpacity,
        ),
        shape: BoxShape.circle,
      ),
      child: const SizedBox(
        width: AppTokens.snackbarErrorMark,
        height: AppTokens.snackbarErrorMark,
        child: Center(
          child: Text(
            '!',
            style: TextStyle(
              color: AppTokens.onPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const new({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTokens.primaryOrangeDark.withValues(
        alpha: AppTokens.snackbarActionOpacity,
      ),
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.spaceM,
            vertical: AppTokens.spaceXS,
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: AppTokens.primaryOrangeDark,
              fontSize: AppTokens.snackbarActionSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
