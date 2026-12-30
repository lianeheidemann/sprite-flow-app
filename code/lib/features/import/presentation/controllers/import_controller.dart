import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/import/data/file_picker_sprite_sheet_source.dart';
import 'package:spriteflow/features/import/data/sheet_cropper.dart';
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

  /// Deixa só [area] da folha original. A área inteira desfaz o recorte.
  ///
  /// Um erro passa para quem chamou, e a folha continua como estava.
  Future<void> crop(PixelRect area) async {
    final sheet = state.value;
    // O mesmo recorte mantém a folha e, com ela, a grade e as edições.
    if (sheet == null || area == sheet.cropArea) return;
    final original = sheet.original;
    if (area == original.fullArea) {
      state = AsyncValue.data(original);
      return;
    }
    final bytes = await ref.read(sheetCropperProvider)(original.bytes, area);
    state = AsyncValue.data(
      SpriteSheet.cropped(original, area: area, bytes: bytes),
    );
  }

  void clear() => state = const AsyncValue<SpriteSheet?>.data(null);
}

final importControllerProvider =
    AsyncNotifierProvider<ImportController, SpriteSheet?>(ImportController.new);
