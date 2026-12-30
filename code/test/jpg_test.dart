import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/features/grid/data/image_sprite_slicer.dart';
import 'package:spriteflow/features/grid/data/sheet_pixels_reader.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/import/data/file_picker_sprite_sheet_source.dart';

/// Folha 3 × 2 de células de 80 px: fundo branco e um quadrado por célula.
img.Image _folha() {
  final folha = img.Image(width: 240, height: 160);
  img.fill(folha, color: img.ColorRgb8(255, 255, 255));
  for (var i = 0; i < 6; i++) {
    final x = i % 3 * 80 + 20;
    final y = i ~/ 3 * 80 + 20;
    img.fillRect(
      folha,
      x1: x,
      y1: y,
      x2: x + 39,
      y2: y + 39,
      color: img.ColorRgb8(30 * i, 60, 200),
    );
  }
  return folha;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> confere(Uint8List jpg, {int colunas = 3, int linhas = 2}) async {
    final (largura, altura) = await decodeImageSize(jpg);
    expect((largura, altura), (colunas * 80, linhas * 80));

    final pixels = await readSheetPixels(jpg);
    final spec = (await detectGrid(pixels))!.spec;
    expect((spec.columns, spec.rows), (colunas, linhas));

    // O recorte lê o arquivo com outro decodificador: tem de ver a mesma folha.
    final quadros = await const ImageSpriteSlicer().slice(jpg, spec);
    expect(quadros, hasLength(6));
    for (final q in quadros) {
      final r = spec.frameRect(q.index, largura, altura);
      final quadro = img.decodePng(q.pngBytes)!;
      expect((quadro.width, quadro.height), (r.width, r.height));
      for (final (x, y) in [(5, 5), (40, 40)]) {
        final p = quadro.getPixel(x, y);
        final i = ((r.top + y) * largura + r.left + x) * 4;
        expect(p.r, closeTo(pixels.rgba[i], 8));
        expect(p.g, closeTo(pixels.rgba[i + 1], 8));
        expect(p.b, closeTo(pixels.rgba[i + 2], 8));
      }
      // O fundo não conta como sprite; o quadrado conta.
      expect(q.contentMask![5 * quadro.width + 5], 0);
      expect(q.contentMask![40 * quadro.width + 40], 1);
    }
  }

  test('um JPG é lido, dividido e recortado', () async {
    await confere(img.encodeJpg(_folha(), quality: 80));
  });

  test('um JPG em tons de cinza também', () async {
    await confere(
      img.encodeJpg(img.grayscale(_folha()).convert(numChannels: 1)),
    );
  });

  test('a rotação guardada no JPG vale na grade e no recorte', () async {
    final folha = _folha();
    folha.exif.imageIfd.orientation = 6; // girar 90° ao mostrar
    await confere(img.encodeJpg(folha), colunas: 2, linhas: 3);
  });

  test('um JPG cortado no meio não vira quadro', () async {
    final jpg = img.encodeJpg(_folha());
    await expectLater(
      decodeImageSize(Uint8List.sublistView(jpg, 0, 40)),
      throwsA(anything),
    );
  });
}
