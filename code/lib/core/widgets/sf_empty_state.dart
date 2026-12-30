import 'package:flutter/material.dart';

import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/sf_buttons.dart';

/// Tela sem conteúdo: diz o que falta e leva até lá.
class SfEmptyState extends StatelessWidget {
  const SfEmptyState({
    super.key,
    required this.message,
    required this.action,
    required this.onPressed,
  });

  final String message;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.gapLg),
          SfPrimaryButton(label: action, onPressed: onPressed),
        ],
      ),
    ),
  );
}
