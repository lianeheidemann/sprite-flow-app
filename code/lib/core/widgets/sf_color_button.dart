import 'package:flutter/material.dart';

import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';

/// Botão que mostra a cor em uso, no ícone ([color]) ou no fundo
/// ([background]). Cada toque passa para a próxima.
class SfColorButton extends StatelessWidget {
  const SfColorButton({
    super.key,
    required this.icon,
    this.color,
    this.background,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final Color? color;
  final Color? background;
  final String tooltip;
  final VoidCallback onPressed;

  static bool _isDark(Color color) => color.computeLuminance() < 0.05;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final light = scheme.onSurface;
    // O outro lado do botão sempre contrasta com a cor mostrada.
    final fill =
        background ??
        (color != null && _isDark(color!) ? light : context.sf.surfaceInput);
    final ink = color ?? (_isDark(fill) ? light : scheme.surface);
    final shape = BorderRadius.circular(AppDimens.radiusControl);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        child: Material(
          color: fill,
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
                color: ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
