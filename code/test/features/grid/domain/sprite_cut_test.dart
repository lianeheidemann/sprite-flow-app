import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/grid/domain/content_reader.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_cut.dart';
import 'package:spriteflow/features/grid/domain/sprite_islands.dart';

import '../../../helpers/test_sheets.dart';

/// O quadro recortado de [cell] com folga [padding].
SheetPixels _cut(img.Image image, PixelRect cell, int padding) {
  final pixels = pixelsOf(image);
  return cutSprite(pixels, ContentReader(pixels), cell, padding);
}

/// RGBA do pixel ([x], [y]) do quadro [frame].
List<int> _at(SheetPixels frame, int x, int y) {
  final i = (y * frame.width + x) * 4;
  return frame.rgba.sublist(i, i + 4);
}

int _alpha(SheetPixels frame, int x, int y) => _at(frame, x, y)[3];

void _fill(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2, {
  int alpha = 255,
}) => img.fillRect(
  image,
  x1: x1,
  y1: y1,
  x2: x2,
  y2: y2,
  color: img.ColorRgba8(37, 99, 235, alpha),
);

void main() {
  // Folha como a dos morcegos: asas passam 6 px da célula de 60 × 80.
  final sheet = buildOverlappingSheet();
  const grid = SliceSpec(columns: 4, rows: 2);
  final islands = majorIslands(
    scanContent(ContentReader(pixelsOf(sheet))).islands,
  );
  // Segunda célula da primeira linha.
  const cell = (left: 60, top: 0, width: 60, height: 80);

  group('spriteCutPadding', () {
    test('is how far the sprite that most overflows its cell goes', () {
      expect(
        spriteCutPadding(grid, islands, sheetWidth: 240, sheetHeight: 160),
        6,
      );
    });

    test('is zero when every sprite fits its cell', () {
      final regular = buildSheet(columns: 4, rows: 2, sprite: 30);
      final fitting = majorIslands(
        scanContent(ContentReader(pixelsOf(regular))).islands,
      );

      expect(
        spriteCutPadding(grid, fitting, sheetWidth: 192, sheetHeight: 96),
        0,
      );
    });

    test('is zero when the grid does not match the sprites', () {
      // Uma coluna só: cada célula teria 4 sprites, com folga de meia folha.
      expect(
        spriteCutPadding(
          const SliceSpec(columns: 1, rows: 2),
          islands,
          sheetWidth: 240,
          sheetHeight: 160,
        ),
        0,
      );
    });
  });

  test('frames of a cell are the cell with padding around it', () {
    expect(paddedCell(cell, 6), (left: 54, top: -6, width: 72, height: 92));
  });

  group('cutSprite', () {
    final frame = _cut(sheet, cell, 6);
    // Coordenadas no quadro = no original + (6, 6) - (60, 0).
    int fx(int x) => x - 54;
    int fy(int y) => y + 6;

    test('keeps the whole sprite, wing tips beyond the cell included', () {
      expect(frame.width, 72);
      expect(frame.height, 92);
      // Corpo.
      expect(_alpha(frame, fx(90), fy(40)), 255);
      // Ponta da asa direita, 6 px além da célula (x 120..125).
      expect(_alpha(frame, fx(125), fy(44)), 255);
      // Ponta da asa esquerda, 6 px antes da célula (x 54..59).
      expect(_alpha(frame, fx(54), fy(32)), 255);
    });

    test('removes the pieces of the neighbors', () {
      // Asa esquerda do vizinho da direita, dentro da nossa célula.
      expect(_alpha(frame, fx(116), fy(32)), 0);
      // Asa direita do vizinho da esquerda, dentro da nossa célula.
      expect(_alpha(frame, fx(62), fy(44)), 0);
    });

    test('keeps exactly the pixels of its own island', () {
      final own = islands.firstWhere(
        (island) =>
            island.centerX > 60 && island.centerX < 120 && island.centerY < 80,
      );
      var content = 0;
      for (var i = 3; i < frame.rgba.length; i += 4) {
        if (frame.rgba[i] > 16) {
          content++;
        }
      }
      expect(content, own.mass);
    });

    test('the padding outside the image is transparent', () {
      // A folga de cima (y -6..-1) passa da imagem.
      expect(_at(frame, 30, 0), [0, 0, 0, 0]);
    });

    test('sprites glued across cells keep only the part inside', () {
      // Uma barra metade em cada célula: nenhum dos dois quadros fica com
      // ela inteira, nem perde a sua metade.
      final glued = img.Image(width: 40, height: 20, numChannels: 4);
      _fill(glued, 10, 5, 29, 14);
      const left = (left: 0, top: 0, width: 20, height: 20);

      final cut = _cut(glued, left, 4);

      expect(_alpha(cut, 4 + 19, 4 + 8), 255);
      expect(_alpha(cut, 4 + 20, 4 + 8), 0);
    });

    test('almost transparent edges follow nearby content', () {
      final image = img.Image(width: 40, height: 20, numChannels: 4);
      _fill(image, 5, 5, 21, 14); // sprite da célula, passa 2 px dela
      _fill(image, 26, 5, 35, 14); // vizinho
      _fill(image, 22, 8, 22, 8, alpha: 10); // borda do nosso sprite
      _fill(image, 25, 8, 25, 8, alpha: 10); // borda do vizinho
      _fill(image, 10, 17, 10, 17, alpha: 10); // poeira na célula
      _fill(image, 24, 18, 24, 18, alpha: 10); // poeira na folga
      const left = (left: 0, top: 0, width: 20, height: 20);

      final cut = _cut(image, left, 8);
      int alpha(int x, int y) => _alpha(cut, x + 8, y + 8);

      expect(alpha(21, 10), 255);
      expect(alpha(22, 8), 10);
      expect(alpha(25, 8), 0);
      expect(alpha(26, 8), 0);
      expect(alpha(10, 17), 10);
      expect(alpha(24, 18), 0);
    });

    test('without transparency, removed pixels become the background', () {
      final opaque = img.Image(width: 120, height: 40);
      img.fill(opaque, color: img.ColorRgb8(255, 0, 255));
      final color = img.ColorRgb8(20, 20, 20);
      // Sprite da 1ª célula com asa invadindo a 2ª; sprite da 2ª.
      img.fillRect(opaque, x1: 10, y1: 10, x2: 64, y2: 14, color: color);
      img.fillRect(opaque, x1: 70, y1: 20, x2: 100, y2: 30, color: color);
      const second = (left: 60, top: 0, width: 60, height: 40);

      final cut = _cut(opaque, second, 6);

      // A asa do vizinho vira fundo, e a folga fora da imagem também.
      expect(_at(cut, 6 + 2, 6 + 12), [255, 0, 255, 255]);
      expect(_at(cut, 6 + 65, 6 + 2), [255, 0, 255, 255]);
      expect(_at(cut, 6 + 20, 6 + 25), [20, 20, 20, 255]);
    });
  });
}
