import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../theme/sf_colors.dart';

/// Ícone pintado com a cor em uso. Cada toque passa para a próxima.
class SfColorButton extends StatelessWidget {
  const SfColorButton({
    super.key,
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Uma cor escura sumiria no fundo do app, então ganha um fundo claro.
    final dark = color.computeLuminance() < 0.05;
    final shape = BorderRadius.circular(AppDimens.radiusControl);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        child: Material(
          color: dark ? scheme.onSurface : context.sf.surfaceInput,
          shape: RoundedRectangleBorder(
            borderRadius: shape,
            side: BorderSide(color: scheme.outline),
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: shape,
            child: SizedBox.square(
              dimension: AppDimens.colorButtonSize,
              child: Icon(
                icon,
                size: AppDimens.colorButtonIconSize,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
