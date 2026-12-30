import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/grid/grid_domain.dart';

/// Um quadro no editor: o recorte original, que nunca muda, e os ajustes
/// feitos sobre ele. A área do quadro tem sempre o tamanho do recorte.
@immutable
class EditorFrame {
  EditorFrame({required this.id, required this.source})
    : x = 0,
      y = 0,
      spacing = 0,
      top = 0,
      bottom = 0,
      left = 0,
      right = 0,
      _contentBounds = source.contentBoundsIn((
        left: 0,
        top: 0,
        width: source.width,
        height: source.height,
      ));

  const EditorFrame._({
    required this.id,
    required this.source,
    required this.x,
    required this.y,
    required this.spacing,
    required this.top,
    required this.bottom,
    required this.left,
    required this.right,
    required this._contentBounds,
  });

  /// Identifica o quadro mesmo quando ele muda de posição.
  final int id;
  final SpriteFrame source;

  /// Deslocamento do desenho dentro do quadro, em pixels.
  final int x;
  final int y;

  /// Pixels escondidos nos quatro lados.
  final int spacing;

  /// Pixels escondidos em cada lado, somados a [spacing].
  final int top;
  final int bottom;
  final int left;
  final int right;

  final PixelRect? _contentBounds;

  int get width => source.width;
  int get height => source.height;

  /// A parte do recorte que aparece, em coordenadas dele.
  PixelRect get visible => (
    left: spacing + left,
    top: spacing + top,
    width: width - 2 * spacing - left - right,
    height: height - 2 * spacing - top - bottom,
  );

  /// Menor retângulo com o sprite visível, já deslocado. `null` quando não há
  /// nada para ver.
  PixelRect? get spriteBounds {
    final b = _contentBounds;
    if (b == null) return null;
    return (left: b.left + x, top: b.top + y, width: b.width, height: b.height);
  }

  bool get isEdited =>
      x != 0 ||
      y != 0 ||
      spacing != 0 ||
      top != 0 ||
      bottom != 0 ||
      left != 0 ||
      right != 0;

  /// O deslocamento para no tamanho do quadro: mais que isso, o desenho já
  /// saiu inteiro da área.
  EditorFrame movedTo({int? x, int? y}) => _copyWith(
    x: (x ?? this.x).clamp(-width, width),
    y: (y ?? this.y).clamp(-height, height),
  );

  /// Muda um dos lados. O valor para antes de esconder o quadro inteiro.
  EditorFrame trimmed({
    int? spacing,
    int? top,
    int? bottom,
    int? left,
    int? right,
  }) {
    int? limit(int? value, int room) => value?.clamp(0, math.max(0, room));

    final free = visible;
    final next = _copyWith(
      spacing: limit(
        spacing,
        this.spacing + (math.min(free.width, free.height) - 1) ~/ 2,
      ),
      top: limit(top, this.top + free.height - 1),
      bottom: limit(bottom, this.bottom + free.height - 1),
      left: limit(left, this.left + free.width - 1),
      right: limit(right, this.right + free.width - 1),
    );
    if (next.visible == free) return this;
    return next._copyWith(
      contentBounds: () => source.contentBoundsIn(next.visible),
    );
  }

  /// Cópia com outro [id], para duplicar.
  EditorFrame withId(int id) => _copyWith(id: id);

  EditorFrame _copyWith({
    int? id,
    int? x,
    int? y,
    int? spacing,
    int? top,
    int? bottom,
    int? left,
    int? right,
    // Uma função, porque `null` é um valor possível: quadro sem nada visível.
    PixelRect? Function()? contentBounds,
  }) => EditorFrame._(
    id: id ?? this.id,
    source: source,
    x: x ?? this.x,
    y: y ?? this.y,
    spacing: spacing ?? this.spacing,
    top: top ?? this.top,
    bottom: bottom ?? this.bottom,
    left: left ?? this.left,
    right: right ?? this.right,
    contentBounds: contentBounds == null ? _contentBounds : contentBounds(),
  );
}
