import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../domain/slice_spec.dart';
import '../domain/sprite_slicer.dart';

/// Recorta a folha com o pacote `image`, em Dart puro.
///
/// O canal alfa é preservado, inclusive em PNG com paleta. O trabalho roda em
/// outro isolate, então a UI não trava.
class ImageSpriteSlicer implements SpriteSlicer {
  const ImageSpriteSlicer();

  @override
  Future<List<SpriteFrame>> slice(Uint8List sheetPngBytes, SliceSpec spec) =>
      compute(_recortar, (bytes: sheetPngBytes, spec: spec));
}

List<SpriteFrame> _recortar(({Uint8List bytes, SliceSpec spec}) pedido) {
  final (:bytes, :spec) = pedido;
  final folha = _decodificar(bytes);

  final quadros = <SpriteFrame>[];
  for (var i = 0; i < spec.frameCount; i++) {
    final r = spec.frameRect(i, folha.width, folha.height);
    if (r.width <= 0 || r.height <= 0) {
      throw SliceException('o quadro $i ficou sem área');
    }

    final recorte = img.copyCrop(
      folha,
      x: r.left,
      y: r.top,
      width: r.width,
      height: r.height,
    );
    quadros.add(
      SpriteFrame(
        index: i,
        width: r.width,
        height: r.height,
        pngBytes: img.encodePng(recorte),
      ),
    );
  }
  return quadros;
}

img.Image _decodificar(Uint8List bytes) {
  img.Image? folha;
  try {
    // Só o primeiro quadro: num APNG, os demais não fazem parte da folha.
    folha = img.decodePng(bytes, frame: 0);
  } on Object {
    // Arquivo corrompido: o decoder pode lançar em vez de devolver null.
    folha = null;
  }
  if (folha == null) {
    throw const SliceException('a folha não pôde ser decodificada');
  }
  return folha;
}

class SliceException implements Exception {
  const SliceException(this.message);

  final String message;

  @override
  String toString() => 'SliceException: $message';
}
