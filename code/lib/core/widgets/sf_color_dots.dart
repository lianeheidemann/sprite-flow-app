import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';

/// Bolinhas para escolher uma cor. A escolhida ganha um anel azul.
class SfColorDots extends StatelessWidget {
  const SfColorDots({
    super.key,
    required this.colors,
    required this.selectedIndex,
    required this.onChanged,
  });

  /// Cada cor com o seu nome, que aparece no `tooltip`.
  final List<({Color color, String name})> colors;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (i, (:color, :name)) in colors.indexed)
          Tooltip(
            message: name,
            excludeFromSemantics: true,
            child: Semantics(
              label: name,
              button: true,
              selected: i == selectedIndex,
              child: InkResponse(
                onTap: () => onChanged(i),
                radius: AppDimens.colorDotArea / 2,
                child: SizedBox.square(
                  dimension: AppDimens.colorDotArea,
                  child: Center(
                    child: Container(
                      width: AppDimens.colorDotSize,
                      height: AppDimens.colorDotSize,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i == selectedIndex
                              ? scheme.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                          // Sem ela, o preto sumiria no fundo do card.
                          border: Border.all(color: scheme.outline),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
