import 'package:flutter/material.dart';

import 'package:spriteflow/core/theme/app_dimens.dart';

/// Marca d'água do logo no fundo da tela de importação (nó `42:597` do Figma,
/// 354 x 338 de um frame de 425, com 7% de opacidade).
class SfWatermark extends StatelessWidget {
  const SfWatermark({super.key, this.child});

  /// Conteúdo centralizado sobre a marca d'água.
  final Widget? child;

  /// 354 / 425 no Figma.
  static const _larguraRelativa = 0.833;

  @override
  Widget build(BuildContext context) {
    final child = this.child;
    return Stack(
      // Sem `expand`, o Stack se mede pelo filho e a marca d'água encolhe
      // junto com ele.
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: Opacity(
            opacity: AppDimens.watermarkOpacity,
            child: FractionallySizedBox(
              alignment: Alignment.center,
              widthFactor: _larguraRelativa,
              child: Image.asset(
                'assets/images/spriteflow_logo.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        if (child != null) Center(child: child),
      ],
    );
  }
}
