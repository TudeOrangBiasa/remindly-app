import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

class LiquidGlass extends StatelessWidget {
  const new({
    required this.child,
    required this.borderRadius,
    this.width,
    this.height,
    super.key,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fill = (dark ? AppTokens.darkGlassFill : AppTokens.glassFill)
        .withValues(alpha: AppTokens.glassFillOpacity);
    final stroke = (dark ? AppTokens.darkGlassStroke : AppTokens.glassStroke)
        .withValues(alpha: AppTokens.glassStrokeOpacity);
    final highlight = dark
        ? AppTokens.darkGlassInnerHighlight
        : AppTokens.glassInnerHighlight;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: borderRadius,
        border: Border.all(color: stroke),
        boxShadow: const [
          BoxShadow(
            color: AppTokens.glassDropShadow,
            offset: Offset(0, AppTokens.glassShadowY),
            blurRadius: AppTokens.glassShadowBlur,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            child,
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _InnerHighlightPainter(borderRadius, highlight),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InnerHighlightPainter extends CustomPainter {
  const new(this.borderRadius, this.highlight);

  final BorderRadius borderRadius;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..color = highlight
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        AppTokens.glassHighlightBlur,
      );
    canvas
      ..save()
      ..clipRRect(borderRadius.toRRect(rect))
      ..drawRect(
        Rect.fromLTWH(0, AppTokens.glassHighlightY, size.width, 1),
        paint,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _InnerHighlightPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.highlight != highlight;
  }
}
