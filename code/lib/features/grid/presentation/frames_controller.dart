import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../import/presentation/import_controller.dart';
import '../data/image_sprite_slicer.dart';
import '../domain/sprite_slicer.dart';
import 'grid_controller.dart';

/// Quem recorta a folha. Os testes de tela trocam por um dublê, para não
/// depender de uma imagem real.
final spriteSlicerProvider = Provider<SpriteSlicer>(
  (ref) => const ImageSpriteSlicer(),
);

/// Os quadros recortados, que a ETAPA 3 vai editar.
///
/// Começa vazio e só é preenchido quando o usuário toca em "Editar frames" —
/// recortar a cada mexida de slider seria desperdício.
class FramesController extends AsyncNotifier<List<SpriteFrame>> {
  @override
  Future<List<SpriteFrame>> build() async {
    // Trocar de folha invalida qualquer recorte anterior.
    ref.watch(importControllerProvider);
    return const [];
  }

  /// Recorta a folha com a grade atual. Devolve `true` quando deu certo.
  Future<bool> slice() async {
    final folha = ref.read(importControllerProvider).value;
    if (folha == null) return false;

    final grade = ref.read(gridControllerProvider).value;
    if (grade == null || !grade.spec.fitsIn(folha.width, folha.height)) {
      return false;
    }

    state = const AsyncValue<List<SpriteFrame>>.loading();
    state = await AsyncValue.guard(
      () => ref
          .read(spriteSlicerProvider)
          .slice(
            folha.bytes,
            grade.spec,
            cutPadding: grade.spriteCut
                ? grade.cutPadding(folha.width, folha.height)
                : 0,
          ),
    );
    return state.hasValue && state.value!.isNotEmpty;
  }
}

final framesControllerProvider =
    AsyncNotifierProvider<FramesController, List<SpriteFrame>>(
      FramesController.new,
    );
