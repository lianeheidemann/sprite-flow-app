import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/features/grid/domain/axis_layout.dart';
import 'package:spriteflow/features/grid/domain/content_reader.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_cut.dart';
import 'package:spriteflow/features/grid/domain/sprite_islands.dart';

import '../../../helpers/test_sheets.dart';

GridDetection? detectSpriteGrid(img.Image image) =>
    detectGridSync(pixelsOf(image));

void main() {
  group('detectGridSync', () {
    test('uniform 4×2 sheet with transparent padding', () {
      final result = detectSpriteGrid(
        buildSheet(columns: 4, rows: 2, cell: 96, sprite: 60),
      );

      expect(result?.spec, const SliceSpec(columns: 4, rows: 2));
      expect(result?.confidence, DetectionConfidence.high);
    });

    test('tight frames with margin and spacing', () {
      final result = detectSpriteGrid(
        buildSheet(columns: 4, rows: 2, cell: 32, margin: 5, spacing: 3),
      );

      expect(
        result?.spec,
        const SliceSpec(
          columns: 4,
          rows: 2,
          insetLeft: 5,
          insetRight: 5,
          insetTop: 5,
          insetBottom: 5,
          spacingX: 3,
          spacingY: 3,
        ),
      );
      expect(result?.confidence, DetectionConfidence.high);
    });

    test('solid background color instead of transparency', () {
      final result = detectSpriteGrid(
        buildSheet(
          columns: 3,
          rows: 1,
          cell: 40,
          sprite: 24,
          background: img.ColorRgba8(255, 0, 255, 255),
        ),
      );

      expect(result?.spec, const SliceSpec(columns: 3, rows: 1));
      expect(result?.confidence, DetectionConfidence.high);
    });

    test('sprites made of separate parts are not split apart', () {
      final color = img.ColorRgba8(37, 99, 235, 255);
      // Corpo + duas asas soltas (vão de 3 px) em células de 60 px.
      void bat(img.Image sheet, int x, int y, int cell) {
        for (final (x1, x2) in [
          (x + 8, x + 20),
          (x + 24, x + 36),
          (x + 40, x + 52),
        ]) {
          img.fillRect(
            sheet,
            x1: x1,
            y1: y + 20,
            x2: x2,
            y2: y + 40,
            color: color,
          );
        }
      }

      final result = detectSpriteGrid(
        buildSheet(columns: 4, rows: 1, cell: 60, drawSprite: bat),
      );

      expect(result?.spec.columns, 4);
      expect(result?.confidence, DetectionConfidence.high);
    });

    test('a single row of frames', () {
      final result = detectSpriteGrid(
        buildSheet(columns: 5, rows: 1, cell: 32, sprite: 20),
      );

      expect(result?.spec, const SliceSpec(columns: 5, rows: 1));
    });

    test(
      'sizes that do not divide evenly are estimated around the sprites',
      () {
        // 3 sprites de 30 px a cada 50 px, numa imagem de 163 px de largura.
        final sheet = img.Image(width: 163, height: 40, numChannels: 4);
        for (var i = 0; i < 3; i++) {
          img.fillRect(
            sheet,
            x1: 16 + i * 50,
            y1: 5,
            x2: 16 + i * 50 + 29,
            y2: 34,
            color: img.ColorRgba8(0, 0, 0, 255),
          );
        }

        final result = detectSpriteGrid(sheet);

        expect(result?.spec.columns, 3);
        expect(result?.confidence, DetectionConfidence.high);
      },
    );

    test('touching sprites give a low-confidence guess', () {
      final color = img.ColorRgba8(37, 99, 235, 255);
      // Sprites colados lado a lado: nenhum vão vertical entre eles.
      void wide(img.Image sheet, int x, int y, int cell) => img.fillRect(
        sheet,
        x1: x,
        y1: y + 8,
        x2: x + cell - 1,
        y2: y + cell - 9,
        color: color,
      );

      final result = detectSpriteGrid(
        buildSheet(columns: 4, rows: 1, cell: 32, drawSprite: wide),
      );

      expect(result, isNotNull);
      expect(result?.confidence, DetectionConfidence.low);
    });

    test('sprites whose wings reach into the next column are found by '
        'their islands', () {
      // Como a folha dos morcegos: nenhuma coluna vazia, então a projeção
      // sozinha via 1 coluna × 2 linhas.
      final result = detectSpriteGrid(buildOverlappingSheet());

      expect(result?.spec, const SliceSpec(columns: 4, rows: 2));
      expect(result?.confidence, DetectionConfidence.high);
    });

    test('a small detached shadow under each sprite adds no rows', () {
      final color = img.ColorRgba8(37, 99, 235, 255);
      void withShadow(img.Image sheet, int x, int y, int cell) {
        img.fillRect(
          sheet,
          x1: x + 10,
          y1: y + 8,
          x2: x + 37,
          y2: y + 35,
          color: color,
        );
        img.fillRect(
          sheet,
          x1: x + 14,
          y1: y + 40,
          x2: x + 33,
          y2: y + 41,
          color: color,
        );
      }

      final result = detectSpriteGrid(
        buildSheet(columns: 4, rows: 2, drawSprite: withShadow),
      );

      expect(result?.spec.columns, 4);
      expect(result?.spec.rows, 2);
      expect(result?.confidence, DetectionConfidence.high);
    });

    test('islands without a regular step keep the profile result', () {
      // Três sprites separados (B mais baixo, sem encostar em A e C), com
      // centros em x 35, 80 e 160: passo irregular, não é uma grade.
      final sheet = img.Image(width: 200, height: 40, numChannels: 4);
      final color = img.ColorRgba8(0, 0, 0, 255);
      for (final (x1, y1, x2, y2) in [
        (0, 5, 70, 15),
        (60, 20, 100, 30),
        (120, 5, 199, 15),
      ]) {
        img.fillRect(sheet, x1: x1, y1: y1, x2: x2, y2: y2, color: color);
      }
      final scan = scanContent(ContentReader(pixelsOf(sheet)));
      expect(majorIslands(scan.islands), hasLength(3));

      final result = detectSpriteGrid(sheet);

      // A projeção vê dois blocos (A+B e C), como antes.
      expect(result?.spec.columns, 2);
    });

    group('12 sprites in a width that 12 does not divide', () {
      // Medidas de uma folha real, de 800 × 109: um sprite a cada 67 px, com
      // vãos de 2 a 26 px, e um deles bem no meio da imagem.
      const sprites = [
        (2, 67),
        (69, 134),
        (141, 202),
        (208, 269),
        (280, 328),
        (346, 395),
        (418, 462),
        (485, 529),
        (555, 596),
        (622, 664),
        (678, 738),
        (746, 800),
      ];
      final sheet = img.Image(width: 800, height: 109);
      img.fill(sheet, color: img.ColorRgb8(249, 249, 249));
      for (final (start, end) in sprites) {
        img.fillRect(
          sheet,
          x1: start,
          y1: 15,
          x2: end - 1,
          y2: 104,
          color: img.ColorRgb8(30, 60, 90),
        );
      }
      final pixels = pixelsOf(sheet);

      test('each sprite is a frame', () {
        final result = detectGridSync(pixels);

        expect(result?.spec.columns, 12);
        expect(result?.spec.rows, 1);
      });

      test('the cut keeps every sprite whole', () {
        final result = detectGridSync(pixels)!;
        final padding = spriteCutPadding(
          result.spec,
          result.islands,
          sheetWidth: 800,
          sheetHeight: 109,
        );
        final reader = ContentReader(pixels);
        for (final (i, (start, end)) in sprites.indexed) {
          final cell = result.spec.frameRect(i, 800, 109);
          final frame = cutSprite(pixels, reader, cell, padding);
          final content = reader.maskOf(frame.rgba).where((p) => p == 1);
          expect(content, hasLength((end - start) * 90), reason: 'quadro $i');
        }
      });
    });

    test('holes erased in a solid background keep the grid', () {
      // Fundo branco com um leve ruído, como num JPG.
      final sheet = buildSheet(
        columns: 4,
        rows: 2,
        cell: 40,
        sprite: 24,
        background: img.ColorRgba8(250, 250, 250, 255),
      );
      for (final p in sheet) {
        if (p.r == 250) p.r = 250 - (p.x * 7 + p.y * 3) % 6;
      }
      final whole = detectSpriteGrid(sheet);
      expect(whole?.spec, const SliceSpec(columns: 4, rows: 2));

      // Um canto, um vão entre sprites e um pedaço de um sprite.
      for (final (x, y) in [(0, 0), (38, 10), (55, 15)]) {
        img.fillRect(
          sheet,
          x1: x,
          y1: y,
          x2: x + 6,
          y2: y + 6,
          color: img.ColorRgba8(0, 0, 0, 0),
          alphaBlend: false,
        );
      }
      final result = detectSpriteGrid(sheet);
      expect(result?.spec, whole!.spec);
      expect(result?.confidence, DetectionConfidence.high);
      final reader = ContentReader(pixelsOf(sheet));
      expect(reader.usesAlpha, isFalse);
      expect(reader.at(2, 2), isFalse);
      expect(reader.at(57, 17), isFalse);
      expect(reader.at(50, 22), isTrue);
    });

    test('an empty image has nothing to detect', () {
      expect(
        detectSpriteGrid(img.Image(width: 64, height: 64, numChannels: 4)),
        isNull,
      );
    });

    test('works on images with a palette', () {
      final sheet = buildSheet(columns: 2, rows: 2, cell: 32, sprite: 16);
      final indexed = img.quantize(sheet, numberOfColors: 4);

      expect(detectSpriteGrid(indexed)?.spec.frameCount, 4);
    });
  });

  group('contentRuns', () {
    test('finds continuous filled stretches', () {
      final occupied = Uint8List.fromList([0, 1, 1, 0, 0, 1, 0, 1]);

      expect(contentRuns(occupied), [
        (start: 1, end: 3),
        (start: 5, end: 6),
        (start: 7, end: 8),
      ]);
    });
  });

  group('mergeSpriteBlocks', () {
    test('merges small gaps when big gaps clearly separate sprites', () {
      final runs = [
        (start: 0, end: 10),
        (start: 12, end: 20),
        (start: 50, end: 60),
        (start: 62, end: 70),
      ];

      expect(mergeSpriteBlocks(runs), [
        (start: 0, end: 20),
        (start: 50, end: 70),
      ]);
    });

    test('keeps evenly spaced runs apart', () {
      final runs = [
        (start: 0, end: 10),
        (start: 20, end: 30),
        (start: 40, end: 50),
      ];

      expect(mergeSpriteBlocks(runs), runs);
    });
  });
}
