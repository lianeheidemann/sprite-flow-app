import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/presentation/frames_controller.dart';
import 'package:spriteflow/features/grid/presentation/grid_colors.dart';
import 'package:spriteflow/features/grid/presentation/grid_controller.dart';
import 'package:spriteflow/features/grid/presentation/widgets/grid_preview.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/presentation/import_controller.dart';

/// ETAPA 2 — definir a grade e recortar os quadros.
class GridPage extends ConsumerWidget {
  const GridPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folha = ref.watch(importControllerProvider).value;
    final grade = ref.watch(gridControllerProvider);

    return SfScaffold(
      showForward: folha != null,
      onForward: _acaoEditarFrames(context, ref),
      body: switch ((folha, grade)) {
        (null, _) => SfEmptyState(
          message: AppL10n.of(context).commonNoSheet,
          action: AppL10n.of(context).commonGoToImport,
          onPressed: () => context.goToRoute(AppRoute.import),
        ),
        (_, AsyncValue(isLoading: true, hasValue: false)) => Center(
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
        ),
        (final SpriteSheet f, AsyncValue(value: final GridState g?)) =>
          _Conteudo(folha: f, grade: g),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

/// Recorta a folha e só então vai para o editor. É a mesma ação no botão
/// "Editar frames" e na seta de avançar.
///
/// `null` quando não dá para recortar: grade que não cabe na folha, ou
/// recorte já em andamento.
VoidCallback? _acaoEditarFrames(BuildContext context, WidgetRef ref) {
  final folha = ref.watch(importControllerProvider).value;
  final grade = ref.watch(gridControllerProvider).value;
  final recortando = ref.watch(framesControllerProvider).isLoading;
  if (folha == null || grade == null || recortando) return null;
  if (!grade.spec.fitsIn(folha.width, folha.height)) return null;

  return () async {
    final router = GoRouter.of(context);
    final ok = await ref.read(framesControllerProvider.notifier).slice();
    if (ok) router.goNamed(AppRoute.editor.routeName);
  };
}

class _Conteudo extends ConsumerWidget {
  const _Conteudo({required this.folha, required this.grade});

  final SpriteSheet folha;
  final GridState grade;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final spec = grade.spec;
    final corDasLinhas = ref.watch(gridLineColorProvider);
    final fundo = ref.watch(gridBackgroundProvider);
    final tamanho = spec.frameSizeIn(folha.width, folha.height);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.gutter,
        AppDimens.gapSm,
        AppDimens.gutter,
        AppDimens.gapLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SfCard(
            child: Column(
              children: [
                GridPreview(
                  sheet: folha,
                  spec: spec,
                  lineColor: corDasLinhas.color,
                  background: fundo.color,
                ),
                const SizedBox(height: AppDimens.gapSm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  spacing: AppDimens.gapSm,
                  children: [
                    // Em uma folha opaca, o fundo não aparece.
                    if (grade.transparent)
                      SfColorButton(
                        icon: LucideIcons.paintBucket,
                        background: fundo.color,
                        tooltip: switch (fundo) {
                          GridBackground.standard =>
                            l10n.gridBackgroundStandard,
                          GridBackground.white => l10n.gridBackgroundWhite,
                          GridBackground.black => l10n.gridBackgroundBlack,
                        },
                        onPressed: ref
                            .read(gridBackgroundProvider.notifier)
                            .next,
                      ),
                    SfColorButton(
                      icon: LucideIcons.grid3x3,
                      color: corDasLinhas.color,
                      tooltip: switch (corDasLinhas) {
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
          ),
          const SizedBox(height: AppDimens.gapMd),
          _CardDaGrade(folha: folha, grade: grade, tamanho: tamanho),
          const SizedBox(height: AppDimens.gapMd),
          _CardDeAjuste(folha: folha, spec: spec),
          const SizedBox(height: AppDimens.gapMd),
          SfPrimaryButton(
            label: l10n.gridEditFrames,
            onPressed: _acaoEditarFrames(context, ref),
          ),
        ],
      ),
    );
  }
}

/// "Ajuste automático" + contadores + chip com a contagem de quadros.
class _CardDaGrade extends ConsumerWidget {
  const _CardDaGrade({
    required this.folha,
    required this.grade,
    required this.tamanho,
  });

  final SpriteSheet folha;
  final GridState grade;
  final ({int width, int height}) tamanho;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final controller = ref.read(gridControllerProvider.notifier);
    final spec = grade.spec;
    final deteccao = grade.detection;
    final aviso = switch (deteccao?.confidence) {
      null => l10n.gridDetectionFailed,
      DetectionConfidence.low when grade.autoFit => l10n.gridDetectionLow,
      _ => null,
    };

    return SfCard(
      title: l10n.gridAutoFit,
      trailing: SfToggle(
        value: grade.autoFit,
        // Sem detecção, não há grade automática para ligar.
        onChanged: deteccao == null ? null : controller.setAutoFit,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SfStepper(
                  label: l10n.gridColumns,
                  value: '${spec.columns}',
                  expandValue: true,
                  onDecrement: () => controller.setColumns(spec.columns - 1),
                  onIncrement: () => controller.setColumns(spec.columns + 1),
                ),
              ),
              const SizedBox(width: AppDimens.gapSm),
              Expanded(
                child: SfStepper(
                  label: l10n.gridRows,
                  value: '${spec.rows}',
                  expandValue: true,
                  onDecrement: () => controller.setRows(spec.rows - 1),
                  onIncrement: () => controller.setRows(spec.rows + 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.gapMd),
          Align(
            alignment: Alignment.centerLeft,
            child: SfCountChip(
              label: l10n.commonFramesChip(
                spec.frameCount,
                tamanho.width,
                tamanho.height,
              ),
            ),
          ),
          if (aviso != null) ...[
            const SizedBox(height: AppDimens.gapSm),
            Text(aviso, style: Theme.of(context).textTheme.bodySmall),
          ],
          if (grade.cutPadding(folha.width, folha.height) > 0) ...[
            const SizedBox(height: AppDimens.gapMd),
            _RecortePorSprite(
              ligado: grade.spriteCut,
              onChanged: controller.setSpriteCut,
            ),
          ],
        ],
      ),
    );
  }
}

/// Chave do recorte por sprite. Só aparece quando algum sprite passa da sua
/// célula.
class _RecortePorSprite extends StatelessWidget {
  const _RecortePorSprite({required this.ligado, required this.onChanged});

  final bool ligado;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  l10n.gridSpriteCut,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              SfHelpIcon(message: l10n.gridSpriteCutHint),
            ],
          ),
        ),
        MergeSemantics(
          child: Semantics(
            label: l10n.gridSpriteCut,
            child: SfToggle(value: ligado, onChanged: onChanged),
          ),
        ),
      ],
    );
  }
}

