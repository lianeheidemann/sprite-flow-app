import 'dart:math' as math;

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/editor/domain/editor_frame.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';

/// Tudo o que é preciso para gerar o arquivo.
typedef ExportJob = ({
  List<EditorFrame> frames,
  ExportFormat format,
  double scale,
  int fps,
  bool loop,
});

/// Um quadro, só com o que atravessa a fronteira do isolate.
typedef _Frame = ({
  Uint8List png,
  int left,
  int top,
  int width,
  int height,
  int x,
  int y,
});

typedef _Request = ({
  List<_Frame> frames,
  PixelSize canvas,
  PixelSize output,
  ExportFormat format,
  int fps,
  bool loop,
});

/// Gera o arquivo em outro isolate, para não travar a tela.
Future<Uint8List> exportAnimation(ExportJob job) {
  final canvas = canvasOf(job.frames);
  return compute(_export, (
    frames: [
      for (final frame in job.frames)
        (
          png: frame.source.pngBytes,
          left: frame.visible.left,
          top: frame.visible.top,
          width: frame.visible.width,
          height: frame.visible.height,
          // Um quadro menor que a área fica no centro dela.
          x: (canvas.width - frame.width) ~/ 2 + frame.visible.left + frame.x,
          y: (canvas.height - frame.height) ~/ 2 + frame.visible.top + frame.y,
        ),
    ],
    canvas: canvas,
    output: outputSize(
      canvas,
      math.min(job.scale, maxScaleFor(canvas, job.frames.length)),
    ),
    format: job.format,
    fps: job.fps,
    loop: job.loop,
  ));
}

Uint8List _export(_Request request) {
  // Quadros duplicados no editor dividem a mesma imagem.
  final decoded = <Uint8List, img.Image>{};
  final frames = [
    for (final frame in request.frames)
      _resize(
        _compose(
          decoded[frame.png] ??= _decode(frame.png),
          frame,
          request.canvas,
        ),
        request.output,
      ),
  ];
  return switch (request.format) {
    ExportFormat.gif => _gif(frames, request.fps, request.loop),
    ExportFormat.apng => _apng(frames, request.fps, request.loop),
    ExportFormat.webp => _webp(frames, request.fps, request.loop),
    ExportFormat.spriteSheet => img.encodePng(_sheet(frames)),
    ExportFormat.pngZip => _zip(frames),
  };
}

img.Image _decode(Uint8List png) {
  final image = img.decodePng(png);
  if (image == null) throw const FormatException('quadro ilegível');
  return image.convert(format: img.Format.uint8, numChannels: 4);
}

img.Image _blank(PixelSize size) =>
    img.Image(width: size.width, height: size.height, numChannels: 4);

/// Põe a parte visível do quadro no lugar dela, cortando o que sai da área.
img.Image _compose(img.Image source, _Frame frame, PixelSize canvas) {
  final target = _blank(canvas);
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
img.Image _resize(img.Image source, PixelSize size) {
  final (:width, :height) = size;
  if (source.width == width && source.height == height) return source;
  final target = _blank(size);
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

/// Quanto dura cada quadro, em frações de segundo ([unitsPerSecond]). O que o
/// arredondamento tira de um volta no seguinte, e a duração total fica certa.
int _duration(int index, int fps, int unitsPerSecond) =>
    ((index + 1) * unitsPerSecond / fps).round() -
    (index * unitsPerSecond / fps).round();

img.Image _sheet(List<img.Image> frames) {
  final (:columns, :rows) = sheetLayout(frames.length);
  final (width, height) = (frames.first.width, frames.first.height);
  final sheet = _blank((width: width * columns, height: height * rows));
  for (final (i, frame) in frames.indexed) {
    img.compositeImage(
      sheet,
      frame,
      dstX: i % columns * width,
      dstY: i ~/ columns * height,
      blend: img.BlendMode.direct,
    );
  }
  return sheet;
}

Uint8List _zip(List<img.Image> frames) {
  final archive = Archive();
  final digits = math.max(2, '${frames.length}'.length);
  for (final (i, frame) in frames.indexed) {
    archive.addFile(
      ArchiveFile.bytes(
        'frame_${'${i + 1}'.padLeft(digits, '0')}.png',
        img.encodePng(frame),
      ),
    );
  }
  return ZipEncoder().encodeBytes(archive);
}

Uint8List _apng(List<img.Image> frames, int fps, bool loop) {
  final encoder = img.PngEncoder()
    ..repeat = loop ? 0 : 1
    ..start(frames.length);
  for (final (i, frame) in frames.indexed) {
    frame.frameDuration = _duration(i, fps, 1000);
    encoder.addFrame(frame);
  }
  return encoder.finish()!;
}

Uint8List _webp(List<img.Image> frames, int fps, bool loop) {
  final animation = frames.first
    ..loopCount = loop ? 0 : 1
    ..frameDuration = _duration(0, fps, 1000);
  for (final (i, frame) in frames.indexed.skip(1)) {
    animation.addFrame(frame..frameDuration = _duration(i, fps, 1000));
  }
  return img.WebPEncoder(exact: false).encode(animation);
}

/// O GIF tem até 256 cores e não tem meia transparência: uma posição da paleta
/// fica para o transparente, e cada pixel é visível ou não. A paleta é a mesma
/// em todos os quadros, para as cores não piscarem.
Uint8List _gif(List<img.Image> frames, int fps, bool loop) {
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
    encoder.addFrame(indexed, duration: _duration(i, fps, 100));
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
