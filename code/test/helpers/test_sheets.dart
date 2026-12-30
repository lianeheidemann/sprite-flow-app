import 'package:image/image.dart' as img;
import 'package:spriteflow/features/grid/domain/content_reader.dart';

/// Os pixels de [image] como o app os lê.
SheetPixels pixelsOf(img.Image image) => (
  rgba: image.convert(format: img.Format.uint8, numChannels: 4).toUint8List(),
  width: image.width,
  height: image.height,
);

/// Sprite sheet sintética para testar a detecção.
///
/// Cada célula `cell × cell` recebe um sprite `sprite × sprite` centralizado
/// (ou o desenho de [drawSprite]). Fundo transparente, ou [background] sólido.
img.Image buildSheet({
  required int columns,
  required int rows,
  int cell = 48,
  int? sprite,
  int margin = 0,
  int spacing = 0,
  img.Color? background,
  void Function(img.Image sheet, int x, int y, int cell)? drawSprite,
}) {
  final width = 2 * margin + columns * cell + (columns - 1) * spacing;
  final height = 2 * margin + rows * cell + (rows - 1) * spacing;
  final sheet = img.Image(width: width, height: height, numChannels: 4);
  if (background != null) {
    sheet.clear(background);
  }
  final color = img.ColorRgba8(37, 99, 235, 255);
  final size = sprite ?? cell;
  for (var row = 0; row < rows; row++) {
    for (var column = 0; column < columns; column++) {
      final x = margin + column * (cell + spacing);
      final y = margin + row * (cell + spacing);
      if (drawSprite != null) {
        drawSprite(sheet, x, y, cell);
      } else {
        final inset = (cell - size) ~/ 2;
        img.fillRect(
          sheet,
          x1: x + inset,
          y1: y + inset,
          x2: x + inset + size - 1,
          y2: y + inset + size - 1,
          color: color,
        );
      }
    }
  }
  return sheet;
}

/// Folha de sprites que se invadem: 4 × 2 células de 60 × 80 px, e as
/// asas de cada sprite passam [overflow] px da célula, entrando na coluna do
/// vizinho sem encostar nele (asa esquerda no alto, direita mais embaixo).
/// Nenhuma coluna da imagem fica vazia.
img.Image buildOverlappingSheet({int overflow = 6}) {
  const cellWidth = 60;
  const cellHeight = 80;
  final sheet = img.Image(
    width: cellWidth * 4,
    height: cellHeight * 2,
    numChannels: 4,
  );
  final color = img.ColorRgba8(37, 99, 235, 255);
  for (var row = 0; row < 2; row++) {
    for (var column = 0; column < 4; column++) {
      final x = column * cellWidth;
      final y = row * cellHeight;
      // Corpo.
      img.fillRect(
        sheet,
        x1: x + 15,
        y1: y + 30,
        x2: x + 44,
        y2: y + 49,
        color: color,
      );
      // Asa esquerda, no alto.
      img.fillRect(
        sheet,
        x1: x - overflow,
        y1: y + 30,
        x2: x + 14,
        y2: y + 34,
        color: color,
      );
      // Asa direita, mais embaixo.
      img.fillRect(
        sheet,
        x1: x + 45,
        y1: y + 42,
        x2: x + cellWidth - 1 + overflow,
        y2: y + 46,
        color: color,
      );
    }
  }
  return sheet;
}
