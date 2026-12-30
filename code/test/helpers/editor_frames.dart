import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/features/grid/domain/sprite_frame.dart';
import 'package:spriteflow/features/grid/presentation/controllers/frames_controller.dart';

/// Já começa com quadros recortados, sem passar pela grade.
class FixedFrames extends FramesController {
  FixedFrames(this.frames);

  final List<SpriteFrame> frames;

  @override
  Future<List<SpriteFrame>> build() async => frames;
}

/// [count] quadros de 60 x 40, com um sprite de 10 x 10 em (5, 5).
///
/// Não têm imagem de verdade: a tela mostra só o fundo.
List<SpriteFrame> fakeFrames(int count) {
  final mask = Uint8List(60 * 40);
  for (var y = 5; y < 15; y++) {
    mask.fillRange(y * 60 + 5, y * 60 + 15, 1);
  }
  return [
    for (var i = 0; i < count; i++)
      SpriteFrame(
        index: i,
        width: 60,
        height: 40,
        pngBytes: Uint8List(0),
        contentMask: mask,
      ),
  ];
}

ProviderContainer editorContainer({int frames = 16}) => ProviderContainer(
  overrides: [
    framesControllerProvider.overrideWith(
      () => FixedFrames(fakeFrames(frames)),
    ),
  ],
);
