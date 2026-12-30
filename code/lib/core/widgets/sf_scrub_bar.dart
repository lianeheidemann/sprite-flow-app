import 'package:flutter/material.dart';

import 'package:spriteflow/core/theme/sf_colors.dart';

/// Linha do tempo da prévia: arrastar vai para outro quadro.
class SfScrubBar extends StatelessWidget {
  const SfScrubBar({
    super.key,
    required this.index,
    required this.count,
    required this.label,
    required this.onChanged,
  });

  final int index;
  final int count;

  /// Lido pelo leitor de tela ("Quadro 1 de 16").
  final String label;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final sf = context.sf;
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 3,
        activeTrackColor: sf.scrubThumb,
        inactiveTrackColor: sf.scrubTrack,
        disabledActiveTrackColor: sf.scrubTrack,
        disabledInactiveTrackColor: sf.scrubTrack,
        thumbColor: sf.scrubThumb,
        disabledThumbColor: sf.scrubThumb,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: SliderComponentShape.noOverlay,
        trackShape: const RoundedRectSliderTrackShape(),
        padding: EdgeInsets.zero,
      ),
      child: Slider(
        value: index.toDouble(),
        max: count > 1 ? count - 1 : 1,
        semanticFormatterCallback: (_) => label,
        onChanged: count > 1 ? (v) => onChanged(v.round()) : null,
      ),
    );
  }
}
