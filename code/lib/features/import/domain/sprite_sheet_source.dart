import 'package:spriteflow/features/import/domain/sprite_sheet.dart';

/// De onde vem a sprite sheet.
///
/// A tela depende desta interface, não do seletor nativo — assim os testes
/// rodam sem plugin de plataforma.
abstract interface class SpriteSheetSource {
  /// Abre o seletor e devolve a folha escolhida, ou `null` se o usuário
  /// cancelar.
  ///
  /// Lança [SpriteSheetException] quando o arquivo escolhido não dá para ler.
  Future<SpriteSheet?> pick();
}
