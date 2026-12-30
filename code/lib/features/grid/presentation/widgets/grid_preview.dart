import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/sf_colors.dart';
import '../../../import/domain/sprite_sheet.dart';
import '../../domain/slice_spec.dart';

/// Qual borda um par de botões +/- controla.
enum GridEdge { left, right, top, bottom }

/// Preview da folha com as linhas da grade por cima e os pares +/- nas quatro
/// bordas.
///
/// Cada par empurra ou puxa o recorte daquele lado em 1 px — é o gêmeo
/// discreto dos sliders "Superior", "Inferior", "Direita" e "Esquerda".
class GridPreview extends StatelessWidget {
  const GridPreview({
    super.key,
    required this.sheet,
    required this.spec,
    required this.onEdgeChanged,
  });

  final SpriteSheet sheet;
  final SliceSpec spec;

  /// Recebe a borda e o delta (+1 ou -1).
  final void Function(GridEdge edge, int delta) onEdgeChanged;

  /// 368 x 220 no frame de 425 do Figma.
  static const _alturaTela = 220.0;

  /// Espaço reservado para os botões das bordas.
  static const _calha = 26.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _alturaTela,
      child: Row(
        children: [
          _ParDeBordas(
            eixo: Axis.vertical,
            onChanged: (d) => onEdgeChanged(GridEdge.left, d),
            rotulo: AppL10n.of(context).gridLeft,
          ),
          Expanded(
            child: Column(
              children: [
                _ParDeBordas(
                  eixo: Axis.horizontal,
                  onChanged: (d) => onEdgeChanged(GridEdge.top, d),
                  rotulo: AppL10n.of(context).gridTop,
                ),
                Expanded(
                  child: _Tela(sheet: sheet, spec: spec),
                ),
                _ParDeBordas(
                  eixo: Axis.horizontal,
                  onChanged: (d) => onEdgeChanged(GridEdge.bottom, d),
                  rotulo: AppL10n.of(context).gridBottom,
                ),
              ],
            ),
          ),
          _ParDeBordas(
            eixo: Axis.vertical,
            onChanged: (d) => onEdgeChanged(GridEdge.right, d),
            rotulo: AppL10n.of(context).gridRight,
          ),
        ],
      ),
    );
  }
}

class _Tela extends StatelessWidget {
  const _Tela({required this.sheet, required this.spec});

  final SpriteSheet sheet;
  final SliceSpec spec;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // A folha cabe inteira, sem distorcer; a escala serve também para
        // posicionar as linhas da grade em cima dela.
        final escala = math.min(
          constraints.maxWidth / sheet.width,
          constraints.maxHeight / sheet.height,
        );
        final largura = sheet.width * escala;
        final altura = sheet.height * escala;

        return Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.radiusControl),
            child: SizedBox(
              width: largura,
              height: altura,
              child: Stack(
                fit: StackFit.expand,
                children: [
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
                      cor: Theme.of(context).colorScheme.onSurface,
                      corDoVao: Theme.of(context).scaffoldBackgroundColor
                          .withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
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
      ..color = cor.withValues(alpha: 0.55)
      ..strokeWidth = 1
      ..isAntiAlias = false;
    final contorno = Paint()
      ..color = cor.withValues(alpha: 0.85)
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

/// Par ⊖ ⊕ de uma borda.
class _ParDeBordas extends StatelessWidget {
  const _ParDeBordas({
    required this.eixo,
    required this.onChanged,
    required this.rotulo,
  });

  final Axis eixo;
  final ValueChanged<int> onChanged;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final botoes = [
      _BotaoDeBorda(
        icone: LucideIcons.circleMinus,
        tooltip: l10n.a11yGridDecrease(rotulo),
        onPressed: () => onChanged(-1),
      ),
      _BotaoDeBorda(
        icone: LucideIcons.circlePlus,
        tooltip: l10n.a11yGridIncrease(rotulo),
        onPressed: () => onChanged(1),
      ),
    ];

    return SizedBox(
      width: eixo == Axis.vertical ? GridPreview._calha : null,
      height: eixo == Axis.horizontal ? GridPreview._calha : null,
      child: Flex(
        direction: eixo,
        mainAxisAlignment: MainAxisAlignment.center,
        children: botoes,
      ),
    );
  }
}

class _BotaoDeBorda extends StatelessWidget {
  const _BotaoDeBorda({
    required this.icone,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icone;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icone, size: 22, color: context.sf.onSurfaceMuted),
      style: IconButton.styleFrom(
        minimumSize: const Size(26, 26),
        fixedSize: const Size(26, 26),
        maximumSize: const Size(26, 26),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
