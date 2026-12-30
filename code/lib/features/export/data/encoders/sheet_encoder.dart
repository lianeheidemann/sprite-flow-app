import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:spriteflow/features/export/data/frame_composer.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';

/// Todos os quadros em uma imagem só.
Uint8List encodeSheet(
  List<img.Image> frames, {
  required int fps,
  required bool loop,
}) {
  final columns = sheetLayout(frames.length).columns;
  final (width, height) = (frames.first.width, frames.first.height);
  final sheet = blankImage(
    sheetSize((width: width, height: height), frames.length),
  );
  for (final (i, frame) in frames.indexed) {
    img.compositeImage(
      sheet,
      frame,
      dstX: i % columns * width,
      dstY: i ~/ columns * height,
      blend: img.BlendMode.direct,
    );
  }
  return img.encodePng(sheet);
}
