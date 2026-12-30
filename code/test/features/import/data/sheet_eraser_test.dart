import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/features/import/data/sheet_eraser.dart';
import 'package:spriteflow/features/import/domain/eraser_stroke.dart';

const _strokes = [
  EraserStroke(points: [(x: 1, y: 1), (x: 1, y: 6)], size: 3),
  EraserStroke(points: [(x: 1, y: 4), (x: 30, y: 4)], size: 2, color: 0x12AB34),
];

img.Image _sheet(int channels) {
  final sheet = img.Image(width: 12, height: 9, numChannels: channels);
  for (final p in sheet) {
    p.setRgba(p.x * 20, p.y * 20, 90, channels == 4 && p.x.isOdd ? 60 : 255);
  }
  return sheet;
}

/// Só os pixels dos traços mudam em relação a [before].
void _expectErased(img.Image before, img.Image after) {
  final [clear, paint] = _strokes.map(StrokeCoverage.of).toList();
  expect((after.width, after.height), (before.width, before.height));
  for (final p in after) {
    final point = (x: p.x, y: p.y);
    final old = before.getPixel(p.x, p.y);
    expect(
      (p.r, p.g, p.b, p.a),
      paint.contains(point)
          ? (0x12, 0xAB, 0x34, 255)
          : clear.contains(point)
          ? (0, 0, 0, 0)
          : (old.r, old.g, old.b, old.a),
      reason: '$point',
    );
  }
}

void main() {
  for (final channels in [3, 4]) {
    test('PNG com $channels canais', () async {
      final sheet = _sheet(channels);
      final bytes = await eraseSheet(img.encodePng(sheet), _strokes);
      _expectErased(sheet, img.decodePng(bytes)!);
    });
  }

  test('PNG com paleta', () async {
    final png = img.encodePng(img.quantize(_sheet(3), numberOfColors: 8));
    final before = img
        .decodePng(png)!
        .convert(format: img.Format.uint8, numChannels: 4);
    final bytes = await eraseSheet(png, _strokes);
    _expectErased(before, img.decodePng(bytes)!);
  });

  test('JPG', () async {
    final jpg = img.encodeJpg(_sheet(3));
    final bytes = await eraseSheet(jpg, _strokes);
    _expectErased(img.decodeJpg(jpg)!, img.decodePng(bytes)!);
  });
}
