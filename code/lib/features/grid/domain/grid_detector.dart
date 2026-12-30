import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/grid/domain/axis_layout.dart';
import 'package:spriteflow/features/grid/domain/content_reader.dart';
import 'package:spriteflow/features/grid/domain/island_layout.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_islands.dart';

/// Quanto a detecção confia na grade encontrada.
enum DetectionConfidence {
  /// Todo quadro tem conteúdo e nenhum pixel de conteúdo fica fora deles.
  high,

  /// A grade é uma estimativa: vale conferir na prévia.
  low,
}

/// O que a leitura da folha descobriu.
@immutable
class GridDetection {
  const GridDetection({
    required this.spec,
    required this.confidence,
    this.islands = const [],
  });

  final SliceSpec spec;
  final DetectionConfidence confidence;

  /// Ilhas principais (os sprites), da maior para a menor. O recorte por
  /// sprite usa para saber quanto cada um passa da sua célula.
  final List<SpriteIsland> islands;
}

/// Detecta colunas, linhas, margens e espaçamentos da folha.
///
/// Percorre os pixels duas vezes, então roda em outro isolate. Devolve `null`
/// só quando a imagem não tem conteúdo nenhum.
Future<GridDetection?> detectGrid(SheetPixels sheet) =>
    compute(detectGridSync, sheet);

/// Versão síncrona, para os testes. Em produção use [detectGrid].
@visibleForTesting
GridDetection? detectGridSync(SheetPixels sheet) {
  final (:rgba, :width, :height) = sheet;
  if (width <= 0 || height <= 0 || rgba.length < width * height * 4) {
    return null;
  }
  final content = ContentReader(sheet);
  return _detectFromScan(content, scanContent(content));
}

GridDetection? _detectFromScan(ContentReader content, ContentScan scan) {
  final occupiedColumns = scan.occupiedColumns;
  final occupiedRows = scan.occupiedRows;
  if (!occupiedRows.contains(1)) {
    return null;
  }

  final byProfile = (
    horizontal: detectAxisLayout(occupiedColumns),
    vertical: detectAxisLayout(occupiedRows),
  );
  final islands = majorIslands(scan.islands);
  final byIslands = _layoutFromIslands(
    islands,
    byProfile,
    occupiedColumns,
    occupiedRows,
  );
  if (byIslands != null) {
    return GridDetection(
      spec: byIslands,
      confidence: DetectionConfidence.high,
      islands: islands,
    );
  }

  final (:horizontal, :vertical) = byProfile;
  final grid = _gridOf(horizontal, vertical);
  final confident =
      horizontal.certain &&
      vertical.certain &&
      _fitsContent(grid, content, occupiedColumns, occupiedRows);
  return GridDetection(
    spec: grid,
    confidence: confident ? DetectionConfidence.high : DetectionConfidence.low,
    islands: islands,
  );
}

/// A margem detectada é igual nos dois lados do eixo e entra nas bordas, que
/// a tela já permite ajustar uma a uma.
SliceSpec _gridOf(AxisLayout horizontal, AxisLayout vertical) => SliceSpec(
  columns: horizontal.count,
  rows: vertical.count,
  insetLeft: horizontal.margin,
  insetRight: horizontal.margin,
  insetTop: vertical.margin,
  insetBottom: vertical.margin,
  spacingX: horizontal.spacing,
  spacingY: vertical.spacing,
);

