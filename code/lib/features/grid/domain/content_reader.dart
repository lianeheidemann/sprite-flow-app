import 'dart:typed_data';

import 'package:spriteflow/core/imaging/pixels.dart';

/// Responde "este pixel é conteúdo?" direto no buffer da folha.
///
/// Com transparência: alfa acima de um limiar. Sem: cor diferente da do canto
/// superior esquerdo (fundo sólido), com tolerância.
///
/// Uma folha de fundo sólido pode ter partes transparentes, apagadas com a
/// borracha. Aí valem os dois: o que é transparente também é fundo.
///
/// Recebe sempre a folha inteira: um pedaço dela não sabe sozinho se a imagem
/// tem transparência nem qual é a cor do fundo.
final class ContentReader {
  factory ContentReader(SheetPixels sheet) {
    final bytes = sheet.rgba;
    final background = hasTransparency(bytes)
        ? _solidBorder(sheet)
        : (bytes[0], bytes[1], bytes[2]);
    return ContentReader._(sheet, background);
  }

  ContentReader._(SheetPixels sheet, (int, int, int)? background)
    : _bytes = sheet.rgba,
      width = sheet.width,
      height = sheet.height,
      usesAlpha = background == null,
      background = background ?? (0, 0, 0);

  static const _alphaThreshold = 16;
  static const _colorTolerance = 24;

  final Uint8List _bytes;
  final int width;
  final int height;

  /// `true` quando o conteúdo é decidido pelo alfa; `false` quando é pela
  /// diferença da cor do fundo.
  final bool usesAlpha;

  /// Cor do fundo (RGB), quando ele é sólido.
  final (int, int, int) background;

  int alphaAt(int x, int y) => _bytes[(y * width + x) * 4 + 3];

  bool at(int x, int y) => _isContent(_bytes, (y * width + x) * 4);

  bool _isContent(Uint8List rgba, int i) =>
      rgba[i + 3] > _alphaThreshold &&
      (usesAlpha || !_isNear(rgba, i, background));

  static bool _isNear(Uint8List rgba, int i, (int, int, int) color) =>
      (rgba[i] - color.$1).abs() <= _colorTolerance &&
      (rgba[i + 1] - color.$2).abs() <= _colorTolerance &&
      (rgba[i + 2] - color.$3).abs() <= _colorTolerance;

  /// A cor opaca que ocupa pelo menos metade da borda da folha, ou `null`.
  static (int, int, int)? _solidBorder(SheetPixels sheet) {
    final (:rgba, :width, :height) = sheet;
    final border = [
      for (var x = 0; x < width; x++) ...[x, (height - 1) * width + x],
      for (var y = 1; y < height - 1; y++) ...[y * width, (y + 1) * width - 1],
    ];
    // A cor mais comum, em faixas largas, para o ruído do JPG não separá-la.
    final colors = <int, ({int first, int count})>{};
    for (final pixel in border) {
      final i = pixel * 4;
      if (rgba[i + 3] < 255) continue;
      final band =
          (rgba[i] >> 4) << 8 | (rgba[i + 1] >> 4) << 4 | rgba[i + 2] >> 4;
      final seen = colors[band];
      colors[band] = (first: seen?.first ?? i, count: (seen?.count ?? 0) + 1);
    }
    if (colors.isEmpty) return null;
    final i = colors.values.reduce((a, b) => b.count > a.count ? b : a).first;
    final color = (rgba[i], rgba[i + 1], rgba[i + 2]);
    final matches = border.where(
      (pixel) => rgba[pixel * 4 + 3] == 255 && _isNear(rgba, pixel * 4, color),
    );
    return matches.length * 2 >= border.length ? color : null;
  }

  /// Quais pixels de [rgba], um pedaço recortado desta folha, são conteúdo.
  /// 1 para sim, 0 para não.
  Uint8List maskOf(Uint8List rgba) {
    final mask = Uint8List(rgba.length ~/ 4);
    for (var p = 0; p < mask.length; p++) {
      if (_isContent(rgba, p * 4)) mask[p] = 1;
    }
    return mask;
  }
}
