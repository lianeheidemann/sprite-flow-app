import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/features/import/data/sheet_cropper.dart';

void main() {
  const area = (left: 3, top: 2, width: 5, height: 4);

  test('fica só a área pedida, com a transparência', () async {
    final sheet = img.Image(width: 12, height: 9, numChannels: 4);
    for (final p in sheet) {
      p.setRgba(p.x * 20, p.y * 20, 7, p.x.isEven ? 255 : 40);
    }
    final cropped = img.decodePng(await cropSheet(img.encodePng(sheet), area))!;
    expect((cropped.width, cropped.height), (5, 4));
    for (final p in cropped) {
      final from = sheet.getPixel(p.x + 3, p.y + 2);
      expect((p.r, p.g, p.b, p.a), (from.r, from.g, from.b, from.a));
    }
  });

  test('um JPG vira PNG', () async {
    final sheet = img.Image(width: 12, height: 9);
    final bytes = await cropSheet(img.encodeJpg(sheet), area);
    expect(img.PngDecoder().isValidFile(bytes), isTrue);
  });

  test('um arquivo ilegível é um erro', () async {
    await expectLater(
      cropSheet(Uint8List.fromList([1, 2, 3]), area),
      throwsA(anything),
    );
  });
}
