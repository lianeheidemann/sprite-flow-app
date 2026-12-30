import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:spriteflow/features/export/data/encoders/frame_encoder.dart';

/// PNG animado.
Uint8List encodeApng(
  List<img.Image> frames, {
  required int fps,
  required bool loop,
}) {
  final encoder = img.PngEncoder()
    ..repeat = loop ? 0 : 1
    ..start(frames.length);
  for (final (i, frame) in frames.indexed) {
    frame.frameDuration = frameDuration(i, fps, 1000);
    encoder.addFrame(frame);
  }
  return encoder.finish()!;
}
