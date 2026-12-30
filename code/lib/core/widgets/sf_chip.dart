import 'package:flutter/material.dart';

import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';

/// Chip informativo de contagem — "16 quadros · 74 × 50 px cada", "Todos".
class SfCountChip extends StatelessWidget {
  const SfCountChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: AppDimens.chipHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.gapSm),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.sf.accentChip,
        borderRadius: BorderRadius.circular(AppDimens.radiusChip),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

/// Pílula que mostra o que será alterado: "Todos" ou "Quadro 4". Com
/// [onPressed], alterna.
class SfPill extends StatelessWidget {
  const SfPill({
    super.key,
    required this.label,
    this.selected = false,
    this.tooltip,
    this.onPressed,
  });

  final String label;
  final bool selected;
  final String? tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pill = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: SizedBox(
        height: AppDimens.pillTouchHeight,
        child: Center(
          widthFactor: 1,
          child: Container(
            height: AppDimens.chipHeight,
            constraints: const BoxConstraints(minWidth: AppDimens.pillMinWidth),
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.gapSm),
            decoration: ShapeDecoration(
              color: selected ? context.sf.selected : context.sf.surfaceInput,
              shape: StadiumBorder(
                side: BorderSide(
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                ),
              ),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(label, style: theme.textTheme.labelSmall),
            ),
          ),
        ),
      ),
    );
    final tooltip = this.tooltip;
    if (tooltip == null) return pill;
    return Tooltip(
      message: tooltip,
      child: Semantics(button: true, child: pill),
    );
  }
}

/// Chip selecionável — formatos de exportação (GIF, APNG, Sprite sheet, ...).
class SfChoiceChip extends StatelessWidget {
  const SfChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shape = BorderRadius.circular(AppDimens.radiusControl);
    final leadingIcon = this.leadingIcon;
    final trailingIcon = this.trailingIcon;

    return Material(
      color: selected ? context.sf.selected : context.sf.surfaceInput,
      shape: RoundedRectangleBorder(
        borderRadius: shape,
        side: BorderSide(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.outline,
        ),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: shape,
        child: Container(
          height: AppDimens.buttonHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.gapMd),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 14, color: theme.colorScheme.onSurface),
                const SizedBox(width: AppDimens.gapXs),
              ],
              Text(label, style: theme.textTheme.labelMedium),
              if (trailingIcon != null) ...[
                const SizedBox(width: AppDimens.gapXs),
                Icon(trailingIcon, size: 14, color: context.sf.onSurfaceMuted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
