import 'dart:math' as math;
import 'dart:typed_data';

import 'package:spriteflow/features/grid/domain/content_reader.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';

/// Uma "ilha": pixels de conteúdo ligados entre si (vizinhança 8), em
/// coordenadas do original. Normalmente, um sprite (ou uma parte solta dele).
typedef SpriteIsland = ({
  PixelRect bounds,
  double centerX,
  double centerY,

  /// Número de pixels de conteúdo.
  int mass,
});

/// Uma leitura do conteúdo da imagem: os perfis de ocupação (`1` = coluna ou
/// linha com conteúdo) e as ilhas, da maior para a menor.
typedef ContentScan = ({
  Uint8List occupiedColumns,
  Uint8List occupiedRows,
  List<SpriteIsland> islands,
});

/// Limite de trechos de linha para achar ilhas. Acima dele (ruído extremo,
/// pontilhado), as ilhas ficam vazias e a detecção usa só os perfis.
const maxIslandRuns = 4000000;

/// Ilhas principais: com pelo menos esta fração da massa da maior. Ficam de
/// fora brilhos, poeira e sombras pequenas.
const majorIslandFraction = 0.2;

/// Percorre os pixels uma vez: perfis de ocupação e ilhas.
///
/// As ilhas saem de trechos contínuos de cada linha unidos com os da linha
/// anterior (union-find), sem um rótulo por pixel: cabe em imagens grandes.
ContentScan scanContent(ContentReader reader, {int maxRuns = maxIslandRuns}) {
  final width = reader.width;
  final height = reader.height;
  final occupiedColumns = Uint8List(width);
  final occupiedRows = Uint8List(height);
  final sets = _RunSets();
  var previous = <_Run>[];
  var overflow = false;

  for (var y = 0; y < height; y++) {
    final current = <_Run>[];
    // Trechos da linha anterior, em ordem: o primeiro que ainda pode
    // encostar no trecho atual.
    var first = 0;
    var x = 0;
    while (x < width) {
      if (!reader.at(x, y)) {
        x++;
        continue;
      }
      final start = x;
      while (x < width && reader.at(x, y)) {
        occupiedColumns[x] = 1;
        x++;
      }
      occupiedRows[y] = 1;
      if (overflow) {
        continue;
      }
      if (sets.length >= maxRuns) {
        overflow = true;
        continue;
      }
      final run = _Run(start, x, sets.add(start, x, y));
      // Vizinhança 8: encosta na diagonal também conta (`end` é exclusivo).
      while (first < previous.length && previous[first].end < start) {
        first++;
      }
      for (var k = first; k < previous.length && previous[k].start <= x; k++) {
        sets.union(run.id, previous[k].id);
      }
      current.add(run);
    }
    previous = current;
  }

  return (
    occupiedColumns: occupiedColumns,
    occupiedRows: occupiedRows,
    islands: overflow ? const [] : sets.islands(),
  );
}

/// As ilhas principais (ver [majorIslandFraction]), da maior para a menor.
List<SpriteIsland> majorIslands(List<SpriteIsland> islands) {
  if (islands.isEmpty) {
    return const [];
  }
  final largest = islands.map((island) => island.mass).reduce(math.max);
  return [
    for (final island in islands)
      if (island.mass >= largest * majorIslandFraction) island,
  ]..sort((a, b) => b.mass.compareTo(a.mass));
}

final class _Run {
  const _Run(this.start, this.end, this.id);

  final int start;
  final int end;
  final int id;
}

/// Union-find de trechos de linha, com as somas de cada trecho.
final class _RunSets {
  var _parent = Int32List(1024);
  var _starts = Int32List(1024);
  var _ends = Int32List(1024);
  var _rows = Int32List(1024);
  int length = 0;

  int add(int start, int end, int y) {
    if (length == _parent.length) {
      _parent = _grow(_parent);
      _starts = _grow(_starts);
      _ends = _grow(_ends);
      _rows = _grow(_rows);
    }
    _parent[length] = length;
    _starts[length] = start;
    _ends[length] = end;
    _rows[length] = y;
    return length++;
  }

  int find(int id) {
    var root = id;
    while (_parent[root] != root) {
      root = _parent[root];
    }
    // Encurta o caminho para as próximas buscas.
    var node = id;
    while (_parent[node] != root) {
      final next = _parent[node];
      _parent[node] = root;
      node = next;
    }
    return root;
  }

  void union(int a, int b) {
    final rootA = find(a);
    final rootB = find(b);
    if (rootA != rootB) {
      // O menor id vira a raiz: o resultado não depende da ordem.
      if (rootA < rootB) {
        _parent[rootB] = rootA;
      } else {
        _parent[rootA] = rootB;
      }
    }
  }

  List<SpriteIsland> islands() {
    final index = <int, int>{};
    final minX = <int>[];
    final minY = <int>[];
    final maxX = <int>[];
    final maxY = <int>[];
    final mass = <int>[];
    final sumX = <double>[];
    final sumY = <double>[];
    for (var id = 0; id < length; id++) {
      final root = find(id);
      final i = index.putIfAbsent(root, () {
        minX.add(_starts[id]);
        minY.add(_rows[id]);
        maxX.add(_ends[id] - 1);
        maxY.add(_rows[id]);
        mass.add(0);
        sumX.add(0);
        sumY.add(0);
        return mass.length - 1;
      });
      final start = _starts[id];
      final end = _ends[id];
      final y = _rows[id];
      final count = end - start;
      minX[i] = math.min(minX[i], start);
      maxX[i] = math.max(maxX[i], end - 1);
      minY[i] = math.min(minY[i], y);
      maxY[i] = math.max(maxY[i], y);
      mass[i] += count;
      // Soma dos x de start a end - 1.
      sumX[i] += (start + end - 1) * count / 2;
      sumY[i] += y.toDouble() * count;
    }
    final islands = [
      for (var i = 0; i < mass.length; i++)
        (
          bounds: (
            left: minX[i],
            top: minY[i],
            width: maxX[i] - minX[i] + 1,
            height: maxY[i] - minY[i] + 1,
          ),
          // Centro do pixel: + 0,5.
          centerX: sumX[i] / mass[i] + 0.5,
          centerY: sumY[i] / mass[i] + 0.5,
          mass: mass[i],
        ),
    ]..sort((a, b) => b.mass.compareTo(a.mass));
    return islands;
  }

  static Int32List _grow(Int32List list) =>
      Int32List(list.length * 2)..setRange(0, list.length, list);
}
