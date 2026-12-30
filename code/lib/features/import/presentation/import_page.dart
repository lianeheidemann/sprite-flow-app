import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/presentation/controllers/import_controller.dart';
import 'package:spriteflow/features/import/presentation/widgets/add_image_target.dart';
import 'package:spriteflow/features/import/presentation/widgets/import_error.dart';
import 'package:spriteflow/features/import/presentation/widgets/sheet_preview.dart';

/// ETAPA 1 — escolher a sprite sheet e conferir antes de seguir.
class ImportPage extends ConsumerWidget {
  const ImportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(importControllerProvider);
    final pick = ref.read(importControllerProvider.notifier).pick;
    void next() => context.goToRoute(AppRoute.grid);

    return SfScaffold(
      // Sem folha não há o que levar para a grade.
      showForward: state.value != null,
      onForward: next,
      body: switch (state) {
        AsyncValue(value: final SpriteSheet sheet?) => SheetPreview(
          sheet: sheet,
          onPick: pick,
          onContinue: next,
        ),
        AsyncValue(:final error?) => ImportError(error: error, onRetry: pick),
        AsyncValue(isLoading: true) => const Center(
          child: CircularProgressIndicator(),
        ),
        _ => SfWatermark(child: AddImageTarget(onPressed: pick)),
      },
    );
  }
}
