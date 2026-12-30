import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';

/// Interrogação ao lado de um título: um toque mostra a explicação, que assim
/// não ocupa a tela.
class SfHelpIcon extends StatelessWidget {
  const SfHelpIcon({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: message,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 6),
      margin: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
      padding: const EdgeInsets.all(AppDimens.gapSm),
      textStyle: theme.textTheme.labelMedium,
      decoration: BoxDecoration(
        color: context.sf.surfaceInput,
        borderRadius: BorderRadius.circular(AppDimens.radiusControl),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: SizedBox.square(
        dimension: AppDimens.helpButtonSize,
        child: Icon(
          LucideIcons.circleHelp,
          size: AppDimens.toggleIconSize,
          color: context.sf.onSurfaceMuted,
        ),
      ),
    );
  }
}
