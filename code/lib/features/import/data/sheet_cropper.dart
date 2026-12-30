import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/core/imaging/sheet_decoder.dart';

/// Devolve só [area] da imagem de [bytes], em PNG, com a transparência
/// preservada. Roda em outro isolate.
Future<Uint8List> cropSheet(Uint8List bytes, PixelRect area) =>
    compute(_crop, (bytes: bytes, area: area));

Uint8List _crop(({Uint8List bytes, PixelRect area}) request) {
  final (:bytes, :area) = request;
  final sheet = decodeSheet(bytes);
  if (sheet == null) {
    throw const FormatException('a folha não pôde ser decodificada');
  }
  return img.encodePng(
    img.copyCrop(
      sheet,
      x: area.left,
      y: area.top,
      width: area.width,
      height: area.height,
    ),
  );
}
