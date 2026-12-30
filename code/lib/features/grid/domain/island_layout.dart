import 'dart:math' as math;

import 'package:spriteflow/features/grid/domain/axis_layout.dart';
import 'package:spriteflow/features/grid/domain/sprite_islands.dart';

/// Divisão de um eixo pelos centros das ilhas, ou `null` quando as ilhas
/// não estão lado a lado nesse eixo ou não formam uma grade regular.
AxisLayout? islandAxisLayout(
  List<SpriteIsland> islands,
  List<ContentRun> runs,
  int length, {
  required bool horizontal,
}) {
  if (islands.length < 2) {
    return null;
  }
  double center(SpriteIsland island) =>
      horizontal ? island.centerX : island.centerY;
  final extents = [
    for (final island in islands)
      horizontal ? island.bounds.width : island.bounds.height,
  ]..sort();
  final split = extents[extents.length ~/ 2] / 2;

  // Lado a lado: um mesmo trecho da projeção com ilhas bem separadas neste
  // eixo. Partes soltas de um sprite já ficam em trechos próprios.
  final sideBySide = runs.any((run) {
    final inside = [
      for (final island in islands)
        if (center(island) >= run.start && center(island) < run.end)
          center(island),
    ];
    return inside.length >= 2 &&
        inside.reduce(math.max) - inside.reduce(math.min) > split;
  });
  if (!sideBySide) {
    return null;
  }

  // Grupos de centros (colunas ou linhas), separados por vãos grandes.
  final centers = islands.map(center).toList()..sort();
  final groups = <List<double>>[
    [centers.first],
  ];
  for (final value in centers.skip(1)) {
    if (value - groups.last.last > split) {
      groups.add([value]);
    } else {
      groups.last.add(value);
    }
  }
  final count = groups.length;
  if (count < 2) {
    return null;
  }
  final means = [
    for (final group in groups) group.reduce((a, b) => a + b) / group.length,
  ];
  final pitch = (means.last - means.first) / (count - 1);
  for (var i = 0; i < count; i++) {
    if ((means[i] - (means.first + i * pitch)).abs() > pitch / 4) {
      return null;
    }
  }

  bool fits(int cell, int margin) {
    if (cell < 1 || margin < 0 || margin + cell * count > length) {
      return false;
    }
    for (var i = 0; i < count; i++) {
      if (((means[i] - margin) / cell).floor() != i) {
        return false;
      }
    }
    return true;
  }

  // 1. Células iguais ocupando o eixo inteiro (margem só da sobra).
  final even = length ~/ count;
  final evenMargin = (length - even * count) ~/ 2;
  if (fits(even, evenMargin)) {
    return (count: count, margin: evenMargin, spacing: 0, certain: true);
  }
  // 2. Células do tamanho do passo, centradas nos sprites.
  final cell = math.min(pitch.round(), even);
  final margin = (means.first - cell / 2)
      .round()
      .clamp(0, math.max(0, length - cell * count))
      .toInt();
  if (fits(cell, margin)) {
    return (count: count, margin: margin, spacing: 0, certain: true);
  }
  return null;
}
