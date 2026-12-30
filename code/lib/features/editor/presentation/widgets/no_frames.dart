import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/router/app_router.dart';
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
            onPressed: () => context.goNamed(AppRoute.grid.routeName),
          )
        : SfEmptyState(
            message: l10n.gridNoSheet,
            action: l10n.gridGoToImport,
            onPressed: () => context.goNamed(AppRoute.import.routeName),
          );
  }
}
