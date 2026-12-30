import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';

/// Monta uma folha sintética: fundo uniforme com um bloco opaco centralizado
/// em cada célula da grade.
SheetPixels buildPixels({
  required int width,
  required int height,
  required int columns,
  required int rows,
  required (int, int, int, int) background,
  int blockWidth = 18,
  int blockHeight = 24,
}) {
  final rgba = Uint8List(width * height * 4);
  for (var i = 0; i < width * height; i++) {
    rgba[i * 4] = background.$1;
    rgba[i * 4 + 1] = background.$2;
    rgba[i * 4 + 2] = background.$3;
    rgba[i * 4 + 3] = background.$4;
  }

  final cellWidth = width ~/ columns;
  final cellHeight = height ~/ rows;
  for (var r = 0; r < rows; r++) {
    for (var c = 0; c < columns; c++) {
      final x0 = c * cellWidth + (cellWidth - blockWidth) ~/ 2;
      final y0 = r * cellHeight + (cellHeight - blockHeight) ~/ 2;
      for (var y = y0; y < y0 + blockHeight; y++) {
        for (var x = x0; x < x0 + blockWidth; x++) {
          final i = (y * width + x) * 4;
          rgba[i] = 220;
          rgba[i + 1] = 60;
          rgba[i + 2] = 60;
          rgba[i + 3] = 255;
        }
      }
    }
  }
  return (rgba: rgba, width: width, height: height);
}

void main() {
  group('detectGridSync', () {
    test('acha 4 x 4 numa folha de fundo cinza opaco', () {
      final detection = detectGridSync(
        buildPixels(
          width: 296,
          height: 200,
          columns: 4,
          rows: 4,
          background: (128, 128, 128, 255),
        ),
      );

      expect(detection, isNotNull);
      expect(detection!.spec.columns, 4);
      expect(detection.spec.rows, 4);
    });

    test('acha 4 x 4 numa folha de fundo transparente', () {
      final detection = detectGridSync(
        buildPixels(
          width: 296,
          height: 200,
          columns: 4,
          rows: 4,
          background: (0, 0, 0, 0),
        ),
      );

      expect(detection?.spec.columns, 4);
      expect(detection?.spec.rows, 4);
    });

    test('o chute leva a quadros de 74 x 50, como o chip do Figma anuncia', () {
      final detection = detectGridSync(
        buildPixels(
          width: 296,
          height: 200,
          columns: 4,
          rows: 4,
          background: (128, 128, 128, 255),
        ),
      )!;

      final spec = detection.spec;
      final size = spec.frameSizeIn(296, 200);

      expect(spec.frameCount, 16);
      expect(size.width, 74);
      expect(size.height, 50);
    });

    test('um fundo opaco com ruído leve continua sendo fundo', () {
      final sheet = buildPixels(
        width: 296,
        height: 200,
        columns: 4,
        rows: 4,
        background: (128, 128, 128, 255),
      );
      for (var i = 0; i < 296 * 200; i += 7) {
        if (sheet.rgba[i * 4] == 128) sheet.rgba[i * 4] = 148;
      }

      final detection = detectGridSync(sheet);

      expect(detection?.spec, const SliceSpec(columns: 4, rows: 4));
      expect(detection?.confidence, DetectionConfidence.high);
    });

    test('desiste quando a folha é toda fundo', () {
      expect(
        detectGridSync((rgba: Uint8List(40 * 40 * 4), width: 40, height: 40)),
        isNull,
      );
    });

    test('uma única coluna continua sendo 1 x 1', () {
      final detection = detectGridSync(
        buildPixels(
          width: 64,
          height: 64,
          columns: 1,
          rows: 1,
          background: (0, 0, 0, 0),
          blockWidth: 20,
          blockHeight: 20,
        ),
      );

      expect(detection?.spec.columns, 1);
      expect(detection?.spec.rows, 1);
    });
  });

  group('SliceSpec', () {
    const spec = SliceSpec(columns: 4, rows: 4);

    test('divide 296 x 200 em 16 quadros de 74 x 50', () {
      expect(spec.frameSizeIn(296, 200), (width: 74, height: 50));
      expect(spec.frameCount, 16);
    });

    test('os quadros seguem a ordem de leitura', () {
      expect(spec.frameRect(0, 296, 200), (
        left: 0,
        top: 0,
        width: 74,
        height: 50,
      ));
      expect(spec.frameRect(4, 296, 200), (
        left: 0,
        top: 50,
        width: 74,
        height: 50,
      ));
      expect(spec.frameRect(15, 296, 200), (
        left: 222,
        top: 150,
        width: 74,
        height: 50,
      ));
    });

    test('margem e espaçamento encolhem o quadro', () {
      const adjusted = SliceSpec(
        columns: 4,
        rows: 4,
        margin: 2,
        spacingX: 4,
        spacingY: 4,
      );
      // 296 - 2*2 = 292 de área; menos 3 calhas de 4 = 280; / 4 = 70.
      expect(adjusted.frameSizeIn(296, 200).width, 70);
      expect(adjusted.frameRect(0, 296, 200).left, 2);
      expect(adjusted.frameRect(1, 296, 200).left, 2 + 70 + 4);
    });

    test('as bordas por lado se somam à margem', () {
      const bordered = SliceSpec(columns: 2, rows: 1, margin: 1, insetLeft: 9);
      expect(bordered.frameRect(0, 100, 50).left, 10);
    });

    test('fitsIn reprova um ajuste que zera o quadro', () {
      expect(const SliceSpec(columns: 4, rows: 4).fitsIn(296, 200), isTrue);
      expect(
        const SliceSpec(columns: 4, rows: 4, margin: 150).fitsIn(296, 200),
        isFalse,
      );
    });

    test('as guias caem entre os quadros', () {
      List<int> cuts(List<({int start, int end})> gaps) => [
        for (final v in gaps) ...{v.start, v.end},
      ];
      expect(cuts(spec.columnGaps(296, 200)), [74, 148, 222]);
      expect(cuts(spec.rowGaps(296, 200)), [50, 100, 150]);
    });

    test('o espaçamento abre um vão entre os quadros', () {
      const spec = SliceSpec(columns: 6, rows: 2, spacingX: 60, spacingY: 60);
      final columns = spec.columnGaps(2172, 724);
      expect(columns, hasLength(5));
      expect(columns.first, (start: 312, end: 372));
      expect([for (final v in columns) v.end - v.start], everyElement(60));
      expect(spec.rowGaps(2172, 724), [(start: 332, end: 392)]);
    });

    test('o limite do espaçamento é o último valor que cabe', () {
      const spec = SliceSpec(columns: 6, rows: 2);
      final limit = spec.maxSpacingIn(2172, 724);
      expect(limit, 433);
      SliceSpec withSettings(int v) => spec.copyWith(spacingX: v, spacingY: v);
      expect(withSettings(limit).fitsIn(2172, 724), isTrue);
      expect(withSettings(limit + 1).fitsIn(2172, 724), isFalse);
      expect(const SliceSpec(columns: 1, rows: 1).maxSpacingIn(2172, 724), 0);
    });
  });
}
