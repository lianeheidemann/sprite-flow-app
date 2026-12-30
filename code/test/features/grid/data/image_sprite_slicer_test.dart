import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/features/grid/data/image_sprite_slicer.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';

import '../../../helpers/test_sheets.dart';

const _slicer = ImageSpriteSlicer();

/// Folha em que cada pixel guarda a própria posição: vermelho é a coluna,
/// verde é a linha e o alfa varia, com pixels totalmente transparentes.
Uint8List _sheet(int width, int height) {
  final sheet = img.Image(width: width, height: height, numChannels: 4);
  for (final p in sheet) {
    p.setRgba(p.x, p.y, 200, _alpha(p.x, p.y));
  }
  return img.encodePng(sheet);
}

int _alpha(int x, int y) => ((x + y) % 4) * 85;

void _check(Uint8List png, {required int left, required int top}) {
  final frame = img.decodePng(png)!;
  for (final p in frame) {
    final x = left + p.x;
    final y = top + p.y;
    expect((p.r, p.g, p.b, p.a), (x, y, 200, _alpha(x, y)));
  }
}

void main() {
  test(
    'recorta em ordem de leitura, com os pixels e o alfa intactos',
    () async {
      final frames = await _slicer.slice(
        _sheet(12, 6),
        const SliceSpec(columns: 3, rows: 2),
      );

      expect(frames.map((q) => q.index), [0, 1, 2, 3, 4, 5]);
      for (final q in frames) {
        expect((q.width, q.height), (4, 3));
        final png = img.decodePng(q.pngBytes)!;
        expect((png.width, png.height), (4, 3));
        _check(q.pngBytes, left: q.index % 3 * 4, top: q.index ~/ 3 * 3);
      }
    },
  );

  test('respeita margem, espaçamento e bordas', () async {
    const spec = SliceSpec(
      columns: 2,
      rows: 2,
      margin: 1,
      spacingX: 2,
      spacingY: 1,
      insetLeft: 3,
      insetTop: 1,
      insetRight: 1,
    );
    final frames = await _slicer.slice(_sheet(20, 15), spec);

    expect(frames, hasLength(4));
    for (final q in frames) {
      final r = spec.frameRect(q.index, 20, 15);
      expect((q.width, q.height), (r.width, r.height));
      _check(q.pngBytes, left: r.left, top: r.top);
    }
  });

  test('com folga, cada quadro leva o sprite inteiro e só ele', () async {
    final frames = await _slicer.slice(
      img.encodePng(buildOverlappingSheet()),
      const SliceSpec(columns: 4, rows: 2),
      cutPadding: 6,
    );

    expect(frames, hasLength(8));
    for (final q in frames) {
      expect((q.width, q.height), (72, 92));
      final png = img.decodePng(q.pngBytes)!;
      // Corpo 30 x 20 e duas asas de 21 x 5. Nas colunas das pontas, a folha
      // já corta 6 x 5 de uma das asas.
      final atTip = q.index % 4 == 0 || q.index % 4 == 3;
      expect(
        png.where((p) => p.a > 0),
        hasLength(30 * 20 + 2 * 21 * 5 - (atTip ? 6 * 5 : 0)),
      );
    }
  });

  test('preserva a transparência de PNG com paleta', () async {
    final sheet = img.Image(
      width: 4,
      height: 2,
      numChannels: 4,
      withPalette: true,
    );
    sheet.palette!
      ..setRgba(0, 0, 0, 0, 0)
      ..setRgba(1, 255, 0, 0, 255);
    for (final p in sheet) {
      p.index = p.x < 2 ? 0 : 1;
    }
    final bytes = img.encodePng(sheet);
    expect(img.decodePng(bytes)!.hasPalette, isTrue);

    final frames = await _slicer.slice(
      bytes,
      const SliceSpec(columns: 2, rows: 1),
    );

    final empty = img.decodePng(frames[0].pngBytes)!;
    final full = img.decodePng(frames[1].pngBytes)!;
    expect(empty.every((p) => p.a == 0), isTrue);
    expect(full.every((p) => p.r == 255 && p.g == 0 && p.a == 255), isTrue);
  });

  test('arquivo que não é PNG vira SliceException', () {
    expect(
      _slicer.slice(
        Uint8List.fromList([1, 2, 3]),
        const SliceSpec(columns: 1, rows: 1),
      ),
      throwsA(isA<SliceException>()),
    );
  });

  test('PNG truncado vira SliceException', () {
    final bytes = _sheet(12, 6);
    expect(
      _slicer.slice(
        Uint8List.sublistView(bytes, 0, 40),
        const SliceSpec(columns: 1, rows: 1),
      ),
      throwsA(isA<SliceException>()),
    );
  });

  test('quadro sem área vira SliceException', () {
    expect(
      _slicer.slice(_sheet(4, 4), const SliceSpec(columns: 8, rows: 1)),
      throwsA(isA<SliceException>()),
    );
  });
}
