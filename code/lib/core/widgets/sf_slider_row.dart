import 'package:flutter/material.dart';

import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/sf_glyphs.dart';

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
    this.onChangeEnd,
    this.valueLabel,
    this.trailing,
    this.ticks = false,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onDecrement,
    this.onIncrement,
  });

  final String label;
  final double value;

  /// O valor por extenso, à direita do rótulo ("100%").
  final String? valueLabel;

  /// Um controle à direita do rótulo, como um campo com o valor.
  final Widget? trailing;

  /// Barra azul com uma marca em cada passo, para escolher um valor exato.
  final bool ticks;

  /// Quando a pessoa solta a barra.
  final ValueChanged<double>? onChangeEnd;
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
    final active = ticks ? theme.colorScheme.primary : sf.sliderActive;
    final hasSteppers = onDecrement != null || onIncrement != null;

    final slider = SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 3,
        activeTrackColor: active,
        inactiveTrackColor: sf.sliderTrack,
        thumbColor: active,
        overlayColor: active.withValues(alpha: 0.12),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
        trackShape: const RoundedRectSliderTrackShape(),
        padding: EdgeInsets.zero,
        tickMarkShape: ticks
            ? const RoundSliderTickMarkShape(tickMarkRadius: 2)
            : null,
        activeTickMarkColor: ticks ? theme.colorScheme.onSurface : null,
        inactiveTickMarkColor: ticks ? sf.onSurfaceMuted : null,
      ),
      child: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
        onChangeEnd: onChangeEnd,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            if (valueLabel case final value?)
              Text(
                value,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ?trailing,
          ],
        ),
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
          width: AppDimens.roundStepSize,
          height: AppDimens.roundStepSize,
          child: Center(
            child: Text(symbol, style: theme.textTheme.labelMedium),
          ),
        ),
      ),
    );
  }
}
