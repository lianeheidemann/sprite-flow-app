import 'package:flutter/material.dart';

import 'package:spriteflow/core/theme/app_dimens.dart';

/// Card padrão: superfície, borda de 1 px, raio 12 e padding de 14.
class SfCard extends StatelessWidget {
  const SfCard({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(AppDimens.cardPadding),
    this.expand = false,
  });

  final Widget child;

  /// Título opcional no topo do card ("Ajuste automático", "Alinhar", ...).
  final String? title;

  /// Widget alinhado à direita do título (chevron, toggle, ...).
  final Widget? trailing;

  final EdgeInsetsGeometry padding;

  /// O conteúdo ocupa toda a altura disponível, em vez de só a dele.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = this.title;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: AppDimens.gapMd),
            ],
            if (expand) Expanded(child: child) else child,
          ],
        ),
      ),
    );
  }
}
