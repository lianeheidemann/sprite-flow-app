import 'dart:math' as math;
import 'dart:typed_data';

import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/grid/domain/content_reader.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_islands.dart';

/// Recorte por sprite: cada quadro é a sua célula com uma folga em volta, e
/// só os pixels do sprite da célula entram. Pontas que passam da célula
/// (asas) ficam no quadro certo; pedaços dos vizinhos saem.
///
/// Decisão por componente (pixels de conteúdo ligados, vizinhança 8), pela
/// fração da massa dele que está dentro da célula:
/// - ≥ [ownSpriteFraction]: é o sprite da célula → entra inteiro;
/// - ≤ [foreignSpriteFraction]: é de um vizinho → sai;
/// - entre os dois (ex.: dois sprites encostados): entra só a parte dentro da
///   célula, como no recorte pela grade. Nunca some um sprite.
const ownSpriteFraction = 0.75;

/// Ver [ownSpriteFraction].
const foreignSpriteFraction = 0.25;

/// Pixels quase transparentes (borda suavizada) acompanham o conteúdo a até
/// esta distância.
const _edgeReach = 2;

/// Folga do recorte por sprite: o quanto o sprite que mais passa da própria
/// célula (a que contém o centro dele) avança além dela.
///
/// 0 quando nenhum passa (o recorte é o da grade) ou quando a folga passaria
/// de metade da célula: aí a grade não combina com os sprites.
int spriteCutPadding(
  SliceSpec spec,
  List<SpriteIsland> islands, {
  required int sheetWidth,
  required int sheetHeight,
}) {
  if (!spec.fitsIn(sheetWidth, sheetHeight)) return 0;
  final area = spec.areaIn(sheetWidth, sheetHeight);
  final size = spec.frameSizeIn(sheetWidth, sheetHeight);
  var padding = 0;
  for (final island in islands) {
    final column = ((island.centerX - area.left) / (size.width + spec.spacingX))
        .floor();
    final row = ((island.centerY - area.top) / (size.height + spec.spacingY))
        .floor();
    if (column < 0 || row < 0 || column >= spec.columns || row >= spec.rows) {
      continue;
    }
    final cell = spec.frameRect(
      row * spec.columns + column,
      sheetWidth,
      sheetHeight,
    );
    // O centro caiu no espaço entre dois quadros.
    if (island.centerX >= cell.right || island.centerY >= cell.bottom) continue;
    final bounds = island.bounds;
    padding = [
      padding,
      cell.left - bounds.left,
      cell.top - bounds.top,
      bounds.right - cell.right,
      bounds.bottom - cell.bottom,
    ].reduce(math.max);
  }
  return padding > math.min(size.width, size.height) ~/ 2 ? 0 : padding;
}

/// [cell] com [padding] pixels a mais de cada lado. Pode passar da folha: fora
/// dela, o quadro é transparente.
///
/// A folga é igual dos quatro lados, então todos os quadros têm o mesmo
/// tamanho e a célula fica no centro: a animação não "pula".
PixelRect paddedCell(PixelRect cell, int padding) => (
  left: cell.left - padding,
  top: cell.top - padding,
  width: cell.width + 2 * padding,
  height: cell.height + 2 * padding,
);

/// Os pixels do quadro de [cell] com [padding] de folga e só o sprite dela. O
/// resto fica transparente (ou na cor do fundo, em folhas sem transparência).
///
/// [reader] lê a mesma [sheet]; vem pronto para não reler a folha a cada
/// quadro. Pesado: rode em isolate.
SheetPixels cutSprite(
  SheetPixels sheet,
  ContentReader reader,
  PixelRect cell,
  int padding,
) {
  final rect = paddedCell(cell, padding);
  final out = Uint8List(rect.width * rect.height * 4);
  final (red, green, blue) = reader.background;
  final classes = _classify(reader, rect, cell);

  for (var ry = 0; ry < rect.height; ry++) {
    final y = rect.top + ry;
    for (var rx = 0; rx < rect.width; rx++) {
      final x = rect.left + rx;
      final to = (ry * rect.width + rx) * 4;
      final inSheet = x >= 0 && y >= 0 && x < sheet.width && y < sheet.height;
      final keep =
          inSheet &&
          switch (classes[ry * rect.width + rx]) {
            _kept => true,
            _dropped => false,
            // Sem transparência, o que não é conteúdo é o fundo: fica.
            _ when !reader.usesAlpha => true,
            _ when reader.alphaAt(x, y) == 0 => false,
            _ => _edgePixelKept(classes, rect, cell, rx, ry),
          };
      if (keep) {
        out.setRange(to, to + 4, sheet.rgba, (y * sheet.width + x) * 4);
      } else if (!reader.usesAlpha) {
        out[to] = red;
        out[to + 1] = green;
        out[to + 2] = blue;
        out[to + 3] = 255;
      }
    }
  }
  return (rgba: out, width: rect.width, height: rect.height);
}

