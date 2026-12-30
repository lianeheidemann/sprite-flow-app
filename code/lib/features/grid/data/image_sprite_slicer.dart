import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/grid/domain/content_reader.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_cut.dart';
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
  }) => compute(_recortar, (
    bytes: sheetBytes,
    spec: spec,
    cutPadding: cutPadding,
  ));
}

List<SpriteFrame> _recortar(
  ({Uint8List bytes, SliceSpec spec, int cutPadding}) pedido,
) {
  final (:bytes, :spec, :cutPadding) = pedido;
  final folha = _decodificar(bytes);

  final leitura = _Folha(folha);

  final quadros = <SpriteFrame>[];
  for (var i = 0; i < spec.frameCount; i++) {
    final r = spec.frameRect(i, folha.width, folha.height);
    if (r.width <= 0 || r.height <= 0) {
      throw SliceException('o quadro $i ficou sem área');
    }

    final recorte = cutPadding > 0
        ? leitura.recortar(r, cutPadding)
        : img.copyCrop(
            folha,
            x: r.left,
            y: r.top,
            width: r.width,
            height: r.height,
          );
    quadros.add(
      SpriteFrame(
        index: i,
        width: recorte.width,
        height: recorte.height,
        pngBytes: img.encodePng(recorte),
        contentMask: leitura.conteudo(recorte),
      ),
    );
  }
  return quadros;
}

Uint8List _rgba(img.Image imagem) =>
    imagem.convert(format: img.Format.uint8, numChannels: 4).toUint8List();

/// A folha em RGBA, lida uma vez só para todos os quadros.
class _Folha {
  _Folha(img.Image folha)
    : _folha = (rgba: _rgba(folha), width: folha.width, height: folha.height);

  final SheetPixels _folha;
  late final _leitor = ContentReader(_folha);

  /// Onde há sprite em [recorte], pelo mesmo critério da detecção da grade.
  Uint8List conteudo(img.Image recorte) => _leitor.maskOf(_rgba(recorte));

  img.Image recortar(PixelRect celula, int folga) {
    final quadro = cutSprite(_folha, _leitor, celula, folga);
    return img.Image.fromBytes(
      width: quadro.width,
      height: quadro.height,
      bytes: quadro.rgba.buffer,
      numChannels: 4,
    );
  }
}

img.Image _decodificar(Uint8List bytes) {
  img.Image? folha;
  try {
    // Pela assinatura, não pela extensão, que pode estar errada.
    // No PNG, só o primeiro quadro: num APNG, os demais não são da folha.
    folha = img.JpegDecoder().isValidFile(bytes)
        ? img.decodeJpg(bytes)
        : img.decodePng(bytes, frame: 0);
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
