import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/grid/domain/content_reader.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_cut.dart';
import 'package:spriteflow/features/grid/domain/sprite_frame.dart';
import 'package:spriteflow/features/grid/domain/sprite_slicer.dart';

/// Recorta a folha com o pacote `image`, em Dart puro.
///
/// O canal alfa é preservado, inclusive em PNG com paleta. O trabalho roda em
/// outro isolate, então a UI não trava.
class ImageSpriteSlicer implements SpriteSlicer {
  const ImageSpriteSlicer();

  @override
  Future<List<SpriteFrame>> slice(
    Uint8List sheetBytes,
    SliceSpec spec, {
    int cutPadding = 0,
  }) => compute(_sliceSheet, (
    bytes: sheetBytes,
    spec: spec,
    cutPadding: cutPadding,
  ));
}

List<SpriteFrame> _sliceSheet(
  ({Uint8List bytes, SliceSpec spec, int cutPadding}) request,
) {
  final (:bytes, :spec, :cutPadding) = request;
  final sheet = _decode(bytes);

  final reader = _Sheet(sheet);

  final frames = <SpriteFrame>[];
  for (var i = 0; i < spec.frameCount; i++) {
    final r = spec.frameRect(i, sheet.width, sheet.height);
    if (r.width <= 0 || r.height <= 0) {
      throw SliceException('o quadro $i ficou sem área');
    }

    final cropped = cutPadding > 0
        ? reader.cut(r, cutPadding)
        : img.copyCrop(
            sheet,
            x: r.left,
            y: r.top,
            width: r.width,
            height: r.height,
          );
    frames.add(
      SpriteFrame(
        index: i,
        width: cropped.width,
        height: cropped.height,
        pngBytes: img.encodePng(cropped),
        contentMask: reader.contentOf(cropped),
      ),
    );
  }
  return frames;
}

Uint8List _rgba(img.Image image) =>
    image.convert(format: img.Format.uint8, numChannels: 4).toUint8List();

/// A folha em RGBA, lida uma vez só para todos os quadros.
class _Sheet {
  _Sheet(img.Image sheet)
    : _pixels = (rgba: _rgba(sheet), width: sheet.width, height: sheet.height);

  final SheetPixels _pixels;
  late final _reader = ContentReader(_pixels);

  /// Onde há sprite em [recorte], pelo mesmo critério da detecção da grade.
  Uint8List contentOf(img.Image cropped) => _reader.maskOf(_rgba(cropped));

  img.Image cut(PixelRect cell, int padding) {
    final frame = cutSprite(_pixels, _reader, cell, padding);
    return img.Image.fromBytes(
      width: frame.width,
      height: frame.height,
      bytes: frame.rgba.buffer,
      numChannels: 4,
    );
  }
}

img.Image _decode(Uint8List bytes) {
  img.Image? sheet;
  try {
    // Pela assinatura, não pela extensão, que pode estar errada.
    // No PNG, só o primeiro quadro: num APNG, os demais não são da folha.
    sheet = img.JpegDecoder().isValidFile(bytes)
        ? img.decodeJpg(bytes)
        : img.decodePng(bytes, frame: 0);
  } on Object {
    // Arquivo corrompido: o decoder pode lançar em vez de devolver null.
    sheet = null;
  }
  if (sheet == null) {
    throw const SliceException('a folha não pôde ser decodificada');
  }
  return sheet;
}

class SliceException implements Exception {
  const SliceException(this.message);

  final String message;

  @override
  String toString() => 'SliceException: $message';
}