/// Pixel de conteúdo que entra no quadro / que sai (de um vizinho). 0: não
/// é conteúdo, ou está fora da imagem.
const _kept = 1;
const _dropped = 2;

/// Janela de busca dos componentes: [rect] com uma célula a mais de cada
/// lado, dentro da imagem. `null` se ficar vazia.
PixelRect? _searchWindow(
  PixelRect rect,
  PixelRect cell,
  int width,
  int height,
) {
  final left = math.max(0, rect.left - cell.width);
  final top = math.max(0, rect.top - cell.height);
  final right = math.min(width, rect.right + cell.width);
  final bottom = math.min(height, rect.bottom + cell.height);
  if (right <= left || bottom <= top) {
    return null;
  }
  return (left: left, top: top, width: right - left, height: bottom - top);
}

/// Classe de cada pixel de [rect] (coordenadas de [reader]): [_kept],
/// [_dropped] ou 0. Cada componente que toca o recorte é seguido inteiro na
/// janela de busca; o que passa dela conta só a parte de dentro.
Uint8List _classify(ContentReader reader, PixelRect rect, PixelRect cell) {
  final classes = Uint8List(math.max(0, rect.width * rect.height));
  final window = _searchWindow(rect, cell, reader.width, reader.height);
  if (window == null || rect.width <= 0 || rect.height <= 0) {
    return classes;
  }
  final windowWidth = window.width;
  final visited = Uint32List((windowWidth * window.height + 31) >> 5);
  bool seen(int i) => visited[i >> 5] & (1 << (i & 31)) != 0;
  void mark(int i) => visited[i >> 5] |= 1 << (i & 31);
  bool inCell(int x, int y) =>
      x >= cell.left && x < cell.right && y >= cell.top && y < cell.bottom;

  final stack = <int>[];
  final inRect = <int>[];
  final startY = math.max(rect.top, window.top);
  final endY = math.min(rect.bottom, window.bottom);
  final startX = math.max(rect.left, window.left);
  final endX = math.min(rect.right, window.right);
  for (var y = startY; y < endY; y++) {
    for (var x = startX; x < endX; x++) {
      final first = (y - window.top) * windowWidth + (x - window.left);
      if (seen(first) || !reader.at(x, y)) {
        continue;
      }
      mark(first);
      stack.add(first);
      inRect.clear();
      var total = 0;
      var inside = 0;
      while (stack.isNotEmpty) {
        final i = stack.removeLast();
        final px = i % windowWidth + window.left;
        final py = i ~/ windowWidth + window.top;
        total++;
        if (inCell(px, py)) {
          inside++;
        }
        if (px >= rect.left &&
            px < rect.right &&
            py >= rect.top &&
            py < rect.bottom) {
          inRect.add((py - rect.top) * rect.width + (px - rect.left));
        }
        for (var dy = -1; dy <= 1; dy++) {
          final ny = py + dy;
          if (ny < window.top || ny >= window.bottom) {
            continue;
          }
          for (var dx = -1; dx <= 1; dx++) {
            final nx = px + dx;
            if (nx < window.left || nx >= window.right) {
              continue;
            }
            final j = (ny - window.top) * windowWidth + (nx - window.left);
            if (!seen(j) && reader.at(nx, ny)) {
              mark(j);
              stack.add(j);
            }
          }
        }
      }
      final fraction = inside / total;
      for (final r in inRect) {
        final px = r % rect.width + rect.left;
        final py = r ~/ rect.width + rect.top;
        classes[r] = fraction >= ownSpriteFraction
            ? _kept
            : fraction <= foreignSpriteFraction
            ? _dropped
            : inCell(px, py)
            ? _kept
            : _dropped;
      }
    }
  }
  return classes;
}

/// Pixel quase transparente (borda suavizada): fica se houver conteúdo do
/// quadro a até [_edgeReach]; sai se só houver conteúdo de vizinhos; sem
/// conteúdo perto, fica só dentro da célula.
bool _edgePixelKept(
  Uint8List classes,
  PixelRect rect,
  PixelRect cell,
  int rx,
  int ry,
) {
  var nearDropped = false;
  for (var dy = -_edgeReach; dy <= _edgeReach; dy++) {
    final y = ry + dy;
    if (y < 0 || y >= rect.height) {
      continue;
    }
    for (var dx = -_edgeReach; dx <= _edgeReach; dx++) {
      final x = rx + dx;
      if (x < 0 || x >= rect.width) {
        continue;
      }
      switch (classes[y * rect.width + x]) {
        case _kept:
          return true;
        case _dropped:
          nearDropped = true;
      }
    }
  }
  if (nearDropped) {
    return false;
  }
  final x = rect.left + rx;
  final y = rect.top + ry;
  return x >= cell.left && x < cell.right && y >= cell.top && y < cell.bottom;
}
