import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spriteflow/features/grid/domain/sprite_slicer.dart';
import 'package:spriteflow/features/grid/presentation/frames_controller.dart';

/// As imagens dos quadros, já decodificadas: a reprodução não pode esperar por
/// elas.
final frameImagesProvider =
    FutureProvider.autoDispose<Map<SpriteFrame, ui.Image>>(
      (ref) => decodeFrames(
        ref.watch(framesControllerProvider.select((f) => f.value)) ?? const [],
      ),
    );

/// Um quadro que não puder ser lido fica de fora.
Future<Map<SpriteFrame, ui.Image>> decodeFrames(
  List<SpriteFrame> frames,
) async {
  final images = <SpriteFrame, ui.Image>{};
  for (final frame in frames) {
    try {
      final codec = await ui.instantiateImageCodec(frame.pngBytes);
      images[frame] = (await codec.getNextFrame()).image;
      codec.dispose();
    } on Object {
      continue;
    }
  }
  return images;
}
