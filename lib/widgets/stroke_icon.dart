import 'package:flutter/material.dart';

enum RemindlyGlyph {
  sliders,
  history,
  sun,
  moon,
  chevronLeft,
  home,
  tasks,
  book,
  archive,
  trash,
  check,
  arrowUpRight,
}

class StrokeIcon extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    required this.size,
    super.key,
  });

  final RemindlyGlyph icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GlyphPainter(icon: icon, color: color),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const new({required this.icon, required this.color});

  final RemindlyGlyph icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    canvas
      ..save()
      ..scale(scale);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    switch (icon) {
      case RemindlyGlyph.sliders:
        _sliders(canvas, paint);
      case RemindlyGlyph.history:
        _history(canvas, paint);
      case RemindlyGlyph.sun:
        _sun(canvas, paint);
      case RemindlyGlyph.moon:
        _moon(canvas, paint);
      case RemindlyGlyph.chevronLeft:
        _chevron(canvas, paint);
      case RemindlyGlyph.home:
        _home(canvas, paint);
      case RemindlyGlyph.tasks:
        _tasks(canvas, paint);
      case RemindlyGlyph.book:
        _book(canvas, paint);
      case RemindlyGlyph.archive:
        _archive(canvas, paint);
      case RemindlyGlyph.trash:
        _trash(canvas, paint);
      case RemindlyGlyph.check:
        _check(canvas, paint);
      case RemindlyGlyph.arrowUpRight:
        _arrowUpRight(canvas, paint);
    }
    canvas.restore();
  }

  void _sliders(Canvas canvas, Paint paint) {
    _line(canvas, paint, 21, 4, 14, 4);
    _line(canvas, paint, 10, 4, 3, 4);
    _line(canvas, paint, 21, 12, 12, 12);
    _line(canvas, paint, 8, 12, 3, 12);
    _line(canvas, paint, 21, 20, 16, 20);
    _line(canvas, paint, 12, 20, 3, 20);
    _line(canvas, paint, 14, 2, 14, 6);
    _line(canvas, paint, 8, 10, 8, 14);
    _line(canvas, paint, 16, 18, 16, 22);
  }

  void _history(Canvas canvas, Paint paint) {
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(12.5, 13), radius: 7.2),
      0.7,
      5,
      false,
      paint,
    );
    final arrow = Path()
      ..moveTo(7.2, 4.2)
      ..lineTo(3.2, 4.2)
      ..lineTo(3.2, 8.2);
    canvas.drawPath(arrow, paint);
    _line(canvas, paint, 12.2, 13, 12.2, 9.2);
    _line(canvas, paint, 12.2, 13, 15.2, 14.6);
  }

  void _sun(Canvas canvas, Paint paint) {
    canvas.drawCircle(const Offset(12, 12), 4, paint);
    _line(canvas, paint, 12, 2.5, 12, 5.2);
    _line(canvas, paint, 12, 18.8, 12, 21.5);
    _line(canvas, paint, 2.5, 12, 5.2, 12);
    _line(canvas, paint, 18.8, 12, 21.5, 12);
    _line(canvas, paint, 5.1, 5.1, 7, 7);
    _line(canvas, paint, 17, 17, 18.9, 18.9);
    _line(canvas, paint, 5.1, 18.9, 7, 17);
    _line(canvas, paint, 17, 7, 18.9, 5.1);
  }

  void _moon(Canvas canvas, Paint paint) {
    final disc = Path()
      ..addOval(Rect.fromCircle(center: const Offset(11.5, 12.5), radius: 7));
    final bite = Path()
      ..addOval(Rect.fromCircle(center: const Offset(15.5, 9.5), radius: 6));
    canvas.drawPath(Path.combine(PathOperation.difference, disc, bite), paint);
  }

  void _chevron(Canvas canvas, Paint paint) {
    final path = Path()
      ..moveTo(14.5, 5.5)
      ..lineTo(8.5, 12)
      ..lineTo(14.5, 18.5);
    canvas.drawPath(path, paint);
  }

  void _home(Canvas canvas, Paint paint) {
    final path = Path()
      ..moveTo(4, 11)
      ..lineTo(12, 4)
      ..lineTo(20, 11)
      ..moveTo(7, 10.5)
      ..lineTo(7, 20)
      ..lineTo(17, 20)
      ..lineTo(17, 10.5);
    canvas.drawPath(path, paint);
  }

  void _tasks(Canvas canvas, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(4, 4, 16, 16),
        const Radius.circular(3),
      ),
      paint,
    );
    final check = Path()
      ..moveTo(8, 12.2)
      ..lineTo(11, 15.2)
      ..lineTo(16.4, 9);
    canvas.drawPath(check, paint);
  }

  void _book(Canvas canvas, Paint paint) {
    final path = Path()
      ..moveTo(6, 4)
      ..lineTo(18, 4)
      ..lineTo(18, 20)
      ..lineTo(8, 20)
      ..cubicTo(6, 20, 6, 18.2, 8, 18.2)
      ..lineTo(18, 18.2)
      ..moveTo(8, 18.2)
      ..lineTo(8, 4);
    canvas.drawPath(path, paint);
  }

  void _archive(Canvas canvas, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(4, 5, 16, 15),
        const Radius.circular(2.5),
      ),
      paint,
    );
    _line(canvas, paint, 4, 9.5, 20, 9.5);
    _line(canvas, paint, 10, 13.5, 20, 13.5);
    _line(canvas, paint, 9, 5, 9, 2.5);
    _line(canvas, paint, 15, 5, 15, 2.5);
  }

  void _trash(Canvas canvas, Paint paint) {
    _line(canvas, paint, 4, 7, 20, 7);
    _line(canvas, paint, 9, 4, 15, 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(6, 7, 12, 13),
        const Radius.circular(2.5),
      ),
      paint,
    );
    _line(canvas, paint, 10, 11, 10, 16.5);
    _line(canvas, paint, 14, 11, 14, 16.5);
  }

  void _check(Canvas canvas, Paint paint) {
    final path = Path()
      ..moveTo(5, 12.5)
      ..lineTo(10, 17.5)
      ..lineTo(19, 7);
    canvas.drawPath(path, paint);
  }

  void _arrowUpRight(Canvas canvas, Paint paint) {
    _line(canvas, paint, 7, 17, 17, 7);
    final head = Path()
      ..moveTo(8.5, 7)
      ..lineTo(17, 7)
      ..lineTo(17, 15.5);
    canvas.drawPath(head, paint);
  }

  void _line(
    Canvas canvas,
    Paint paint,
    double x1,
    double y1,
    double x2,
    double y2,
  ) {
    canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter oldDelegate) {
    return oldDelegate.icon != icon || oldDelegate.color != color;
  }
}
