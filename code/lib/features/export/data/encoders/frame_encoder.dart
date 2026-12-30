import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Transforma os quadros prontos em um arquivo. Cada formato tem o seu.
typedef FrameEncoder = Uint8List Function(
  List<img.Image> frames, {
  required int fps,
  required bool loop,
});

/// Quanto dura cada quadro, em frações de segundo ([unitsPerSecond]). O que o
/// arredondamento tira de um volta no seguinte, e a duração total fica certa.
int frameDuration(int index, int fps, int unitsPerSecond) =>
    ((index + 1) * unitsPerSecond / fps).round() -
    (index * unitsPerSecond / fps).round();
