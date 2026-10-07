import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import '../domain/grid_detector.dart';

/// Converte o PNG da folha em RGBA cru.
///
/// O decode acontece no codec do engine, fora da thread da UI; o resultado é
/// um buffer simples, que atravessa a fronteira do isolate onde a detecção
/// roda.
Future<SheetPixels> readSheetPixels(Uint8List pngBytes) async {
  final codec = await ui.instantiateImageCodec(pngBytes);
  try {
    final frame = await codec.getNextFrame();
    final image = frame.image;
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) {
        throw StateError('não foi possível ler os pixels da folha');
      }
      return (
        rgba: data.buffer.asUint8List(),
        width: image.width,
        height: image.height,
      );
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}