/// Grade pelas ilhas, quando a projeção junta sprites que estão lado a lado
/// (ex.: asas que invadem a coluna do vizinho, sem nenhuma coluna vazia).
///
/// Só vale se der mais quadros que a projeção e exatamente uma ilha
/// principal por quadro; senão fica o resultado da projeção.
SliceSpec? _layoutFromIslands(
  List<SpriteIsland> islands,
  ({AxisLayout horizontal, AxisLayout vertical}) byProfile,
  Uint8List occupiedColumns,
  Uint8List occupiedRows,
) {
  final width = occupiedColumns.length;
  final height = occupiedRows.length;
  final columns = islandAxisLayout(
    islands,
    contentRuns(occupiedColumns),
    width,
    horizontal: true,
  );
  final rows = islandAxisLayout(
    islands,
    contentRuns(occupiedRows),
    height,
    horizontal: false,
  );
  final useColumns =
      columns != null && columns.count > byProfile.horizontal.count;
  final useRows = rows != null && rows.count > byProfile.vertical.count;
  if (!useColumns && !useRows) {
    return null;
  }
  final horizontal = useColumns ? columns : byProfile.horizontal;
  final vertical = useRows ? rows : byProfile.vertical;
  if (!horizontal.certain || !vertical.certain) {
    return null;
  }
  final grid = _gridOf(horizontal, vertical);
  return _oneIslandPerCell(grid, islands, width, height) ? grid : null;
}

/// `true` quando cada quadro da grade tem o centro de exatamente uma ilha.
bool _oneIslandPerCell(
  SliceSpec grid,
  List<SpriteIsland> islands,
  int width,
  int height,
) {
  if (!grid.fitsIn(width, height)) {
    return false;
  }
  final size = grid.frameSizeIn(width, height);
  final columnIndex = _frameIndexes(
    width,
    grid.columns,
    grid.insetLeft,
    size.width,
    grid.spacingX,
  );
  final rowIndex = _frameIndexes(
    height,
    grid.rows,
    grid.insetTop,
    size.height,
    grid.spacingY,
  );
  final counts = Uint8List(grid.frameCount);
  for (final island in islands) {
    final x = island.centerX.floor().clamp(0, width - 1);
    final y = island.centerY.floor().clamp(0, height - 1);
    final column = columnIndex[x];
    final row = rowIndex[y];
    if (column < 0 || row < 0) {
      return false;
    }
    final frame = row * grid.columns + column;
    if (counts[frame] == 1) {
      return false;
    }
    counts[frame] = 1;
  }
  return !counts.contains(0);
}

/// `true` quando todo quadro tem conteúdo e nada de conteúdo fica fora deles
/// (em margens, espaçamentos ou sobras).
bool _fitsContent(
  SliceSpec grid,
  ContentReader content,
  Uint8List occupiedColumns,
  Uint8List occupiedRows,
) {
  final width = occupiedColumns.length;
  final height = occupiedRows.length;
  if (!grid.fitsIn(width, height)) {
    return false;
  }
  final size = grid.frameSizeIn(width, height);
  final columnIndex = _frameIndexes(
    width,
    grid.columns,
    grid.insetLeft,
    size.width,
    grid.spacingX,
  );
  final rowIndex = _frameIndexes(
    height,
    grid.rows,
    grid.insetTop,
    size.height,
    grid.spacingY,
  );
  for (var x = 0; x < width; x++) {
    if (occupiedColumns[x] == 1 && columnIndex[x] < 0) {
      return false;
    }
  }
  for (var y = 0; y < height; y++) {
    if (occupiedRows[y] == 1 && rowIndex[y] < 0) {
      return false;
    }
  }

  final filled = Uint8List(grid.frameCount);
  var remaining = grid.frameCount;
  for (var y = 0; y < height && remaining > 0; y++) {
    final row = rowIndex[y];
    if (row < 0) {
      continue;
    }
    for (var x = 0; x < width; x++) {
      final column = columnIndex[x];
      if (column < 0 || !content.at(x, y)) {
        continue;
      }
      final frame = row * grid.columns + column;
      if (filled[frame] == 0) {
        filled[frame] = 1;
        remaining--;
      }
    }
  }
  return remaining == 0;
}

/// Para cada posição do eixo, o índice do quadro que a contém (ou −1).
Int32List _frameIndexes(
  int length,
  int count,
  int margin,
  int frame,
  int spacing,
) {
  final indexes = Int32List(length)..fillRange(0, length, -1);
  for (var i = 0; i < count; i++) {
    final start = margin + i * (frame + spacing);
    final end = math.min(start + frame, length);
    indexes.fillRange(start, end, i);
  }
  return indexes;
}
