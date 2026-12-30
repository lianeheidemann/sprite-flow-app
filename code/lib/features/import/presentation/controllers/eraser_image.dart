import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/features/import/domain/eraser_stroke.dart';
import 'package:spriteflow/features/import/presentation/controllers/import_controller.dart';

/// A folha importada, pronta para desenhar, e os pixels dela em RGBA.
typedef EraserImage = ({ui.Image image, Uint8List rgba});

extension EraserImagePixels on EraserImage {
  /// A cor do pixel, em `0xRRGGBB`, ou `null` se ele é transparente ou está
  /// fora da folha.
  int? colorAt(PixelPoint point) {
    final (:x, :y) = point;
    if (x < 0 || y < 0 || x >= image.width || y >= image.height) return null;
    final i = (y * image.width + x) * 4;
    return rgba[i + 3] == 0
        ? null
        : rgba[i] << 16 | rgba[i + 1] << 8 | rgba[i + 2];
  }
}

final eraserImageProvider = FutureProvider.autoDispose<EraserImage?>((
  ref,
) async {
  final sheet = ref.watch(
    importControllerProvider.select((state) => state.value?.imported),
  );
  if (sheet == null) return null;
  final codec = await ui.instantiateImageCodec(sheet.bytes);
  try {
    final image = (await codec.getNextFrame()).image;
    if (!ref.mounted) {
      image.dispose();
      return null;
    }
    ref.onDispose(image.dispose);
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    if (data == null) throw StateError('não foi possível ler os pixels');
    return (image: image, rgba: data.buffer.asUint8List());
  } finally {
    codec.dispose();
  }
});
