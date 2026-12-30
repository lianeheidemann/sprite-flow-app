import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/features/grid/data/image_sprite_slicer.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_frame.dart';
import 'package:spriteflow/features/grid/domain/sprite_slicer.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_controller.dart';
import 'package:spriteflow/features/import/import.dart';

/// Quem recorta a folha. Os testes de tela trocam por um dublê, para não
/// depender de uma imagem real.
final spriteSlicerProvider = Provider<SpriteSlicer>(
  (ref) => const ImageSpriteSlicer(),
);

/// Os quadros recortados, que o editor usa.
///
/// Começa vazio e só é preenchido quando o usuário toca em "Editar frames" —
/// recortar a cada mexida de slider seria desperdício.
class FramesController extends AsyncNotifier<List<SpriteFrame>> {
  /// O pedido que gerou os quadros atuais.
  ({SliceSpec spec, int cutPadding})? _done;

  @override
  Future<List<SpriteFrame>> build() async {
    _done = null;
    // Trocar de folha invalida qualquer recorte anterior.
    ref.watch(importControllerProvider);
    return const [];
  }

  /// Recorta a folha com a grade atual. Devolve `true` quando deu certo.
  Future<bool> slice() async {
    final sheet = ref.read(importControllerProvider).value;
    if (sheet == null) return false;

    final grid = ref.read(gridControllerProvider).value;
    if (grid == null || !grid.spec.fitsIn(sheet.width, sheet.height)) {
      return false;
    }

    final request = (
      spec: grid.spec,
      cutPadding: grid.spriteCut
          ? grid.cutPadding(sheet.width, sheet.height)
          : 0,
    );
    // A mesma grade dá os mesmos quadros: mantê-los preserva as edições.
    if (request == _done) return true;

    state = const AsyncValue<List<SpriteFrame>>.loading();
    state = await AsyncValue.guard(
      () => ref
          .read(spriteSlicerProvider)
          .slice(sheet.bytes, request.spec, cutPadding: request.cutPadding),
    );
    _done = state.hasError ? null : request;
    return state.hasValue && state.value!.isNotEmpty;
  }
}

final framesControllerProvider =
    AsyncNotifierProvider<FramesController, List<SpriteFrame>>(
      FramesController.new,
    );
