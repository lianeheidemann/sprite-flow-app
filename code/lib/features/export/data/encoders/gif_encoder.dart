import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:spriteflow/features/export/data/encoders/frame_encoder.dart';

/// O GIF tem até 256 cores e não tem meia transparência: uma posição da paleta
/// fica para o transparente, e cada pixel é visível ou não. A paleta é a mesma
/// em todos os quadros, para as cores não piscarem.
Uint8List encodeGif(
  List<img.Image> frames, {
  required int fps,
  required bool loop,
}) {
  const transparent = 255;
  final palette = img.PaletteUint8(256, 4);
  // Só a última posição pode ser transparente: o codificador usa a primeira que
  // encontra, e as que sobram vazias também contariam.
  for (var i = 0; i < transparent; i++) {
    palette.setRgba(i, 0, 0, 0, 255);
  }
  final indexOf = _gifColors(frames, transparent, palette);
  palette.setRgba(transparent, 0, 0, 0, 0);

  final encoder = img.GifEncoder();
  for (final (i, frame) in frames.indexed) {
    final indexed = img.Image(
      width: frame.width,
      height: frame.height,
      numChannels: 1,
      palette: palette,
    );
    final from = frame.toUint8List();
    final to = indexed.toUint8List();
    for (var p = 0; p < to.length; p++) {
      final rgb = _opaqueRgb(from, p * 4);
      to[p] = rgb == null ? transparent : indexOf(rgb);
    }
    encoder.addFrame(indexed, duration: frameDuration(i, fps, 100));
  }
  final bytes = encoder.finish()!;
  if (loop) return bytes;
  // O bloco que manda repetir vem logo depois do cabeçalho de 13 bytes e tem
  // 19. Sem ele, a animação toca uma vez.
  return Uint8List.fromList([...bytes.take(13), ...bytes.skip(13 + 19)]);
}

/// A cor de um pixel visível no GIF; `null` se ele for transparente.
int? _opaqueRgb(Uint8List rgba, int i) =>
    rgba[i + 3] < 128 ? null : rgba[i] << 16 | rgba[i + 1] << 8 | rgba[i + 2];

/// Preenche [palette] com até [limit] cores e devolve quem acha a posição de
/// cada uma.
int Function(int rgb) _gifColors(
  List<img.Image> frames,
  int limit,
  img.Palette palette,
) {
  final colors = <int>{};
  for (final frame in frames) {
    final rgba = frame.toUint8List();
    for (var i = 0; i < rgba.length; i += 4) {
      final rgb = _opaqueRgb(rgba, i);
      if (rgb != null) colors.add(rgb);
    }
  }

  void set(int index, int rgb) =>
      palette.setRgba(index, rgb >> 16, rgb >> 8 & 255, rgb & 255, 255);

  final positions = <int, int>{};
  if (colors.length <= limit) {
    for (final (i, rgb) in colors.indexed) {
      set(i, rgb);
      positions[rgb] = i;
    }
    return (rgb) => positions[rgb]!;
  }

  // Cores demais: escolhe as que melhor representam as que existem. Cada cor
  // conta uma vez, para um detalhe pequeno não perder a dele.
  final side = math.sqrt(colors.length).ceil();
  final sample = img.Image(width: side, height: side);
  final list = colors.toList();
  for (var i = 0; i < side * side; i++) {
    final rgb = list[i % list.length];
    sample.setPixelRgb(
      i % side,
      i ~/ side,
      rgb >> 16,
      rgb >> 8 & 255,
      rgb & 255,
    );
  }
  final quantizer = img.NeuralQuantizer(
    sample,
    numberOfColors: limit,
    samplingFactor: 1 + colors.length ~/ 50000,
  );
  for (var i = 0; i < limit; i++) {
    palette.setRgba(
      i,
      quantizer.palette.getRed(i),
      quantizer.palette.getGreen(i),
      quantizer.palette.getBlue(i),
      255,
    );
  }
  return (rgb) => positions[rgb] ??= quantizer.getColorIndexRgb(
    rgb >> 16,
    rgb >> 8 & 255,
    rgb & 255,
  );
}
