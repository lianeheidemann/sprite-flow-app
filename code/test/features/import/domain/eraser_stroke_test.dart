import 'package:flutter_test/flutter_test.dart';
import 'package:spriteflow/features/import/domain/eraser_stroke.dart';

StrokeCoverage _cover(List<PixelPoint> points, int size) =>
    StrokeCoverage.of(EraserStroke(points: points, size: size));

/// A cobertura desenhada, linha por linha, de (0, 0) a ([width], [height]).
List<String> _draw(StrokeCoverage coverage, int width, int height) => [
  for (var y = 0; y < height; y++)
    [
      for (var x = 0; x < width; x++)
        coverage.contains((x: x, y: y)) ? '#' : '.',
    ].join(),
];

void main() {
  test('um toque marca o pincel, que é redondo', () {
    expect(_draw(_cover([(x: 2, y: 2)], 1), 5, 5), [
      '.....',
      '.....',
      '..#..',
      '.....',
      '.....',
    ]);
    expect(_draw(_cover([(x: 2, y: 2)], 5), 5, 5), [
      '.###.',
      '#####',
      '#####',
      '#####',
      '.###.',
    ]);
    expect(_draw(_cover([(x: 1, y: 1)], 2), 3, 3), ['##.', '##.', '...']);
  });

  test('um movimento rápido não deixa falhas', () {
    expect(_draw(_cover([(x: 0, y: 0), (x: 5, y: 5)], 1), 6, 6), [
      '#.....',
      '.#....',
      '..#...',
      '...#..',
      '....#.',
      '.....#',
    ]);
    final line = _cover([(x: 0, y: 1), (x: 90, y: 1)], 3);
    expect(line.rows[1], [(start: -1, end: 92)]);
  });

  test('os trechos de uma linha não se repetem', () {
    final coverage = _cover([(x: 0, y: 0), (x: 9, y: 0), (x: 3, y: 0)], 1)
      ..add((x: 3, y: 4))
      ..add((x: 6, y: 4));
    expect(coverage.rows[0], [(start: 0, end: 10)]);
    expect(coverage.rows[4], [(start: 3, end: 7)]);
  });
}
