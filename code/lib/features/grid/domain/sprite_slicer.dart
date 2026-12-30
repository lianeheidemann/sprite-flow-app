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
/// A tela depende desta interface, não de quem recorta — assim os testes de
/// widget rodam com um dublê, sem processar imagem.
abstract interface class SpriteSlicer {
  /// Com [cutPadding] maior que zero, cada quadro ganha essa folga em volta e
  /// fica só com o sprite da sua célula, sem pedaços dos vizinhos.
  Future<List<SpriteFrame>> slice(
    Uint8List sheetPngBytes,
    SliceSpec spec, {
    int cutPadding = 0,
  });
}
