import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../theme/sf_colors.dart';
import 'sf_glyphs.dart';

/// Contador `[−] [valor] [+]` — colunas e linhas da grade, posição X/Y do editor.
class SfStepper extends StatelessWidget {
  const SfStepper({
    super.key,
    required this.value,
    this.label,
    this.onDecrement,
    this.onIncrement,
    this.valueWidth = AppDimens.stepperValueWidth,
    this.expandValue = false,
  });

  /// Texto já formatado ("4", "0 px").
  final String value;

  /// Rótulo acima do contador ("Colunas", "Posição X").
  final String? label;

  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  /// Largura do campo do valor. Ignorada quando [expandValue] é verdadeiro.
  final double valueWidth;

  /// Faz o campo do valor ocupar o espaço que sobra. Use quando o contador
  /// está dentro de um `Expanded` e deve acompanhar a largura disponível.
  final bool expandValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = this.label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(label, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppDimens.gapSm),
        ],
        Row(
          mainAxisSize: expandValue ? MainAxisSize.max : MainAxisSize.min,
          children: [
            _StepperButton(symbol: SfGlyphs.minus, onPressed: onDecrement),
            const SizedBox(width: AppDimens.gapSm),
            if (expandValue)
              Expanded(child: _StepperValue(value: value))
            else
              _StepperValue(value: value, width: valueWidth),
            const SizedBox(width: AppDimens.gapSm),
            _StepperButton(symbol: SfGlyphs.plus, onPressed: onIncrement),
          ],
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.symbol, this.onPressed});

  final String symbol;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shape = BorderRadius.circular(AppDimens.radiusControl);
    return Material(
      color: context.sf.surfaceInput,
      shape: RoundedRectangleBorder(
        borderRadius: shape,
        side: BorderSide(color: theme.colorScheme.outline),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: shape,
        child: SizedBox(
          width: AppDimens.stepperButtonWidth,
          height: AppDimens.controlHeight,
          child: Center(
            child: Text(symbol, style: theme.textTheme.labelMedium),
          ),
        ),
      ),
    );
  }
}

class _StepperValue extends StatelessWidget {
  const _StepperValue({required this.value, this.width});

  final String value;

  /// `null` quando o campo é esticado por um `Expanded`.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: width,
      height: AppDimens.controlHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.sf.surfaceInput,
        borderRadius: BorderRadius.circular(AppDimens.radiusControl),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      // Em telas estreitas, um valor longo encolhe em vez de ser cortado.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(value, style: theme.textTheme.labelMedium),
      ),
    );
  }
}
