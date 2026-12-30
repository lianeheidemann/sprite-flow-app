import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Retângulo em pixels inteiros. Quadro de sprite não tem meio pixel.
typedef PixelRect = ({int left, int top, int width, int height});

extension PixelRectEdges on PixelRect {
  /// Primeira coluna depois do retângulo.
  int get right => left + width;

  /// Primeira linha depois do retângulo.
  int get bottom => top + height;
}

/// Como a folha é recortada em quadros.
///
/// A área útil é a folha menos [margin] em volta, menos o ajuste de cada lado;
/// ela é dividida em [columns] x [rows] células com [spacingX] e [spacingY]
/// entre elas.
@immutable
class SliceSpec {
  const SliceSpec({
    required this.columns,
    required this.rows,
    this.margin = 0,
    this.spacingX = 0,
    this.spacingY = 0,
    this.insetLeft = 0,
    this.insetRight = 0,
    this.insetTop = 0,
    this.insetBottom = 0,
  }) : assert(columns > 0 && rows > 0, 'a grade precisa de ao menos 1x1');

  final int columns;
  final int rows;

  /// Margem uniforme nas quatro bordas, em pixels.
  final int margin;

  /// Espaço entre colunas vizinhas, em pixels.
  final int spacingX;

  /// Espaço entre linhas vizinhas, em pixels.
  final int spacingY;

  /// Ajustes por lado, somados à [margin]. São os sliders "Direita",
  /// "Esquerda", "Superior" e "Inferior", e também os pares +/- das bordas do
  /// preview.
  final int insetLeft;
  final int insetRight;
  final int insetTop;
  final int insetBottom;

  int get frameCount => columns * rows;

  int get _left => margin + insetLeft;
  int get _top => margin + insetTop;
  int get _right => margin + insetRight;
  int get _bottom => margin + insetBottom;

  /// Área da folha que a grade ocupa.
  PixelRect areaIn(int sheetWidth, int sheetHeight) {
    final width = (sheetWidth - _left - _right).clamp(0, sheetWidth);
    final height = (sheetHeight - _top - _bottom).clamp(0, sheetHeight);
    return (left: _left, top: _top, width: width, height: height);
  }

  /// Tamanho de um quadro. Sobras da divisão ficam de fora, à direita e
  /// embaixo — melhor perder uma coluna de pixels do que distorcer o quadro.
  ({int width, int height}) frameSizeIn(int sheetWidth, int sheetHeight) {
    final area = areaIn(sheetWidth, sheetHeight);
    final width = (area.width - spacingX * (columns - 1)) ~/ columns;
    final height = (area.height - spacingY * (rows - 1)) ~/ rows;
    return (
      width: width.clamp(0, sheetWidth),
      height: height.clamp(0, sheetHeight),
    );
  }

  /// `true` quando a grade cabe na folha e todo quadro tem área.
  bool fitsIn(int sheetWidth, int sheetHeight) {
    final size = frameSizeIn(sheetWidth, sheetHeight);
    return size.width > 0 && size.height > 0;
  }

  /// Retângulo do quadro [index], em ordem de leitura (esquerda para direita,
  /// de cima para baixo).
  PixelRect frameRect(int index, int sheetWidth, int sheetHeight) {
    assert(index >= 0 && index < frameCount, 'quadro $index fora da grade');
    final area = areaIn(sheetWidth, sheetHeight);
    final size = frameSizeIn(sheetWidth, sheetHeight);
    final column = index % columns;
    final row = index ~/ columns;
    return (
      left: area.left + column * (size.width + spacingX),
      top: area.top + row * (size.height + spacingY),
      width: size.width,
      height: size.height,
    );
  }

  /// Os vãos entre colunas vizinhas, em pixels da folha: de onde um quadro
  /// termina até onde o próximo começa. Sem espaçamento, os dois coincidem.
  List<({int start, int end})> columnGaps(int sheetWidth, int sheetHeight) => [
    for (var c = 1; c < columns; c++)
      (
        start: frameRect(c - 1, sheetWidth, sheetHeight).right,
        end: frameRect(c, sheetWidth, sheetHeight).left,
      ),
  ];

  /// O mesmo que [columnGaps], entre linhas.
  List<({int start, int end})> rowGaps(int sheetWidth, int sheetHeight) => [
    for (var r = 1; r < rows; r++)
      (
        start: frameRect((r - 1) * columns, sheetWidth, sheetHeight).bottom,
        end: frameRect(r * columns, sheetWidth, sheetHeight).top,
      ),
  ];

  /// O maior espaçamento, igual nos dois eixos, em que todo quadro ainda tem
  /// área. Zero quando há um quadro só.
  int maxSpacingIn(int sheetWidth, int sheetHeight) {
    final area = areaIn(sheetWidth, sheetHeight);
    final limits = [
      if (columns > 1) (area.width - columns) ~/ (columns - 1),
      if (rows > 1) (area.height - rows) ~/ (rows - 1),
    ];
    return limits.isEmpty ? 0 : math.max(0, limits.reduce(math.min));
  }

  SliceSpec copyWith({
    int? columns,
    int? rows,
    int? margin,
    int? spacingX,
    int? spacingY,
    int? insetLeft,
    int? insetRight,
    int? insetTop,
    int? insetBottom,
  }) {
    return SliceSpec(
      columns: columns ?? this.columns,
      rows: rows ?? this.rows,
      margin: margin ?? this.margin,
      spacingX: spacingX ?? this.spacingX,
      spacingY: spacingY ?? this.spacingY,
      insetLeft: insetLeft ?? this.insetLeft,
      insetRight: insetRight ?? this.insetRight,
      insetTop: insetTop ?? this.insetTop,
      insetBottom: insetBottom ?? this.insetBottom,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SliceSpec &&
          other.columns == columns &&
          other.rows == rows &&
          other.margin == margin &&
          other.spacingX == spacingX &&
          other.spacingY == spacingY &&
          other.insetLeft == insetLeft &&
          other.insetRight == insetRight &&
          other.insetTop == insetTop &&
          other.insetBottom == insetBottom;

  @override
  int get hashCode => Object.hash(
    columns,
    rows,
    margin,
    spacingX,
    spacingY,
    insetLeft,
    insetRight,
    insetTop,
    insetBottom,
  );

  @override
  String toString() =>
      'SliceSpec(${columns}x$rows, margem $margin, espaçamento $spacingX/$spacingY, '
      'bordas $insetLeft/$insetRight/$insetTop/$insetBottom)';
}
