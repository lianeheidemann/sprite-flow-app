import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:image/image.dart' as img;

/// Um PNG por quadro, em um ZIP.
Uint8List encodeZip(
  List<img.Image> frames, {
  required int fps,
  required bool loop,
}) {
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
