import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';

/// Monta uma folha sintética: fundo uniforme com um bloco opaco centralizado
/// em cada célula da grade.
SheetPixels folha({
  required int width,
  required int height,
  required int columns,
  required int rows,
  required (int, int, int, int) fundo,
  int blocoW = 18,
  int blocoH = 24,
}) {
  final rgba = Uint8List(width * height * 4);
  for (var i = 0; i < width * height; i++) {
    rgba[i * 4] = fundo.$1;
    rgba[i * 4 + 1] = fundo.$2;
    rgba[i * 4 + 2] = fundo.$3;
    rgba[i * 4 + 3] = fundo.$4;
  }

  final celulaW = width ~/ columns;
  final celulaH = height ~/ rows;
  for (var r = 0; r < rows; r++) {
    for (var c = 0; c < columns; c++) {
      final x0 = c * celulaW + (celulaW - blocoW) ~/ 2;
      final y0 = r * celulaH + (celulaH - blocoH) ~/ 2;
      for (var y = y0; y < y0 + blocoH; y++) {
        for (var x = x0; x < x0 + blocoW; x++) {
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
      final chute = detectGridSync(
        folha(
          width: 296,
          height: 200,
          columns: 4,
          rows: 4,
          fundo: (128, 128, 128, 255),
        ),
      );

      expect(chute, isNotNull);
      expect(chute!.spec.columns, 4);
      expect(chute.spec.rows, 4);
    });

    test('acha 4 x 4 numa folha de fundo transparente', () {
      final chute = detectGridSync(
        folha(
          width: 296,
          height: 200,
          columns: 4,
          rows: 4,
          fundo: (0, 0, 0, 0),
        ),
      );

      expect(chute?.spec.columns, 4);
      expect(chute?.spec.rows, 4);
    });

    test('o chute leva a quadros de 74 x 50, como o chip do Figma anuncia', () {
      final chute = detectGridSync(
        folha(
          width: 296,
          height: 200,
          columns: 4,
          rows: 4,
          fundo: (128, 128, 128, 255),
        ),
      )!;

      final spec = chute.spec;
      final tamanho = spec.frameSizeIn(296, 200);

      expect(spec.frameCount, 16);
      expect(tamanho.width, 74);
      expect(tamanho.height, 50);
    });

    test('um fundo opaco com ruído leve continua sendo fundo', () {
      final sheet = folha(
        width: 296,
        height: 200,
        columns: 4,
        rows: 4,
        fundo: (128, 128, 128, 255),
      );
      for (var i = 0; i < 296 * 200; i += 7) {
        if (sheet.rgba[i * 4] == 128) sheet.rgba[i * 4] = 148;
      }

      final chute = detectGridSync(sheet);

      expect(chute?.spec, const SliceSpec(columns: 4, rows: 4));
      expect(chute?.confidence, DetectionConfidence.high);
    });

    test('desiste quando a folha é toda fundo', () {
      expect(
        detectGridSync((rgba: Uint8List(40 * 40 * 4), width: 40, height: 40)),
        isNull,
      );
    });

    test('uma única coluna continua sendo 1 x 1', () {
      final chute = detectGridSync(
        folha(
          width: 64,
          height: 64,
          columns: 1,
          rows: 1,
          fundo: (0, 0, 0, 0),
          blocoW: 20,
          blocoH: 20,
        ),
      );

      expect(chute?.spec.columns, 1);
      expect(chute?.spec.rows, 1);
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
      const comAjuste = SliceSpec(
        columns: 4,
        rows: 4,
        margin: 2,
        spacingX: 4,
        spacingY: 4,
      );
      // 296 - 2*2 = 292 de área; menos 3 calhas de 4 = 280; / 4 = 70.
      expect(comAjuste.frameSizeIn(296, 200).width, 70);
      expect(comAjuste.frameRect(0, 296, 200).left, 2);
      expect(comAjuste.frameRect(1, 296, 200).left, 2 + 70 + 4);
    });

    test('as bordas por lado se somam à margem', () {
      const comBorda = SliceSpec(columns: 2, rows: 1, margin: 1, insetLeft: 9);
      expect(comBorda.frameRect(0, 100, 50).left, 10);
    });

    test('fitsIn reprova um ajuste que zera o quadro', () {
      expect(const SliceSpec(columns: 4, rows: 4).fitsIn(296, 200), isTrue);
      expect(
        const SliceSpec(columns: 4, rows: 4, margin: 150).fitsIn(296, 200),
        isFalse,
      );
    });

    test('as guias caem entre os quadros', () {
      List<int> cortes(List<({int start, int end})> vaos) => [
        for (final v in vaos) ...{v.start, v.end},
      ];
      expect(cortes(spec.columnGaps(296, 200)), [74, 148, 222]);
      expect(cortes(spec.rowGaps(296, 200)), [50, 100, 150]);
    });

    test('o espaçamento abre um vão entre os quadros', () {
      const spec = SliceSpec(columns: 6, rows: 2, spacingX: 60, spacingY: 60);
      final colunas = spec.columnGaps(2172, 724);
      expect(colunas, hasLength(5));
      expect(colunas.first, (start: 312, end: 372));
      expect([for (final v in colunas) v.end - v.start], everyElement(60));
      expect(spec.rowGaps(2172, 724), [(start: 332, end: 392)]);
    });

    test('o limite do espaçamento é o último valor que cabe', () {
      const spec = SliceSpec(columns: 6, rows: 2);
      final limite = spec.maxSpacingIn(2172, 724);
      expect(limite, 433);
      SliceSpec com(int v) => spec.copyWith(spacingX: v, spacingY: v);
      expect(com(limite).fitsIn(2172, 724), isTrue);
      expect(com(limite + 1).fitsIn(2172, 724), isFalse);
      expect(const SliceSpec(columns: 1, rows: 1).maxSpacingIn(2172, 724), 0);
    });
  });
}
