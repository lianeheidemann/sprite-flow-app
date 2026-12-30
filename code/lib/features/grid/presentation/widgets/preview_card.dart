import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_colors.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_controller.dart';
import 'package:spriteflow/features/grid/presentation/widgets/grid_preview.dart';
import 'package:spriteflow/features/import/import.dart';

/// A folha com a grade por cima e, abaixo, os ícones de recortar, de
/// apagar e de trocar as cores.
class PreviewCard extends ConsumerWidget {
  const PreviewCard({super.key, required this.sheet, required this.grid});

  final SpriteSheet sheet;
  final GridState grid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final lines = ref.watch(gridLineColorProvider);
    final background = ref.watch(gridBackgroundProvider);

    return SfCard(
      child: Column(
        children: [
          GridPreview(
            sheet: sheet,
            spec: grid.spec,
            lineColor: lines.color,
            background: background.color,
          ),
          const SizedBox(height: AppDimens.gapSm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: AppDimens.gapSm,
            children: [
              SfIconButton(
                icon: LucideIcons.crop,
                size: AppDimens.colorButtonSize,
                tooltip: l10n.cropOpen,
                onPressed: () => context.pushRoute(AppRoute.crop),
              ),
              SfIconButton(
                icon: LucideIcons.eraser,
                size: AppDimens.colorButtonSize,
                tooltip: l10n.eraserOpen,
                onPressed: () => context.pushRoute(AppRoute.eraser),
              ),
              // Em uma folha opaca, o fundo não aparece.
              if (grid.transparent)
                SfColorButton(
                  icon: LucideIcons.paintBucket,
                  background: background.color,
                  tooltip: switch (background) {
                    GridBackground.standard => l10n.gridBackgroundStandard,
                    GridBackground.white => l10n.gridBackgroundWhite,
                    GridBackground.black => l10n.gridBackgroundBlack,
                  },
                  onPressed: ref.read(gridBackgroundProvider.notifier).next,
                ),
              SfColorButton(
                icon: LucideIcons.grid3x3,
                color: lines.color,
                tooltip: switch (lines) {
                  GridLineColor.white => l10n.gridLinesWhite,
                  GridLineColor.black => l10n.gridLinesBlack,
                  GridLineColor.red => l10n.gridLinesRed,
                },
                onPressed: ref.read(gridLineColorProvider.notifier).next,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
