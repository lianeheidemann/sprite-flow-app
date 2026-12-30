import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';

/// Círculo de uma paleta: uma cor, um degradê ou só um ícone. Com ✓ na escolha
/// em uso.
class SfSwatch extends StatelessWidget {
  const SfSwatch({
    super.key,
    this.color,
    this.gradient,
    this.icon,
    this.selected = false,
    required this.tooltip,
    required this.onPressed,
  });

  final Color? color;
  final Gradient? gradient;
  final IconData? icon;
  final bool selected;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = color ?? context.sf.surfaceInput;
    final dark = gradient != null || fill.computeLuminance() < 0.4;
    final icon = selected ? LucideIcons.check : this.icon;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            width: AppDimens.swatchSize,
            height: AppDimens.swatchSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: gradient == null ? fill : null,
              gradient: gradient,
              border: Border.all(
                color: selected ? scheme.primary : scheme.outline,
                width: selected ? AppDimens.swatchSelectedBorder : 1,
              ),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: icon == null
                  ? null
                  : Icon(
                      icon,
                      size: AppDimens.colorButtonIconSize,
                      color: dark ? scheme.onSurface : scheme.surface,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
