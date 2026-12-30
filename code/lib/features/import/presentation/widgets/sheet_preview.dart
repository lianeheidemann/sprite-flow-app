import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';

/// A folha escolhida, com nome e dimensões, e os botões de trocar e continuar.
class SheetPreview extends StatelessWidget {
  const SheetPreview({
    super.key,
    required this.sheet,
    required this.onPick,
    required this.onContinue,
  });

  final SpriteSheet sheet;
  final VoidCallback onPick;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);

    // Centraliza quando há espaço e rola quando não há — um `Center` solto
    // dentro de um scroll view recebe altura infinita e não centraliza nada.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.gutter,
                ),
                child: _SheetCard(sheet: sheet),
              ),
              const SizedBox(height: AppDimens.gapLg),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.importActionsGutter,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SfSecondaryButton(
                      label: l10n.importChooseAnother,
                      height: AppDimens.buttonHeight,
                      onPressed: onPick,
                    ),
                    const SizedBox(height: AppDimens.gapSm),
                    SfPrimaryButton(
                      label: l10n.importContinue,
                      trailingIcon: LucideIcons.arrowRight,
                      height: AppDimens.importContinueHeight,
                      onPressed: onContinue,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetCard extends StatelessWidget {
  const _SheetCard({required this.sheet});

  final SpriteSheet sheet;

  @override
  Widget build(BuildContext context) => SfCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimens.radiusControl),
          child: ColoredBox(
            color: context.sf.surfaceInput,
            child: SizedBox(
              height: AppDimens.importPreviewHeight,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(
                    sheet.bytes,
                    fit: BoxFit.contain,
                    // Sprite sheets são pixel art: ampliar com interpolação
                    // borraria os quadros.
                    filterQuality: FilterQuality.none,
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppDimens.gapSm,
                      children: [
                        SfIconButton(
                          icon: LucideIcons.crop,
                          size: AppDimens.colorButtonSize,
                          tooltip: AppL10n.of(context).cropOpen,
                          onPressed: () => context.pushRoute(AppRoute.crop),
                        ),
                        SfIconButton(
                          icon: LucideIcons.eraser,
                          size: AppDimens.colorButtonSize,
                          tooltip: AppL10n.of(context).eraserOpen,
                          onPressed: () => context.pushRoute(AppRoute.eraser),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppDimens.gapLg),
        Text(
          AppL10n.of(context)
              .commonFileLabel(sheet.name, sheet.width, sheet.height),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    ),
  );
}
