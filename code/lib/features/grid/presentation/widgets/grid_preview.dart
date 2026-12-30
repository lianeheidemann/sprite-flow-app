import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';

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

  /// Folhas altas param aqui; as largas usam só a altura de que precisam.
  static const _alturaMaxima = 220.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // A folha cabe inteira, sem distorcer; a escala serve também para
        // posicionar as linhas da grade em cima dela.
        final escala = math.min(
          constraints.maxWidth / sheet.width,
          _alturaMaxima / sheet.height,
        );
        final largura = sheet.width * escala;
        final altura = sheet.height * escala;

        return Center(
          // Cantos retos: arredondar cortaria o contorno da grade.
          child: SizedBox(
            width: largura,
            height: altura,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (background case final cor?) ColoredBox(color: cor),
                Image.memory(
                  sheet.bytes,
                  fit: BoxFit.fill,
                  // Pixel art: interpolar borraria os quadros.
                  filterQuality: FilterQuality.none,
                ),
                CustomPaint(
                  painter: _LinhasDaGrade(
                    spec: spec,
                    sheetWidth: sheet.width,
                    sheetHeight: sheet.height,
                    escala: escala,
                    cor: lineColor,
                    corDoVao: Theme.of(context).scaffoldBackgroundColor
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

class _LinhasDaGrade extends CustomPainter {
  const _LinhasDaGrade({
    required this.spec,
    required this.sheetWidth,
    required this.sheetHeight,
    required this.escala,
    required this.cor,
    required this.corDoVao,
  });

  final SliceSpec spec;
  final int sheetWidth;
  final int sheetHeight;
  final double escala;
  final Color cor;
  final Color corDoVao;

  @override
  void paint(Canvas canvas, Size size) {
    final area = spec.areaIn(sheetWidth, sheetHeight);
    if (area.width <= 0 || area.height <= 0) return;

    final interna = Paint()
      ..color = cor.withValues(alpha: 0.8)
      ..strokeWidth = 1
      ..isAntiAlias = false;
    final contorno = Paint()
      ..color = cor
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke
      ..isAntiAlias = false;

    // Contorno da área útil: mostra margem e bordas de uma vez.
    canvas.drawRect(
      Rect.fromLTWH(
        area.left * escala,
        area.top * escala,
        area.width * escala,
        area.height * escala,
      ),
      contorno,
    );

    final topo = area.top * escala;
    final base = (area.top + area.height) * escala;
    final esquerda = area.left * escala;
    final direita = (area.left + area.width) * escala;
    final vaos = [
      for (final v in spec.columnGaps(sheetWidth, sheetHeight))
        Rect.fromLTRB(v.start * escala, topo, v.end * escala, base),
    ];
    final vaosDeLinha = [
      for (final v in spec.rowGaps(sheetWidth, sheetHeight))
        Rect.fromLTRB(esquerda, v.start * escala, direita, v.end * escala),
    ];

    // O que o espaçamento descarta fica escurecido. Um caminho só, para os
    // cruzamentos não escurecerem duas vezes.
    canvas.drawPath(
      [
        ...vaos,
        ...vaosDeLinha,
      ].fold(Path(), (caminho, vao) => caminho..addRect(vao)),
      Paint()..color = corDoVao,
    );
    for (final v in vaos) {
      canvas
        ..drawLine(v.topLeft, v.bottomLeft, interna)
        ..drawLine(v.topRight, v.bottomRight, interna);
    }
    for (final v in vaosDeLinha) {
      canvas
        ..drawLine(v.topLeft, v.topRight, interna)
        ..drawLine(v.bottomLeft, v.bottomRight, interna);
    }
  }

  @override
  bool shouldRepaint(_LinhasDaGrade old) =>
      old.spec != spec ||
      old.escala != escala ||
      old.cor != cor ||
      old.corDoVao != corDoVao ||
      old.sheetWidth != sheetWidth ||
      old.sheetHeight != sheetHeight;
}
