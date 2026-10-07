import 'package:flutter/foundation.dart';

/// Parâmetros de recorte da grade, controlados pela tela da ETAPA 2.
@immutable
class SliceSpec {
  const SliceSpec({
    required this.columns,
    required this.rows,
    this.margin = 0,
    this.spacing = 0,
    this.insetLeft = 0,
    this.insetRight = 0,
    this.insetTop = 0,
    this.insetBottom = 0,
  });

  final int columns;
  final int rows;

  /// Margem externa da folha, em pixels.
  final int margin;

  /// Espaçamento entre quadros, em pixels.
  final int spacing;

  final int insetLeft;
  final int insetRight;
  final int insetTop;
  final int insetBottom;

  int get frameCount => columns * rows;
}

/// Um quadro recortado da sprite sheet.
@immutable
class SpriteFrame {
  const SpriteFrame({
    required this.index,
    required this.width,
    required this.height,
    required this.pngBytes,
  });

  final int index;
  final int width;
  final int height;

  /// PNG codificado, pronto para `Image.memory`.
  final Uint8List pngBytes;
}

/// Recorta uma sprite sheet em quadros.
///
/// A implementação concreta entra na ETAPA 2 (opencv_dart, rodando fora da
/// thread de UI). A interface existe desde já para que a tela da grade seja
/// construída e testada sem depender do pacote nativo.
abstract interface class SpriteSlicer {
  Future<List<SpriteFrame>> slice(Uint8List sheetPngBytes, SliceSpec spec);
}
