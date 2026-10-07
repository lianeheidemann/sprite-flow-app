import 'package:flutter/foundation.dart';
import 'package:opencv_dart/opencv.dart' as cv;

import '../domain/slice_spec.dart';
import '../domain/sprite_slicer.dart';

/// Recorta a folha com OpenCV.
///
/// Decodifica com `IMREAD_UNCHANGED` para preservar o canal alfa — sem isso a
/// transparência da sprite sheet vira preto. As variantes `...Async` do
/// dartcv rodam na thread pool nativa, então a UI não trava.
class OpenCvSpriteSlicer implements SpriteSlicer {
  const OpenCvSpriteSlicer();

  @override
  Future<List<SpriteFrame>> slice(
    Uint8List sheetPngBytes,
    SliceSpec spec,
  ) async {
    final folha = await cv.imdecodeAsync(sheetPngBytes, cv.IMREAD_UNCHANGED);
    try {
      if (folha.isEmpty) {
        throw const SliceException('a folha não pôde ser decodificada');
      }

      final quadros = <SpriteFrame>[];
      for (var i = 0; i < spec.frameCount; i++) {
        final r = spec.frameRect(i, folha.cols, folha.rows);
        if (r.width <= 0 || r.height <= 0) {
          throw SliceException('o quadro $i ficou sem área');
        }

        final vista = folha.region(cv.Rect(r.left, r.top, r.width, r.height));
        try {
          // `region` devolve uma vista sobre a folha; o clone solta o recorte
          // dela antes de codificar.
          final recorte = vista.clone();
          try {
            final (ok, png) = await cv.imencodeAsync('.png', recorte);
            if (!ok) throw SliceException('o quadro $i não pôde virar PNG');
            quadros.add(
              SpriteFrame(
                index: i,
                width: r.width,
                height: r.height,
                pngBytes: png,
              ),
            );
          } finally {
            recorte.dispose();
          }
        } finally {
          vista.dispose();
        }
      }
      return quadros;
    } finally {
      folha.dispose();
    }
  }
}

class SliceException implements Exception {
  const SliceException(this.message);

  final String message;

  @override
  String toString() => 'SliceException: $message';
}