/// Seção "Ajustar", recolhível, com os seis sliders.
class _CardDeAjuste extends ConsumerStatefulWidget {
  const _CardDeAjuste({required this.folha, required this.spec});

  final SpriteSheet folha;
  final SliceSpec spec;

  @override
  ConsumerState<_CardDeAjuste> createState() => _CardDeAjusteState();
}

class _CardDeAjusteState extends ConsumerState<_CardDeAjuste> {
  bool _aberto = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final controller = ref.read(gridControllerProvider.notifier);
    final spec = widget.spec;
    // Metade da folha: o maior valor que a detecção pode dar a uma borda.
    final meiaLargura = widget.folha.width ~/ 2;
    final meiaAltura = widget.folha.height ~/ 2;
    final menorMetade = math.min(meiaLargura, meiaAltura);

    return SfCard(
      title: l10n.gridAdjust,
      trailing: IconButton(
        onPressed: () => setState(() => _aberto = !_aberto),
        icon: Icon(_aberto ? LucideIcons.chevronUp : LucideIcons.chevronDown),
        iconSize: 20,
        color: context.sf.onSurfaceMuted,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      ),
      child: !_aberto
          ? const SizedBox.shrink()
          : Column(
              children: [
                _slider(
                  l10n.gridMargin,
                  spec.margin,
                  menorMetade,
                  controller.setMargin,
                ),
                _slider(
                  l10n.commonSpacing,
                  math.max(spec.spacingX, spec.spacingY),
                  spec.maxSpacingIn(widget.folha.width, widget.folha.height),
                  controller.setSpacing,
                ),
                _slider(
                  l10n.commonRight,
                  spec.insetRight,
                  meiaLargura,
                  controller.setInsetRight,
                ),
                _slider(
                  l10n.commonLeft,
                  spec.insetLeft,
                  meiaLargura,
                  controller.setInsetLeft,
                ),
                _slider(
                  l10n.commonTop,
                  spec.insetTop,
                  meiaAltura,
                  controller.setInsetTop,
                ),
                _slider(
                  l10n.commonBottom,
                  spec.insetBottom,
                  meiaAltura,
                  controller.setInsetBottom,
                ),
              ],
            ),
    );
  }

  Widget _slider(
    String rotulo,
    int valor,
    int maximo,
    void Function(int) aplicar,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.gapMd),
      child: SfSliderRow(
        label: rotulo,
        value: valor.toDouble(),
        max: math.max(1, maximo).toDouble(),
        onChanged: (v) => aplicar(v.round()),
      ),
    );
  }
}
