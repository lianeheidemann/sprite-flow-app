import 'package:flutter/material.dart';

/// Fundo xadrez, que indica transparência.
class SfCheckerboard extends StatelessWidget {
  const SfCheckerboard({
    super.key,
    required this.dark,
    required this.light,
    required this.child,
  });

  final Color dark;
  final Color light;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _CheckerPainter(dark, light), child: child);
}

class _CheckerPainter extends CustomPainter {
  const _CheckerPainter(this.dark, this.light);

  static const _cell = 24.0;

  final Color dark;
  final Color light;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawColor(dark, BlendMode.src);
    final paint = Paint()..color = light;
    for (var row = 0; row * _cell < size.height; row++) {
      for (
        var column = row.isEven ? 0 : 1;
        column * _cell < size.width;
        column += 2
      ) {
        canvas.drawRect(
          Rect.fromLTWH(column * _cell, row * _cell, _cell, _cell),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CheckerPainter old) =>
      old.dark != dark || old.light != light;
}
