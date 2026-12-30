import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spriteflow/features/import/data/file_picker_sprite_sheet_source.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet_source.dart';

/// De onde a tela pega a sprite sheet. Os testes sobrescrevem este provider.
final spriteSheetSourceProvider = Provider<SpriteSheetSource>(
  (ref) => const FilePickerSpriteSheetSource(),
);

/// A sprite sheet importada, se já houver uma.
///
/// É `AsyncNotifier` porque escolher o arquivo é assíncrono e pode falhar: o
/// `AsyncValue` carrega os três estados (vazio, carregando, erro) sem campos
/// extras.
class ImportController extends AsyncNotifier<SpriteSheet?> {
  @override
  Future<SpriteSheet?> build() async => null;

  Future<void> pick() async {
    // Cancelar o seletor não pode descartar o que já estava carregado.
    final anterior = state.value;
    state = const AsyncValue<SpriteSheet?>.loading();
    state = await AsyncValue.guard(() async {
      final escolhida = await ref.read(spriteSheetSourceProvider).pick();
      return escolhida ?? anterior;
    });
  }

  void clear() => state = const AsyncValue<SpriteSheet?>.data(null);
}

final importControllerProvider =
    AsyncNotifierProvider<ImportController, SpriteSheet?>(ImportController.new);
