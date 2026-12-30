import 'package:flutter/foundation.dart';

/// Uma sprite sheet carregada pelo usuário, antes de qualquer recorte.
///
/// Guarda os bytes originais de propósito: o recorte da ETAPA 2 precisa do
/// arquivo intacto, com o canal alfa preservado.
@immutable
class SpriteSheet {
  const SpriteSheet({
    required this.name,
    required this.bytes,
    required this.width,
    required this.height,
    this.path,
  });

  /// Nome do arquivo com extensão, como veio do seletor.
  final String name;

  /// Arquivo original (PNG ou JPG), sem recompressão.
  final Uint8List bytes;

  final int width;
  final int height;

  /// Caminho em disco, quando a plataforma expõe um. Nulo na web.
  final String? path;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpriteSheet &&
          other.name == name &&
          other.width == width &&
          other.height == height &&
          other.path == path &&
          listEquals(other.bytes, bytes);

  @override
  int get hashCode => Object.hash(name, width, height, path, bytes.length);
}

/// Erros que o fluxo de importação sabe nomear para o usuário.
enum SpriteSheetErrorKind {
  /// O arquivo não é uma imagem legível (corrompido, ou extensão mentindo).
  naoEhImagem,

  /// O arquivo foi escolhido mas não deu para ler o conteúdo.
  leituraFalhou,
}

class SpriteSheetException implements Exception {
  const SpriteSheetException(this.kind, [this.cause]);

  final SpriteSheetErrorKind kind;
  final Object? cause;

  @override
  String toString() => 'SpriteSheetException($kind, $cause)';
}
