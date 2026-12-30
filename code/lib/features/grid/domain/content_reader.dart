import 'dart:typed_data';

import 'package:spriteflow/core/imaging/pixels.dart';

/// Responde "este pixel é conteúdo?" direto no buffer da folha.
///
/// Com transparência: alfa acima de um limiar. Sem: cor diferente da do canto
/// superior esquerdo (fundo sólido), com tolerância.
///
/// Recebe sempre a folha inteira: um pedaço dela não sabe sozinho se a imagem
/// tem transparência nem qual é a cor do fundo.
final class ContentReader {
  ContentReader(SheetPixels sheet)
    : _bytes = sheet.rgba,
      width = sheet.width,
      height = sheet.height,
      usesAlpha = hasTransparency(sheet.rgba);

  static const _alphaThreshold = 16;
  static const _colorTolerance = 24;

  final Uint8List _bytes;
  final int width;
  final int height;

  /// `true` quando o conteúdo é decidido pelo alfa; `false` quando é pela
  /// diferença da cor do fundo.
  final bool usesAlpha;

  /// Fundo das imagens sem transparência.
  late final int _red = _bytes[0];
  late final int _green = _bytes[1];
  late final int _blue = _bytes[2];

  /// Cor do fundo (RGB) das imagens sem transparência.
  (int, int, int) get background => (_red, _green, _blue);

  int alphaAt(int x, int y) => _bytes[(y * width + x) * 4 + 3];

  bool at(int x, int y) {
    final i = (y * width + x) * 4;
    if (usesAlpha) return _bytes[i + 3] > _alphaThreshold;
    return (_bytes[i] - _red).abs() > _colorTolerance ||
        (_bytes[i + 1] - _green).abs() > _colorTolerance ||
        (_bytes[i + 2] - _blue).abs() > _colorTolerance;
  }

  /// Quais pixels de [rgba], um pedaço recortado desta folha, são conteúdo.
  /// 1 para sim, 0 para não.
  Uint8List maskOf(Uint8List rgba) {
    final mask = Uint8List(rgba.length ~/ 4);
    for (var p = 0; p < mask.length; p++) {
      final i = p * 4;
      final content = usesAlpha
          ? rgba[i + 3] > _alphaThreshold
          : (rgba[i] - _red).abs() > _colorTolerance ||
                (rgba[i + 1] - _green).abs() > _colorTolerance ||
                (rgba[i + 2] - _blue).abs() > _colorTolerance;
      if (content) mask[p] = 1;
    }
    return mask;
  }
}
