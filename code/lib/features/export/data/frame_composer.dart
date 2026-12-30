import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:spriteflow/core/imaging/pixels.dart';

/// Um quadro, só com o que atravessa a fronteira do isolate.
typedef FrameSource = ({
  Uint8List png,
  int left,
  int top,
  int width,
  int height,
  int x,
  int y,
});

/// Abre o PNG de um quadro recortado.
img.Image decodeFrame(Uint8List png) {
  final image = img.decodePng(png);
  if (image == null) throw const FormatException('quadro ilegível');
  return image.convert(format: img.Format.uint8, numChannels: 4);
}

/// Uma imagem toda transparente.
img.Image blankImage(PixelSize size) =>
    img.Image(width: size.width, height: size.height, numChannels: 4);

/// Põe a parte visível do quadro no lugar dela, cortando o que sai da área.
img.Image composeFrame(img.Image source, FrameSource frame, PixelSize canvas) {
  final target = blankImage(canvas);
  final from = source.toUint8List();
  final to = target.toUint8List();
  final left = math.max(0, frame.x);
  final right = math.min(canvas.width, frame.x + frame.width);
  if (left >= right) return target;
  for (
    var y = math.max(0, frame.y);
    y < math.min(canvas.height, frame.y + frame.height);
    y++
  ) {
    final start =
        ((y - frame.y + frame.top) * source.width +
            left -
            frame.x +
            frame.left) *
        4;
    to.setRange(
      (y * canvas.width + left) * 4,
      (y * canvas.width + right) * 4,
      from,
      start,
    );
  }
  return target;
}

/// Ampliar repete os pixels, para o pixel art continuar nítido. Reduzir tira a
/// média da área, pesada pela opacidade, para a borda não escurecer.
img.Image resizeFrame(img.Image source, PixelSize size) {
  final (:width, :height) = size;
  if (source.width == width && source.height == height) return source;
  final target = blankImage(size);
  final from = source.toUint8List();
  final to = target.toUint8List();
  for (var y = 0; y < height; y++) {
    final top = y * source.height ~/ height;
    final bottom = math.max(top + 1, (y + 1) * source.height ~/ height);
    for (var x = 0; x < width; x++) {
      final left = x * source.width ~/ width;
      final right = math.max(left + 1, (x + 1) * source.width ~/ width);
      var red = 0;
      var green = 0;
      var blue = 0;
      var alpha = 0;
      for (var sy = top; sy < bottom; sy++) {
        for (var sx = left; sx < right; sx++) {
          final i = (sy * source.width + sx) * 4;
          final a = from[i + 3];
          red += from[i] * a;
          green += from[i + 1] * a;
          blue += from[i + 2] * a;
          alpha += a;
        }
      }
      if (alpha == 0) continue;
      final i = (y * width + x) * 4;
      to[i] = (red / alpha).round();
      to[i + 1] = (green / alpha).round();
      to[i + 2] = (blue / alpha).round();
      to[i + 3] = (alpha / ((bottom - top) * (right - left))).round();
    }
  }
  return target;
}
