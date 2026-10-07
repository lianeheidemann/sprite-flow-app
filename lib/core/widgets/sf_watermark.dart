import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';

/// Marca d'água do logo no fundo da tela de importação (nó `42:597` do Figma,
/// 354 x 338 com 7% de opacidade).
class SfWatermark extends StatelessWidget {
  const SfWatermark({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: AppDimens.watermarkOpacity,
              child: FractionallySizedBox(
                widthFactor: 0.84,
                child: Image.asset(
                  'assets/images/spriteflow_logo.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        ?child,
      ],
    );
  }
}
