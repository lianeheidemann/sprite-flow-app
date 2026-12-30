import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/import/import.dart';

/// Preview da folha com as linhas da grade por cima.
class GridPreview extends StatelessWidget {
  const GridPreview({
    super.key,
    required this.sheet,
    required this.spec,
    required this.lineColor,
    this.background,
  });

  final SpriteSheet sheet;
  final SliceSpec spec;
  final Color lineColor;

  /// Aparece nas partes transparentes. `null` deixa ver o card.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // A folha cabe inteira, sem distorcer; a escala serve também para
        // posicionar as linhas da grade em cima dela.
        final scale = math.min(
          constraints.maxWidth / sheet.width,
          AppDimens.gridPreviewMaxHeight / sheet.height,
        );
        final width = sheet.width * scale;
        final height = sheet.height * scale;

        return Center(
          // Cantos retos: arredondar cortaria o contorno da grade.
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (background case final color?) ColoredBox(color: color),
                Image.memory(
                  sheet.bytes,
                  fit: BoxFit.fill,
                  // Pixel art: interpolar borraria os quadros.
                  filterQuality: FilterQuality.none,
                ),
                CustomPaint(
                  painter: _GridPainter(
                    spec: spec,
                    sheetWidth: sheet.width,
                    sheetHeight: sheet.height,
                    scale: scale,
                    color: lineColor,
                    gapColor: Theme.of(context).scaffoldBackgroundColor
                        .withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({
    required this.spec,
    required this.sheetWidth,
    required this.sheetHeight,
    required this.scale,
    required this.color,
    required this.gapColor,
  });

  final SliceSpec spec;
  final int sheetWidth;
  final int sheetHeight;
  final double scale;
  final Color color;
  final Color gapColor;

  @override
  void paint(Canvas canvas, Size size) {
    final area = spec.areaIn(sheetWidth, sheetHeight);
    if (area.width <= 0 || area.height <= 0) return;

    final inner = Paint()
      ..color = color.withValues(alpha: 0.8)
      ..strokeWidth = 1
      ..isAntiAlias = false;
    final outline = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke
      ..isAntiAlias = false;

    // Contorno da área útil: mostra margem e bordas de uma vez.
    canvas.drawRect(
      Rect.fromLTWH(
        area.left * scale,
        area.top * scale,
        area.width * scale,
        area.height * scale,
      ),
      outline,
    );

    final top = area.top * scale;
    final bottom = (area.top + area.height) * scale;
    final left = area.left * scale;
    final right = (area.left + area.width) * scale;
    final columnGaps = [
      for (final gap in spec.columnGaps(sheetWidth, sheetHeight))
        Rect.fromLTRB(gap.start * scale, top, gap.end * scale, bottom),
    ];
    final rowGaps = [
      for (final gap in spec.rowGaps(sheetWidth, sheetHeight))
        Rect.fromLTRB(left, gap.start * scale, right, gap.end * scale),
    ];

    // O que o espaçamento descarta fica escurecido. Um caminho só, para os
    // cruzamentos não escurecerem duas vezes.
    canvas.drawPath(
      [
        ...columnGaps,
        ...rowGaps,
      ].fold(Path(), (path, gap) => path..addRect(gap)),
      Paint()..color = gapColor,
    );
    for (final gap in columnGaps) {
      canvas
        ..drawLine(gap.topLeft, gap.bottomLeft, inner)
        ..drawLine(gap.topRight, gap.bottomRight, inner);
    }
    for (final gap in rowGaps) {
      canvas
        ..drawLine(gap.topLeft, gap.topRight, inner)
        ..drawLine(gap.bottomLeft, gap.bottomRight, inner);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) =>
      old.spec != spec ||
      old.scale != scale ||
      old.color != color ||
      old.gapColor != gapColor ||
      old.sheetWidth != sheetWidth ||
      old.sheetHeight != sheetHeight;
}
