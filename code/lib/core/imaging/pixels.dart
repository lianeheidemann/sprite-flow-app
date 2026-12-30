import 'dart:typed_data';

/// Retângulo em pixels inteiros. Quadro de sprite não tem meio pixel.
typedef PixelRect = ({int left, int top, int width, int height});

extension PixelRectEdges on PixelRect {
  /// Primeira coluna depois do retângulo.
  int get right => left + width;

  /// Primeira linha depois do retângulo.
  int get bottom => top + height;
}

/// Largura e altura, em pixels.
typedef PixelSize = ({int width, int height});

/// Pixels crus de uma imagem, em RGBA, prontos para cruzar a fronteira do
/// isolate.
typedef SheetPixels = ({Uint8List rgba, int width, int height});

/// Se algum ponto da imagem deixa ver o que está atrás.
bool hasTransparency(Uint8List rgba) {
  for (var i = 3; i < rgba.length; i += 4) {
    if (rgba[i] < 255) return true;
  }
  return false;
}
