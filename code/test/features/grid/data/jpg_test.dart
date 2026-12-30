import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/features/grid/data/image_sprite_slicer.dart';
import 'package:spriteflow/features/grid/data/sheet_pixels_reader.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/import/data/file_picker_sprite_sheet_source.dart';

/// Folha 3 × 2 de células de 80 px: fundo branco e um quadrado por célula.
img.Image _sheet() {
  final sheet = img.Image(width: 240, height: 160);
  img.fill(sheet, color: img.ColorRgb8(255, 255, 255));
  for (var i = 0; i < 6; i++) {
    final x = i % 3 * 80 + 20;
    final y = i ~/ 3 * 80 + 20;
    img.fillRect(
      sheet,
      x1: x,
      y1: y,
      x2: x + 39,
      y2: y + 39,
      color: img.ColorRgb8(30 * i, 60, 200),
    );
  }
  return sheet;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> check(Uint8List jpg, {int columns = 3, int rows = 2}) async {
    final (width, height) = await decodeImageSize(jpg);
    expect((width, height), (columns * 80, rows * 80));

    final pixels = await readSheetPixels(jpg);
    final spec = (await detectGrid(pixels))!.spec;
    expect((spec.columns, spec.rows), (columns, rows));

    // O recorte lê o arquivo com outro decodificador: tem de ver a mesma folha.
    final frames = await const ImageSpriteSlicer().slice(jpg, spec);
    expect(frames, hasLength(6));
    for (final q in frames) {
      final r = spec.frameRect(q.index, width, height);
      final frame = img.decodePng(q.pngBytes)!;
      expect((frame.width, frame.height), (r.width, r.height));
      for (final (x, y) in [(5, 5), (40, 40)]) {
        final p = frame.getPixel(x, y);
        final i = ((r.top + y) * width + r.left + x) * 4;
        expect(p.r, closeTo(pixels.rgba[i], 8));
        expect(p.g, closeTo(pixels.rgba[i + 1], 8));
        expect(p.b, closeTo(pixels.rgba[i + 2], 8));
      }
      // O fundo não conta como sprite; o quadrado conta.
      expect(q.contentMask![5 * frame.width + 5], 0);
      expect(q.contentMask![40 * frame.width + 40], 1);
    }
  }

  test('um JPG é lido, dividido e recortado', () async {
    await check(img.encodeJpg(_sheet(), quality: 80));
  });

  test('um JPG em tons de cinza também', () async {
    await check(img.encodeJpg(img.grayscale(_sheet()).convert(numChannels: 1)));
  });

  test('a rotação guardada no JPG vale na grade e no recorte', () async {
    final sheet = _sheet();
    sheet.exif.imageIfd.orientation = 6; // girar 90° ao mostrar
    await check(img.encodeJpg(sheet), columns: 2, rows: 3);
  });

  test('um JPG cortado no meio não vira quadro', () async {
    final jpg = img.encodeJpg(_sheet());
    await expectLater(
      decodeImageSize(Uint8List.sublistView(jpg, 0, 40)),
      throwsA(anything),
    );
  });
}
