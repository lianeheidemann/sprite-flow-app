import 'package:flutter/material.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';

/// Janela no meio da tela: título, conteúdo e botões lado a lado.
class SfDialog extends StatelessWidget {
  const SfDialog({
    super.key,
    required this.title,
    required this.child,
    required this.actions,
  });

  final String title;
  final Widget child;

  /// A ação principal fica por último, à direita.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      backgroundColor: theme.colorScheme.surface,
      elevation: 0,
      insetPadding: const EdgeInsets.all(AppDimens.gutter),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        side: BorderSide(color: theme.colorScheme.outline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppDimens.dialogMaxWidth),
        // Rola quando o teclado deixa pouco espaço.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.cardPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppDimens.gapMd,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              child,
              Row(
                spacing: AppDimens.gapSm,
                children: [
                  for (final action in actions) Expanded(child: action),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
