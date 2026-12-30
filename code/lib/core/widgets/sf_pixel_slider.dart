import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:spriteflow/core/widgets/sf_slider_row.dart';

/// Controle deslizante de uma medida em pixels inteiros, a partir de zero.
class SfPixelSlider extends StatelessWidget {
  const SfPixelSlider({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    this.steppers = false,
  });

  final String label;
  final int value;

  /// O fim do trilho. Pode ser zero, quando não há o que ajustar.
  final int max;
  final ValueChanged<int> onChanged;

  /// Mostra os botões − e + nas pontas, que mudam um pixel por vez.
  final bool steppers;

  @override
  Widget build(BuildContext context) => SfSliderRow(
    label: label,
    value: value.toDouble(),
    max: math.max(1, max).toDouble(),
    onChanged: (v) => onChanged(v.round()),
    onDecrement: steppers ? () => onChanged(value - 1) : null,
    onIncrement: steppers ? () => onChanged(math.min(value + 1, max)) : null,
  );
}
