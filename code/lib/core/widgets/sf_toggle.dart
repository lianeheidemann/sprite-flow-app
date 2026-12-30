import 'package:flutter/material.dart';

import 'package:spriteflow/core/theme/sf_colors.dart';

/// Switch do "Ajuste automático" — 48 x 23 no Figma.
class SfToggle extends StatelessWidget {
  const SfToggle({super.key, required this.value, this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final sf = context.sf;
    return SizedBox(
      width: 48,
      height: 23,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: sf.toggleOn,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: sf.surfaceInput,
          trackOutlineColor: WidgetStatePropertyAll(
            value ? sf.toggleOn : Theme.of(context).colorScheme.outline,
          ),
        ),
      ),
    );
  }
}
