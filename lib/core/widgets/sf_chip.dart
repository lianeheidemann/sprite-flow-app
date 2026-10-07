import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../theme/sf_colors.dart';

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
      borderRadius: shape,
      child: InkWell(
        onTap: onPressed,
        borderRadius: shape,
        child: Container(
          height: AppDimens.buttonHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.gapMd),
          alignment: Alignment.center,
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
