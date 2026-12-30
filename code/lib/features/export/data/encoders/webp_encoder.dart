import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:spriteflow/features/export/data/encoders/frame_encoder.dart';

/// WebP animado, sem perda.
Uint8List encodeWebp(
  List<img.Image> frames, {
  required int fps,
  required bool loop,
}) {
  final animation = frames.first
    ..loopCount = loop ? 0 : 1
    ..frameDuration = frameDuration(0, fps, 1000);
  for (final (i, frame) in frames.indexed.skip(1)) {
    animation.addFrame(frame..frameDuration = frameDuration(i, fps, 1000));
  }
  return img.WebPEncoder(exact: false).encode(animation);
}
