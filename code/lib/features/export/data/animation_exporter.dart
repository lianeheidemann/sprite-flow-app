import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/export/data/encoders/apng_encoder.dart';
import 'package:spriteflow/features/export/data/encoders/frame_encoder.dart';
import 'package:spriteflow/features/export/data/encoders/gif_encoder.dart';
import 'package:spriteflow/features/export/data/encoders/sheet_encoder.dart';
import 'package:spriteflow/features/export/data/encoders/webp_encoder.dart';
import 'package:spriteflow/features/export/data/encoders/zip_encoder.dart';
import 'package:spriteflow/features/export/data/frame_composer.dart';
import 'package:spriteflow/features/export/domain/export_job.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';

/// Quem gera cada formato. Um formato novo entra aqui e em [ExportFormat].
FrameEncoder _encoderOf(ExportFormat format) => switch (format) {
  ExportFormat.gif => encodeGif,
  ExportFormat.apng => encodeApng,
  ExportFormat.webp => encodeWebp,
  ExportFormat.spriteSheet => encodeSheet,
  ExportFormat.pngZip => encodeZip,
};

typedef _Request = ({
  List<FrameSource> frames,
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
      resizeFrame(
        composeFrame(
          decoded[frame.png] ??= decodeFrame(frame.png),
          frame,
          request.canvas,
        ),
        request.output,
      ),
  ];
  return _encoderOf(request.format)(
    frames,
    fps: request.fps,
    loop: request.loop,
  );
}
