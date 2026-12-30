import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';

/// Alvo de "adicionar imagem" da tela vazia.
///
/// O Figma tem um nó `Add Image` (`42:599`) de 207 x 136 solto no canvas, fora
/// do frame da tela e sem render disponível — então a aparência aqui é
/// reconstruída com os tokens do design system, mantendo só a caixa medida.
class AddImageTarget extends StatelessWidget {
  const AddImageTarget({super.key, this.onPressed});

  static const width = 207.0;
  static const height = 136.0;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sf = context.sf;
    final l10n = AppL10n.of(context);
    final shape = BorderRadius.circular(AppDimens.radiusCard);

    return Semantics(
      button: true,
      label: l10n.importAddImage,
      child: Material(
        color: sf.surfaceInput,
        borderRadius: shape,
        child: InkWell(
          onTap: onPressed,
          borderRadius: shape,
          child: Ink(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: shape,
              border: Border.all(color: theme.colorScheme.outline),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  LucideIcons.imagePlus,
                  size: 32,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: AppDimens.gapMd),
                Text(l10n.importAddImage, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppDimens.gapXs),
                Text(
                  l10n.importAddImageHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: sf.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
