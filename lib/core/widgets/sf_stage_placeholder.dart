import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../theme/app_dimens.dart';
import '../theme/sf_colors.dart';

/// Conteúdo temporário das telas que ainda não existem.
///
/// Cada etapa substitui a sua. Quando a última sair, este widget some.
class SfStagePlaceholder extends StatelessWidget {
  const SfStagePlaceholder({super.key, required this.stage});

  /// Número da etapa do roadmap em que a tela será construída.
  final int stage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppL10n.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.placeholderHeadline, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppDimens.gapSm),
            Text(
              l10n.placeholderBody(stage),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: context.sf.onSurfaceMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
