import 'package:flutter/foundation.dart';
import 'package:spriteflow/core/imaging/pixels.dart';

/// Uma sprite sheet carregada pelo usuário, inteira ou recortada por ele.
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
  }) : _source = null;

  /// Só [area] de [source], com a imagem dela em [bytes].
  SpriteSheet.cropped(
    SpriteSheet source, {
    required PixelRect area,
    required this.bytes,
  }) : name = source.name,
       width = area.width,
       height = area.height,
       path = source.path,
       _source = (sheet: source.original, area: area);

  /// Nome do arquivo com extensão, como veio do seletor.
  final String name;

  /// Arquivo original (PNG ou JPG), sem recompressão. Num recorte, um PNG.
  final Uint8List bytes;

  final int width;
  final int height;

  /// Caminho em disco, quando a plataforma expõe um. Nulo na web.
  final String? path;

  /// De onde veio, quando é um recorte.
  final ({SpriteSheet sheet, PixelRect area})? _source;

  /// A folha como foi importada, antes do recorte.
  SpriteSheet get original => _source?.sheet ?? this;

  /// A parte da folha [original] que esta mostra.
  PixelRect get cropArea => _source?.area ?? fullArea;

  PixelRect get fullArea => (left: 0, top: 0, width: width, height: height);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpriteSheet &&
          other.name == name &&
          other.width == width &&
          other.height == height &&
          other.path == path &&
          other._source == _source &&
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
