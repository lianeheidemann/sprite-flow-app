import 'dart:typed_data';

import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_frame.dart';

/// Recorta uma sprite sheet em quadros.
///
/// A tela depende desta interface, não de quem recorta — assim os testes de
/// widget rodam com um dublê, sem processar imagem.
abstract interface class SpriteSlicer {
  /// Com [cutPadding] maior que zero, cada quadro ganha essa folga em volta e
  /// fica só com o sprite da sua célula, sem pedaços dos vizinhos.
  Future<List<SpriteFrame>> slice(
    Uint8List sheetBytes,
    SliceSpec spec, {
    int cutPadding = 0,
  });
}
