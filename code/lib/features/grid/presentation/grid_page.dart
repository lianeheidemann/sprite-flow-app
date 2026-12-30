import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/grid/presentation/controllers/frames_controller.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_controller.dart';
import 'package:spriteflow/features/grid/presentation/widgets/adjust_card.dart';
import 'package:spriteflow/features/grid/presentation/widgets/grid_card.dart';
import 'package:spriteflow/features/grid/presentation/widgets/preview_card.dart';
import 'package:spriteflow/features/import/import.dart';

/// ETAPA 2 — definir a grade e recortar os quadros.
class GridPage extends ConsumerWidget {
  const GridPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final sheet = ref.watch(importControllerProvider).value;
    final grid = ref.watch(gridControllerProvider);
    final slicing = ref.watch(framesControllerProvider).isLoading;
    // A mesma ação no botão "Editar frames" e na seta de avançar. Não dá para
    // recortar com uma grade que não cabe na folha, nem duas vezes ao mesmo
    // tempo.
    final canSlice =
        !slicing &&
        !grid.isLoading &&
        sheet != null &&
        (grid.value?.spec.fitsIn(sheet.width, sheet.height) ?? false);
    final editFrames = canSlice ? () => _editFrames(context, ref) : null;

    return SfScaffold(
      showForward: sheet != null,
      onForward: editFrames,
      body: switch ((sheet, grid)) {
        (null, _) => SfEmptyState(
          message: l10n.commonNoSheet,
          action: l10n.commonGoToImport,
          onPressed: () => context.goToRoute(AppRoute.import),
        ),
        // Também ao trocar ou recortar a folha: a grade anterior não serve.
        (_, AsyncValue(isLoading: true)) => const _Detecting(),
        (final SpriteSheet sheet, AsyncValue(value: final GridState grid?)) =>
          _Content(sheet: sheet, grid: grid, onEditFrames: editFrames),
        _ => const SizedBox.shrink(),
      },
    );
  }

  /// Recorta a folha e só então vai para o editor.
  Future<void> _editFrames(BuildContext context, WidgetRef ref) async {
    final router = GoRouter.of(context);
    final sliced = await ref.read(framesControllerProvider.notifier).slice();
    if (sliced) router.goNamed(AppRoute.editor.routeName);
  }
}

class _Detecting extends StatelessWidget {
  const _Detecting();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: AppDimens.gapMd),
        Text(
          AppL10n.of(context).gridDetecting,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    ),
  );
}

class _Content extends StatelessWidget {
  const _Content({
    required this.sheet,
    required this.grid,
    required this.onEditFrames,
  });

  final SpriteSheet sheet;
  final GridState grid;
  final VoidCallback? onEditFrames;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(
      AppDimens.gutter,
      AppDimens.gapSm,
      AppDimens.gutter,
      AppDimens.gapLg,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimens.gapMd,
      children: [
        PreviewCard(sheet: sheet, grid: grid),
        GridCard(sheet: sheet, grid: grid),
        AdjustCard(sheet: sheet, spec: grid.spec),
        SfPrimaryButton(
          label: AppL10n.of(context).gridEditFrames,
          onPressed: onEditFrames,
        ),
      ],
    ),
  );
}
