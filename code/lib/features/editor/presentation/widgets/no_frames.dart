import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/import/presentation/import_controller.dart';

/// Sem quadros para mostrar: leva à etapa que falta.
class NoFrames extends ConsumerWidget {
  const NoFrames({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final hasSheet = ref.watch(importControllerProvider).value != null;
    return hasSheet
        ? SfEmptyState(
            message: l10n.editorNoFrames,
            action: l10n.editorGoToGrid,
            onPressed: () => context.goToRoute(AppRoute.grid),
          )
        : SfEmptyState(
            message: l10n.commonNoSheet,
            action: l10n.commonGoToImport,
            onPressed: () => context.goToRoute(AppRoute.import),
          );
  }
}
