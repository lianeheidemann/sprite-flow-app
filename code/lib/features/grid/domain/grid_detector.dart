import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:spriteflow/features/grid/domain/content_reader.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_islands.dart';

export 'content_reader.dart' show SheetPixels, hasTransparency;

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

/// Divisão de um eixo: quantidade de quadros, margem (cada lado) e
/// espaçamento entre quadros. `certain` é falso quando não há como saber
/// (ex.: sprites colados, sem nenhum vão entre eles).
typedef AxisLayout = ({int count, int margin, int spacing, bool certain});

const _minCellSize = 4;
const _maxCellCount = 256;

/// Detecta a divisão de um eixo a partir do perfil de ocupação
/// (`1` = linha/coluna com conteúdo).
AxisLayout detectAxisLayout(Uint8List occupied) {
  final length = occupied.length;
  final blocks = mergeSpriteBlocks(contentRuns(occupied));
  if (blocks.isEmpty) {
    return (count: 1, margin: 0, spacing: 0, certain: false);
  }

  // 1. Grade uniforme sem margem nem espaçamento: o maior número de células
  //    em que cada bloco cabe inteiro numa célula e nenhuma fica vazia.
  final uniform = _uniformCount(blocks, length);
  if (uniform != null) {
    return (count: uniform, margin: 0, spacing: 0, certain: true);
  }

  final count = blocks.length;
  if (count == 1) {
    // Um bloco de borda a borda pode ser vários sprites colados.
    final edgeToEdge = blocks.single.start == 0 && blocks.single.end == length;
    return (count: 1, margin: 0, spacing: 0, certain: !edgeToEdge);
  }

  // 2. Quadros recortados sem folga: blocos do mesmo tamanho, vãos iguais e
  //    margens iguais dos dois lados.
  final exact = _exactCells(blocks, length);
  if (exact != null) {
    return exact;
  }

  // 3. Estimativa: quadros do tamanho do passo médio entre os centros,
  //    centralizados no eixo.
  final firstCenter = (blocks.first.start + blocks.first.end) / 2;
  final lastCenter = (blocks.last.start + blocks.last.end) / 2;
  final pitch = (lastCenter - firstCenter) / (count - 1);
  var frame = pitch.floor();
  if (frame * count > length) {
    frame = length ~/ count;
  }
  return (
    count: count,
    margin: (length - frame * count) ~/ 2,
    spacing: 0,
    certain: true,
  );
}

/// Trecho contínuo `[start, end)` com conteúdo.
typedef ContentRun = ({int start, int end});

/// Trechos contínuos com conteúdo no perfil.
List<ContentRun> contentRuns(Uint8List occupied) {
  final runs = <ContentRun>[];
  int? start;
  for (var i = 0; i <= occupied.length; i++) {
    final filled = i < occupied.length && occupied[i] == 1;
    if (filled && start == null) {
      start = i;
    } else if (!filled && start != null) {
      runs.add((start: start, end: i));
      start = null;
    }
  }
  return runs;
}

/// Junta partes de um mesmo sprite (ex.: asa solta do corpo).
///
/// Os vãos entre sprites costumam ser bem maiores que os vãos dentro de um
/// sprite: procura o maior salto (≥ 2×) entre os vãos ordenados e junta tudo
/// que estiver abaixo dele. Sem salto claro, nada é juntado.
List<ContentRun> mergeSpriteBlocks(List<ContentRun> runs) {
  if (runs.length < 3) {
    return runs;
  }
  final gaps = [
    for (var i = 1; i < runs.length; i++) runs[i].start - runs[i - 1].end,
  ]..sort();
  var threshold = 0;
  var bestRatio = 2.0;
  for (var i = 1; i < gaps.length; i++) {
    final ratio = gaps[i] / math.max(1, gaps[i - 1]);
    if (ratio >= bestRatio) {
      bestRatio = ratio;
      threshold = gaps[i];
    }
  }
  if (threshold == 0) {
    return runs;
  }

  final merged = <ContentRun>[runs.first];
  for (final run in runs.skip(1)) {
    final last = merged.last;
    if (run.start - last.end < threshold) {
      merged[merged.length - 1] = (start: last.start, end: run.end);
    } else {
      merged.add(run);
    }
  }
  return merged;
}

int? _uniformCount(List<ContentRun> blocks, int length) {
  final maxCount = math.min(length ~/ _minCellSize, _maxCellCount);
  for (var count = maxCount; count >= 2; count--) {
    if (length % count != 0) {
      continue;
    }
    final cell = length ~/ count;
    final filled = List<bool>.filled(count, false);
    var fits = true;
    for (final block in blocks) {
      final first = block.start ~/ cell;
      final last = (block.end - 1) ~/ cell;
      if (first != last) {
        fits = false;
        break;
      }
      filled[first] = true;
    }
    if (fits && !filled.contains(false)) {
      return count;
    }
  }
  return null;
}

AxisLayout? _exactCells(List<ContentRun> blocks, int length) {
  final sizes = [for (final b in blocks) b.end - b.start];
  final gaps = [
    for (var i = 1; i < blocks.length; i++) blocks[i].start - blocks[i - 1].end,
  ];
  int spread(List<int> values) =>
      values.reduce(math.max) - values.reduce(math.min);

  final leading = blocks.first.start;
  final trailing = length - blocks.last.end;
  if (spread(sizes) > 1 || spread(gaps) > 1 || (leading - trailing).abs() > 1) {
    return null;
  }
  return (
    count: blocks.length,
    margin: math.min(leading, trailing),
    spacing: gaps.reduce(math.min),
    certain: true,
  );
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
