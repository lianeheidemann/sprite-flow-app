import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/features/grid/domain/content_reader.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_islands.dart';

import 'helpers/test_sheets.dart';

img.Image _blank(int width, int height) =>
    img.Image(width: width, height: height, numChannels: 4);

void _fill(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2, {
  int alpha = 255,
}) => img.fillRect(
  image,
  x1: x1,
  y1: y1,
  x2: x2,
  y2: y2,
  color: img.ColorRgba8(37, 99, 235, alpha),
);

ContentScan _scan(img.Image image, {int maxRuns = maxIslandRuns}) =>
    scanContent(ContentReader(pixelsOf(image)), maxRuns: maxRuns);

/// Referência simples: busca em largura pixel a pixel.
List<(PixelRect, int)> _naiveIslands(ContentReader reader) {
  final seen = List.generate(
    reader.height,
    (_) => List.filled(reader.width, false),
  );
  final islands = <(PixelRect, int)>[];
  for (var y = 0; y < reader.height; y++) {
    for (var x = 0; x < reader.width; x++) {
      if (seen[y][x] || !reader.at(x, y)) {
        continue;
      }
      var minX = x, maxX = x, minY = y, maxY = y, mass = 0;
      final queue = Queue<(int, int)>()..add((x, y));
      seen[y][x] = true;
      while (queue.isNotEmpty) {
        final (px, py) = queue.removeFirst();
        mass++;
        minX = math.min(minX, px);
        maxX = math.max(maxX, px);
        minY = math.min(minY, py);
        maxY = math.max(maxY, py);
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final nx = px + dx;
            final ny = py + dy;
            if (nx < 0 || ny < 0 || nx >= reader.width || ny >= reader.height) {
              continue;
            }
            if (!seen[ny][nx] && reader.at(nx, ny)) {
              seen[ny][nx] = true;
              queue.add((nx, ny));
            }
          }
        }
      }
      islands.add((
        (
          left: minX,
          top: minY,
          width: maxX - minX + 1,
          height: maxY - minY + 1,
        ),
        mass,
      ));
    }
  }
  return islands;
}

void main() {
  test('separate shapes are separate islands, largest first', () {
    final image = _blank(40, 20);
    _fill(image, 2, 3, 7, 6); // 6 × 4 = 24 px
    _fill(image, 20, 10, 29, 19); // 10 × 10 = 100 px

    final islands = _scan(image).islands;

    expect(islands, hasLength(2));
    expect(islands.first.bounds, (left: 20, top: 10, width: 10, height: 10));
    expect(islands.first.mass, 100);
    expect(islands.first.centerX, 25);
    expect(islands.first.centerY, 15);
    expect(islands.last.bounds, (left: 2, top: 3, width: 6, height: 4));
    expect(islands.last.mass, 24);
  });

  test('pixels touching only at a corner belong to the same island', () {
    final image = _blank(4, 4);
    _fill(image, 0, 0, 0, 0);
    _fill(image, 1, 1, 1, 1);
    _fill(image, 3, 3, 3, 3);

    final islands = _scan(image).islands;

    expect(islands.map((i) => i.mass), [2, 1]);
  });

  test('shapes that split or join over rows stay one island', () {
    // "U": dois braços que só se juntam embaixo; "∩": o contrário.
    final image = _blank(30, 12);
    _fill(image, 0, 0, 1, 9);
    _fill(image, 6, 0, 7, 9);
    _fill(image, 0, 10, 7, 11);
    _fill(image, 20, 0, 27, 1);
    _fill(image, 20, 2, 21, 11);
    _fill(image, 26, 2, 27, 11);

    final islands = _scan(image).islands;

    expect(islands, hasLength(2));
    expect(islands.every((i) => i.bounds.height == 12), isTrue);
  });

  test('almost transparent pixels are not content', () {
    final image = _blank(20, 10);
    _fill(image, 0, 0, 4, 4);
    _fill(image, 10, 0, 14, 4, alpha: 10);

    final scan = _scan(image);

    expect(scan.islands, hasLength(1));
    expect(scan.occupiedColumns.sublist(10, 15), everyElement(0));
  });

  test('matches a pixel-by-pixel search on random images', () {
    final random = math.Random(7);
    for (var round = 0; round < 20; round++) {
      final image = _blank(48, 32);
      for (var y = 0; y < 32; y++) {
        for (var x = 0; x < 48; x++) {
          if (random.nextDouble() < 0.35) {
            image.setPixelRgba(x, y, 0, 0, 0, 255);
          }
        }
      }
      final reader = ContentReader(pixelsOf(image));

      final found = [
        for (final island in scanContent(reader).islands)
          (island.bounds, island.mass),
      ];
      final expected = _naiveIslands(reader);

      int byPosition((PixelRect, int) a, (PixelRect, int) b) {
        final dy = a.$1.top.compareTo(b.$1.top);
        if (dy != 0) {
          return dy;
        }
        final dx = a.$1.left.compareTo(b.$1.left);
        return dx != 0 ? dx : a.$2.compareTo(b.$2);
      }

      expect(
        found..sort(byPosition),
        expected..sort(byPosition),
        reason: 'rodada $round',
      );
    }
  });

  test('profiles are filled the same way detection always did', () {
    final image = buildSheet(columns: 3, rows: 2, cell: 20, sprite: 10);

    final scan = _scan(image);

    expect(scan.occupiedColumns.sublist(0, 5), everyElement(0));
    expect(scan.occupiedColumns.sublist(5, 15), everyElement(1));
    expect(scan.occupiedRows.sublist(25, 35), everyElement(1));
    expect(scan.islands, hasLength(6));
  });

  test('too many runs gives up on islands, not on the profiles', () {
    final image = buildSheet(columns: 3, rows: 1, cell: 20, sprite: 10);

    final scan = _scan(image, maxRuns: 5);

    expect(scan.islands, isEmpty);
    expect(scan.occupiedColumns.sublist(5, 15), everyElement(1));
  });

  test('major islands drop specks, sparkles and small shadows', () {
    final image = _blank(60, 20);
    _fill(image, 0, 0, 9, 9); // 100 px
    _fill(image, 20, 0, 24, 5); // 30 px: 30% da maior
    _fill(image, 40, 0, 42, 2); // 9 px: 9% da maior

    final major = majorIslands(_scan(image).islands);

    expect(major.map((i) => i.mass), [100, 30]);
  });

  test('the overlapping sheet has one island per sprite', () {
    final scan = _scan(buildOverlappingSheet());

    expect(majorIslands(scan.islands), hasLength(8));
    // Nenhuma coluna vazia: a projeção sozinha não separa os sprites.
    expect(scan.occupiedColumns, everyElement(1));
  });
}
