import 'package:flutter/foundation.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/import/domain/eraser_stroke.dart';

/// Uma sprite sheet carregada pelo usuário, inteira ou editada por ele.
///
/// Guarda os bytes originais de propósito: o recorte da grade precisa do
/// arquivo intacto, com o canal alfa preservado.
@immutable
class SpriteSheet {
  const SpriteSheet({
    required this.name,
    required this.bytes,
    required this.width,
    required this.height,
    this.path,
  }) : _crop = null,
       _erased = null;

  /// Só [area] de [source], com a imagem dela em [bytes].
  SpriteSheet.cropped(
    SpriteSheet source, {
    required PixelRect area,
    required this.bytes,
  }) : name = source.name,
       width = area.width,
       height = area.height,
       path = source.path,
       _crop = (sheet: source.uncropped, area: area),
       _erased = null;

  /// A folha [source] inteira com [strokes] da borracha, já em [bytes].
  SpriteSheet.erased(
    SpriteSheet source, {
    required List<EraserStroke> strokes,
    required this.bytes,
  }) : name = source.name,
       width = source.imported.width,
       height = source.imported.height,
       path = source.path,
       _crop = null,
       _erased = (sheet: source.imported, strokes: strokes);

  /// Nome do arquivo com extensão, como veio do seletor.
  final String name;

  /// Arquivo original (PNG ou JPG), sem recompressão. Depois de uma edição,
  /// um PNG.
  final Uint8List bytes;

  final int width;
  final int height;

  /// Caminho em disco, quando a plataforma expõe um. Nulo na web.
  final String? path;

  /// De onde veio, quando é um recorte.
  final ({SpriteSheet sheet, PixelRect area})? _crop;

  /// De onde veio, quando a borracha passou por ela.
  final ({SpriteSheet sheet, List<EraserStroke> strokes})? _erased;

  /// A folha inteira, sem o recorte, mas com os traços da borracha.
  SpriteSheet get uncropped => _crop?.sheet ?? this;

  /// A folha como veio do arquivo.
  SpriteSheet get imported => uncropped._erased?.sheet ?? uncropped;

  /// Os traços da borracha, em pixels da folha [imported].
  List<EraserStroke> get strokes => uncropped._erased?.strokes ?? const [];

  /// A parte da folha inteira que esta mostra.
  PixelRect get cropArea => _crop?.area ?? fullArea;

  PixelRect get fullArea => (left: 0, top: 0, width: width, height: height);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpriteSheet &&
          other.name == name &&
          other.width == width &&
          other.height == height &&
          other.path == path &&
          other._crop == _crop &&
          other.imported == imported &&
          listEquals(other.strokes, strokes) &&
          listEquals(other.bytes, bytes);

  @override
  int get hashCode => Object.hash(name, width, height, path, bytes.length);
}

/// Erros que o fluxo de importação sabe nomear para o usuário.
enum SpriteSheetErrorKind {
  /// O arquivo não é uma imagem legível (corrompido, ou extensão mentindo).
  notAnImage,

  /// O arquivo foi escolhido mas não deu para ler o conteúdo.
  unreadable,
}

class SpriteSheetException implements Exception {
  const SpriteSheetException(this.kind, [this.cause]);

  final SpriteSheetErrorKind kind;
  final Object? cause;

  @override
  String toString() => 'SpriteSheetException($kind, $cause)';
}
