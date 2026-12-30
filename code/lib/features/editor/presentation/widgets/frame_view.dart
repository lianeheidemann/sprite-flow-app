import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:spriteflow/features/editor/domain/editor_frame.dart';

/// Desenha um quadro com os seus ajustes, inteiro dentro do espaço disponível.
class FrameView extends StatelessWidget {
  const FrameView({
    super.key,
    required this.frame,
    required this.image,
    this.boundsColor,
  });

  final EditorFrame frame;

  /// `null` enquanto a imagem não foi decodificada.
  final ui.Image? image;

  /// Cor do contorno da área do quadro. `null` não desenha.
  final Color? boundsColor;

  /// Pixels de tela para cada pixel do quadro.
  static double scaleFor(EditorFrame frame, Size size) =>
      math.min(size.width / frame.width, size.height / frame.height);

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _FramePainter(frame, image, boundsColor),
    size: Size.infinite,
  );
}

class _FramePainter extends CustomPainter {
  const _FramePainter(this.frame, this.image, this.boundsColor);

  final EditorFrame frame;
  final ui.Image? image;
  final Color? boundsColor;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = FrameView.scaleFor(frame, size);
    final area = Alignment.center.inscribe(
      Size(frame.width * scale, frame.height * scale),
      Offset.zero & size,
    );
    final image = this.image;
    if (image != null) {
      final visible = frame.visible;
      final source = Rect.fromLTWH(
        visible.left.toDouble(),
        visible.top.toDouble(),
        visible.width.toDouble(),
        visible.height.toDouble(),
      );
      final shifted = source.translate(frame.x.toDouble(), frame.y.toDouble());
      canvas
        ..save()
        ..clipRect(area)
        ..drawImageRect(
          image,
          source,
          Rect.fromLTWH(
            area.left + shifted.left * scale,
            area.top + shifted.top * scale,
            shifted.width * scale,
            shifted.height * scale,
          ),
          // Ampliado, o pixel art continua nítido.
          Paint()
            ..filterQuality = scale < 1
                ? FilterQuality.medium
                : FilterQuality.none,
        )
        ..restore();
    }
    final boundsColor = this.boundsColor;
    if (boundsColor != null) {
      canvas.drawRect(
        area.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = boundsColor,
      );
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.frame != frame ||
      old.image != image ||
      old.boundsColor != boundsColor;
}
