import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/import/data/file_picker_sprite_sheet_source.dart';
import 'package:spriteflow/features/import/data/sheet_cropper.dart';
import 'package:spriteflow/features/import/data/sheet_eraser.dart';
import 'package:spriteflow/features/import/domain/eraser_stroke.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet_source.dart';

/// De onde a tela pega a sprite sheet. Os testes sobrescrevem este provider.
final spriteSheetSourceProvider = Provider<SpriteSheetSource>(
  (ref) => const FilePickerSpriteSheetSource(),
);

/// Recorta uma imagem. Trocável nos testes.
typedef SheetCropper = Future<Uint8List> Function(
  Uint8List bytes,
  PixelRect area,
);

final sheetCropperProvider = Provider<SheetCropper>((ref) => cropSheet);

/// Aplica os traços da borracha. Trocável nos testes.
typedef SheetEraser = Future<Uint8List> Function(
  Uint8List bytes,
  List<EraserStroke> strokes,
);

final sheetEraserProvider = Provider<SheetEraser>((ref) => eraseSheet);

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
    final previous = state.value;
    state = const AsyncValue<SpriteSheet?>.loading();
    state = await AsyncValue.guard(() async {
      final picked = await ref.read(spriteSheetSourceProvider).pick();
      return picked ?? previous;
    });
  }

  /// Deixa só [area] da folha inteira. A área toda desfaz o recorte.
  ///
  /// Um erro passa para quem chamou, e a folha continua como estava.
  Future<void> crop(PixelRect area) async {
    final sheet = state.value;
    // O mesmo recorte mantém a folha e, com ela, a grade e as edições.
    if (sheet == null || area == sheet.cropArea) return;
    _replace(sheet, await _cropped(sheet.uncropped, area));
  }

  /// Deixa a folha importada só com [strokes] da borracha, e mantém o recorte.
  /// Sem nenhum, desfaz tudo o que foi apagado. Os erros são como em [crop].
  Future<void> erase(List<EraserStroke> strokes) async {
    final sheet = state.value;
    if (sheet == null || listEquals(strokes, sheet.strokes)) return;
    final imported = sheet.imported;
    final whole = strokes.isEmpty
        ? imported
        : SpriteSheet.erased(
            imported,
            strokes: List.unmodifiable(strokes),
            bytes: await ref.read(sheetEraserProvider)(imported.bytes, strokes),
          );
    _replace(sheet, await _cropped(whole, sheet.cropArea));
  }

  Future<SpriteSheet> _cropped(SpriteSheet whole, PixelRect area) async {
    if (area == whole.fullArea) return whole;
    final bytes = await ref.read(sheetCropperProvider)(whole.bytes, area);
    return SpriteSheet.cropped(whole, area: area, bytes: bytes);
  }

  /// Se a folha mudou enquanto a edição era gerada, vale a mais nova.
  void _replace(SpriteSheet before, SpriteSheet after) {
    if (identical(state.value, before)) state = AsyncValue.data(after);
  }

  void clear() => state = const AsyncValue<SpriteSheet?>.data(null);
}

final importControllerProvider =
    AsyncNotifierProvider<ImportController, SpriteSheet?>(ImportController.new);
