import 'package:flutter/foundation.dart';
import 'package:spriteflow/core/imaging/pixels.dart';

/// Um quadro recortado da sprite sheet.
@immutable
class SpriteFrame {
  const SpriteFrame({
    required this.index,
    required this.width,
    required this.height,
    required this.pngBytes,
    this.contentMask,
  });

  /// Posição na ordem de leitura da grade.
  final int index;

  final int width;
  final int height;

  /// PNG codificado, pronto para `Image.memory`.
  final Uint8List pngBytes;

  /// Um byte por pixel: 1 onde há sprite, 0 onde é fundo. `null` trata o
  /// quadro inteiro como sprite.
  final Uint8List? contentMask;

  /// Menor retângulo com sprite dentro de [area]. `null` se não houver.
  PixelRect? contentBoundsIn(PixelRect area) {
    final mask = contentMask;
    if (mask == null) return area;
    var minX = area.right;
    var minY = area.bottom;
    var maxX = -1;
    var maxY = -1;
    for (var y = area.top; y < area.bottom; y++) {
      for (var x = area.left; x < area.right; x++) {
        if (mask[y * width + x] == 0) continue;
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        maxY = y;
      }
    }
    if (maxX < 0) return null;
    return (
      left: minX,
      top: minY,
      width: maxX - minX + 1,
      height: maxY - minY + 1,
    );
  }
}
