import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Um pixel da imagem.
typedef PixelPoint = ({int x, int y});

/// Um traço da borracha, em pixels da folha importada.
@immutable
class EraserStroke {
  const EraserStroke({required this.points, required this.size, this.color});

  /// Por onde o dedo passou, na ordem.
  final List<PixelPoint> points;

  /// Diâmetro, em pixels.
  final int size;

  /// Cor em `0xRRGGBB`. `null` deixa transparente.
  final int? color;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EraserStroke &&
          other.size == size &&
          other.color == color &&
          listEquals(other.points, points);

  @override
  int get hashCode => Object.hash(size, color, Object.hashAll(points));
}

/// Trecho `[start, end)` de uma linha de pixels.
typedef PixelSpan = ({int start, int end});

/// Os pixels que um traço cobre. A prévia e o arquivo usam os dois o mesmo
/// resultado, então ficam iguais.
class StrokeCoverage {
  StrokeCoverage(int size) : _brush = _brushRows(size), _half = size ~/ 2;

  StrokeCoverage.of(EraserStroke stroke) : this._from(stroke);

  StrokeCoverage._from(EraserStroke stroke)
    : _brush = _brushRows(stroke.size),
      _half = stroke.size ~/ 2 {
    stroke.points.forEach(add);
  }

  final List<PixelSpan> _brush;
  final int _half;
  PixelPoint? _last;

  /// Para cada linha, os trechos cobertos: em ordem e sem se encostar.
  final Map<int, List<PixelSpan>> rows = {};

  /// Leva o traço até [point], sem deixar falhas no caminho.
  void add(PixelPoint point) {
    final from = _last ?? point;
    _last = point;
    final (dx, dy) = (point.x - from.x, point.y - from.y);
    final steps = math.max(dx.abs(), dy.abs());
    if (steps == 0) {
      _stamp(point);
      return;
    }
    for (var i = 1; i <= steps; i++) {
      _stamp((
        x: from.x + (dx * i / steps).round(),
        y: from.y + (dy * i / steps).round(),
      ));
    }
  }

  bool contains(PixelPoint point) =>
      rows[point.y]?.any(
        (span) => point.x >= span.start && point.x < span.end,
      ) ??
      false;

  void _stamp(PixelPoint center) {
    for (final (i, span) in _brush.indexed) {
      _cover(center.y - _half + i, (
        start: center.x - _half + span.start,
        end: center.x - _half + span.end,
      ));
    }
  }

  void _cover(int y, PixelSpan span) {
    final spans = rows[y] ??= [];
    var (:start, :end) = span;
    var first = 0;
    while (first < spans.length && spans[first].end < start) {
      first++;
    }
    var last = first;
    while (last < spans.length && spans[last].start <= end) {
      start = math.min(start, spans[last].start);
      end = math.max(end, spans[last].end);
      last++;
    }
    spans.replaceRange(first, last, [(start: start, end: end)]);
  }

  /// O pincel redondo de [size] pixels, linha por linha.
  static List<PixelSpan> _brushRows(int size) {
    final radius = size / 2;
    return [
      for (var y = 0; y < size; y++)
        () {
          final dy = y + 0.5 - radius;
          final half = math.sqrt(radius * radius - dy * dy);
          return (
            start: (radius - half - 0.5).ceil(),
            end: (radius + half - 0.5).floor() + 1,
          );
        }(),
    ];
  }
}
