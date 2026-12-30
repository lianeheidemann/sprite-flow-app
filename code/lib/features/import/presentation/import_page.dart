import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/router/app_router.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/presentation/import_controller.dart';
import 'package:spriteflow/features/import/presentation/widgets/add_image_target.dart';

/// ETAPA 1 — escolher a sprite sheet e conferir antes de seguir.
class ImportPage extends ConsumerWidget {
  const ImportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(importControllerProvider);

    return SfScaffold(
      // Sem folha não há o que levar para a grade.
      showForward: estado.value != null,
      onForward: () => context.goNamed(AppRoute.grid.routeName),
      body: switch (estado) {
        AsyncValue(value: final SpriteSheet folha?) => _Preview(folha: folha),
        AsyncValue(:final error?) => _Erro(error: error),
        AsyncValue(isLoading: true) => const Center(
          child: CircularProgressIndicator(),
        ),
        _ => const _Vazio(),
      },
    );
  }
}

/// Tela vazia: marca d'água do logo com o alvo de adicionar imagem no centro.
class _Vazio extends ConsumerWidget {
  const _Vazio();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SfWatermark(
      child: AddImageTarget(
        onPressed: () => ref.read(importControllerProvider.notifier).pick(),
      ),
    );
  }
}

/// Card com o preview da folha, nome e dimensões, mais os dois botões.
class _Preview extends ConsumerWidget {
  const _Preview({required this.folha});

  final SpriteSheet folha;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppL10n.of(context);
    final controller = ref.read(importControllerProvider.notifier);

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
              // Card a 14 px das bordas; botões a 24, como no Figma.
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.gutter,
                ),
                child: SfCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusControl,
                        ),
                        child: ColoredBox(
                          color: context.sf.surfaceInput,
                          child: SizedBox(
                            height: _alturaPreview,
                            width: double.infinity,
                            child: Image.memory(
                              folha.bytes,
                              fit: BoxFit.contain,
                              // Sprite sheets são pixel art: ampliar com
                              // interpolação borraria os quadros.
                              filterQuality: FilterQuality.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppDimens.gapLg),
                      Text(
                        l10n.importSheetLabel(
                          folha.name,
                          folha.width,
                          folha.height,
                        ),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.gapLg),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SfSecondaryButton(
                      label: l10n.importChooseAnother,
                      height: 34,
                      onPressed: controller.pick,
                    ),
                    const SizedBox(height: AppDimens.gapSm),
                    SfPrimaryButton(
                      label: l10n.importContinue,
                      trailingIcon: LucideIcons.arrowRight,
                      height: 51,
                      onPressed: () => context.goNamed(AppRoute.grid.routeName),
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

  /// 220 px no frame de 425 do Figma.
  static const _alturaPreview = 220.0;
}

/// O arquivo escolhido não deu para abrir.
class _Erro extends ConsumerWidget {
  const _Erro({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppL10n.of(context);

    final mensagem = switch (error) {
      SpriteSheetException(kind: SpriteSheetErrorKind.naoEhImagem) =>
        l10n.importErrorNotAnImage,
      SpriteSheetException(kind: SpriteSheetErrorKind.leituraFalhou) =>
        l10n.importErrorUnreadable,
      _ => l10n.importErrorUnknown,
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.triangleAlert,
              size: 32,
              color: context.sf.onSurfaceMuted,
            ),
            const SizedBox(height: AppDimens.gapMd),
            Text(mensagem, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppDimens.gapLg),
            SfPrimaryButton(
              label: l10n.importRetry,
              onPressed: ref.read(importControllerProvider.notifier).pick,
            ),
          ],
        ),
      ),
    );
  }
}
