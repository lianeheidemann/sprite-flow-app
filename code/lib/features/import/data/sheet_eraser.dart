import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/core/imaging/sheet_decoder.dart';
import 'package:spriteflow/features/import/domain/eraser_stroke.dart';

/// Aplica [strokes], em ordem, na imagem de [bytes]. O resultado é um PNG, e
/// os outros pixels não mudam. Roda em outro isolate.
Future<Uint8List> eraseSheet(Uint8List bytes, List<EraserStroke> strokes) =>
    compute(_erase, (bytes: bytes, strokes: strokes));

Uint8List _erase(({Uint8List bytes, List<EraserStroke> strokes}) request) {
  final decoded = decodeSheet(request.bytes);
  if (decoded == null) {
    throw const FormatException('a folha não pôde ser decodificada');
  }
  final sheet = decoded.convert(format: img.Format.uint8, numChannels: 4);
  for (final stroke in request.strokes) {
    final color = stroke.color;
    final (r, g, b, a) = color == null
        ? (0, 0, 0, 0)
        : (color >> 16 & 0xFF, color >> 8 & 0xFF, color & 0xFF, 0xFF);
    StrokeCoverage.of(stroke).rows.forEach((y, spans) {
      if (y < 0 || y >= sheet.height) return;
      for (final span in spans) {
        final end = math.min(span.end, sheet.width);
        for (var x = math.max(0, span.start); x < end; x++) {
          sheet.setPixelRgba(x, y, r, g, b, a);
        }
      }
    });
  }
  return img.encodePng(sheet);
}
