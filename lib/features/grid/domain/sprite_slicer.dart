import 'package:flutter/foundation.dart';

import 'slice_spec.dart';

/// Um quadro recortado da sprite sheet.
@immutable
class SpriteFrame {
  const SpriteFrame({
    required this.index,
    required this.width,
    required this.height,
    required this.pngBytes,
  });

  /// Posição na ordem de leitura da grade.
  final int index;

  final int width;
  final int height;

  /// PNG codificado, pronto para `Image.memory`.
  final Uint8List pngBytes;
}

/// Recorta uma sprite sheet em quadros.
///
/// A tela depende desta interface, não do OpenCV — assim os testes de widget
/// rodam sem a biblioteca nativa, que é pesada de construir.
abstract interface class SpriteSlicer {
  Future<List<SpriteFrame>> slice(Uint8List sheetPngBytes, SliceSpec spec);
}
