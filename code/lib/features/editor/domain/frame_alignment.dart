import 'package:spriteflow/features/editor/domain/editor_frame.dart';

/// Para onde o sprite vai dentro do quadro. Cada opção mexe em um eixo só.
enum FrameAlignment { left, centerX, right, top, centerY, bottom }

/// [frame] com o sprite visível encostado (ou centralizado) no quadro.
///
/// Só os pixels visíveis contam. Um quadro vazio fica como está.
EditorFrame alignFrame(EditorFrame frame, FrameAlignment alignment) {
  final sprite = frame.spriteBounds;
  if (sprite == null) return frame;
  // Onde a borda esquerda (ou superior) do sprite deve ficar.
  final freeX = frame.width - sprite.width;
  final freeY = frame.height - sprite.height;
  return switch (alignment) {
    FrameAlignment.left => frame.movedTo(x: frame.x - sprite.left),
    FrameAlignment.centerX => frame.movedTo(
      x: frame.x + freeX ~/ 2 - sprite.left,
    ),
    FrameAlignment.right => frame.movedTo(x: frame.x + freeX - sprite.left),
    FrameAlignment.top => frame.movedTo(y: frame.y - sprite.top),
    FrameAlignment.centerY => frame.movedTo(
      y: frame.y + freeY ~/ 2 - sprite.top,
    ),
    FrameAlignment.bottom => frame.movedTo(y: frame.y + freeY - sprite.top),
  };
}

/// `true` quando [alignment] não mudaria nenhum dos [frames].
bool isAligned(Iterable<EditorFrame> frames, FrameAlignment alignment) {
  var any = false;
  for (final frame in frames) {
    if (frame.spriteBounds == null) continue;
    any = true;
    final aligned = alignFrame(frame, alignment);
    if (aligned.x != frame.x || aligned.y != frame.y) return false;
  }
  return any;
}
