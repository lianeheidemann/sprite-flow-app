import 'dart:math' as math;
import 'dart:typed_data';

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
  final runs = contentRuns(occupied);
  final regular = _isRegular(runs);
  final blocks = regular ? runs : mergeSpriteBlocks(runs);
  if (blocks.isEmpty) {
    return (count: 1, margin: 0, spacing: 0, certain: false);
  }

  // 1. Grade uniforme sem margem nem espaçamento: o maior número de células
  //    em que cada bloco cabe inteiro numa célula e nenhuma fica vazia. Numa
  //    sequência regular, cada bloco é um sprite: não vale juntar vários.
  final uniform = _uniformCount(blocks, length);
  if (uniform != null && (!regular || uniform == blocks.length)) {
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

/// `true` quando os trechos já parecem um sprite cada: tamanhos parecidos e
/// centros a distâncias quase iguais. Partes de um mesmo sprite (ex.: asas)
/// ficam mais perto umas das outras do que do sprite vizinho.
bool _isRegular(List<ContentRun> runs) {
  if (runs.length < 3) {
    return false;
  }
  final sizes = [for (final run in runs) run.end - run.start]..sort();
  if (sizes.first < sizes[sizes.length ~/ 2] / 2) {
    return false;
  }
  double center(ContentRun run) => (run.start + run.end) / 2;
  final first = center(runs.first);
  final pitch = (center(runs.last) - first) / (runs.length - 1);
  for (var i = 0; i < runs.length; i++) {
    if ((center(runs[i]) - (first + i * pitch)).abs() > pitch / 8) {
      return false;
    }
  }
  return true;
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
