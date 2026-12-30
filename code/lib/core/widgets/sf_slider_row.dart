import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../theme/sf_colors.dart';
import 'sf_glyphs.dart';

/// Slider rotulado — "Margem", "Espaçamento", "Superior", ...
///
/// Com [onDecrement]/[onIncrement] ganha os botões de menos e mais nas pontas,
/// como no painel "Mover" do editor; sem eles fica só o trilho, como no card
/// "Ajustar" da grade.
class SfSliderRow extends StatelessWidget {
  const SfSliderRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onDecrement,
    this.onIncrement,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final int? divisions;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sf = context.sf;
    final hasSteppers = onDecrement != null || onIncrement != null;

    final slider = SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 3,
        activeTrackColor: sf.sliderActive,
        inactiveTrackColor: sf.sliderTrack,
        thumbColor: sf.sliderActive,
        overlayColor: sf.sliderActive.withValues(alpha: 0.12),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
        trackShape: const RoundedRectSliderTrackShape(),
        padding: EdgeInsets.zero,
      ),
      child: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        const SizedBox(height: AppDimens.gapSm),
        if (!hasSteppers)
          slider
        else
          Row(
            children: [
              _RoundStep(symbol: SfGlyphs.minus, onPressed: onDecrement),
              // O botão do controle passa 8 px das pontas do trilho.
              const SizedBox(width: AppDimens.gapMd),
              Expanded(child: slider),
              const SizedBox(width: AppDimens.gapMd),
              _RoundStep(symbol: SfGlyphs.plus, onPressed: onIncrement),
            ],
          ),
      ],
    );
  }
}

class _RoundStep extends StatelessWidget {
  const _RoundStep({required this.symbol, this.onPressed});

  final String symbol;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: context.sf.surfaceInput,
      shape: CircleBorder(side: BorderSide(color: theme.colorScheme.outline)),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 21,
          height: 21,
          child: Center(
            child: Text(symbol, style: theme.textTheme.labelMedium),
          ),
        ),
      ),
    );
  }
}
