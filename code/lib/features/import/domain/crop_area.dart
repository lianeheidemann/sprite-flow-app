import 'dart:math' as math;

import 'package:spriteflow/core/imaging/pixels.dart';

/// O que o dedo segura em cada eixo: a borda do começo, a do fim, a área
/// inteira ou nada.
enum CropGrip { start, end, move, none }

/// Menor lado de um recorte, em pixels da imagem.
const minCropSide = 8;

/// Move as bordas de [area] em ([dx], [dy]) pixels, sem sair da imagem de
/// [bounds] nem ficar menor que [minCropSide].
PixelRect dragCrop(
  PixelRect area, {
  required CropGrip horizontal,
  required CropGrip vertical,
  required int dx,
  required int dy,
  required PixelSize bounds,
}) {
  final (left, right) = _dragAxis(
    (area.left, area.right),
    horizontal,
    dx,
    bounds.width,
  );
  final (top, bottom) = _dragAxis(
    (area.top, area.bottom),
    vertical,
    dy,
    bounds.height,
  );
  return (left: left, top: top, width: right - left, height: bottom - top);
}

(int, int) _dragAxis((int, int) side, CropGrip grip, int delta, int length) {
  final (start, end) = side;
  // Uma imagem menor que o mínimo só pode ficar inteira neste eixo.
  final smallest = math.min(minCropSide, length);
  return switch (grip) {
    CropGrip.none => side,
    CropGrip.start => ((start + delta).clamp(0, end - smallest), end),
    CropGrip.end => (start, (end + delta).clamp(start + smallest, length)),
    CropGrip.move => () {
      final moved = (start + delta).clamp(0, length - (end - start));
      return (moved, moved + end - start);
    }(),
  };
}
