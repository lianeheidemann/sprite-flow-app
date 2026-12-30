import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/features/grid/data/image_sprite_slicer.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';

import 'helpers/test_sheets.dart';

const _slicer = ImageSpriteSlicer();

/// Folha em que cada pixel guarda a própria posição: vermelho é a coluna,
/// verde é a linha e o alfa varia, com pixels totalmente transparentes.
Uint8List _folha(int largura, int altura) {
  final folha = img.Image(width: largura, height: altura, numChannels: 4);
  for (final p in folha) {
    p.setRgba(p.x, p.y, 200, _alfa(p.x, p.y));
  }
  return img.encodePng(folha);
}

int _alfa(int x, int y) => ((x + y) % 4) * 85;

void _confere(Uint8List png, {required int left, required int top}) {
  final quadro = img.decodePng(png)!;
  for (final p in quadro) {
    final x = left + p.x;
    final y = top + p.y;
    expect((p.r, p.g, p.b, p.a), (x, y, 200, _alfa(x, y)));
  }
}

void main() {
  test(
    'recorta em ordem de leitura, com os pixels e o alfa intactos',
    () async {
      final quadros = await _slicer.slice(
        _folha(12, 6),
        const SliceSpec(columns: 3, rows: 2),
      );

      expect(quadros.map((q) => q.index), [0, 1, 2, 3, 4, 5]);
      for (final q in quadros) {
        expect((q.width, q.height), (4, 3));
        final png = img.decodePng(q.pngBytes)!;
        expect((png.width, png.height), (4, 3));
        _confere(q.pngBytes, left: q.index % 3 * 4, top: q.index ~/ 3 * 3);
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
    final quadros = await _slicer.slice(_folha(20, 15), spec);

    expect(quadros, hasLength(4));
    for (final q in quadros) {
      final r = spec.frameRect(q.index, 20, 15);
      expect((q.width, q.height), (r.width, r.height));
      _confere(q.pngBytes, left: r.left, top: r.top);
    }
  });

  test('com folga, cada quadro leva o sprite inteiro e só ele', () async {
    final quadros = await _slicer.slice(
      img.encodePng(buildOverlappingSheet()),
      const SliceSpec(columns: 4, rows: 2),
      cutPadding: 6,
    );

    expect(quadros, hasLength(8));
    for (final q in quadros) {
      expect((q.width, q.height), (72, 92));
      final png = img.decodePng(q.pngBytes)!;
      // Corpo 30 x 20 e duas asas de 21 x 5. Nas colunas das pontas, a folha
      // já corta 6 x 5 de uma das asas.
      final naPonta = q.index % 4 == 0 || q.index % 4 == 3;
      expect(
        png.where((p) => p.a > 0),
        hasLength(30 * 20 + 2 * 21 * 5 - (naPonta ? 6 * 5 : 0)),
      );
    }
  });

  test('preserva a transparência de PNG com paleta', () async {
    final folha = img.Image(
      width: 4,
      height: 2,
      numChannels: 4,
      withPalette: true,
    );
    folha.palette!
      ..setRgba(0, 0, 0, 0, 0)
      ..setRgba(1, 255, 0, 0, 255);
    for (final p in folha) {
      p.index = p.x < 2 ? 0 : 1;
    }
    final bytes = img.encodePng(folha);
    expect(img.decodePng(bytes)!.hasPalette, isTrue);

    final quadros = await _slicer.slice(
      bytes,
      const SliceSpec(columns: 2, rows: 1),
    );

    final vazio = img.decodePng(quadros[0].pngBytes)!;
    final cheio = img.decodePng(quadros[1].pngBytes)!;
    expect(vazio.every((p) => p.a == 0), isTrue);
    expect(cheio.every((p) => p.r == 255 && p.g == 0 && p.a == 255), isTrue);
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
    final bytes = _folha(12, 6);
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
      _slicer.slice(_folha(4, 4), const SliceSpec(columns: 8, rows: 1)),
      throwsA(isA<SliceException>()),
    );
  });
}
