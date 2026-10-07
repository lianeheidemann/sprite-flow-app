import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/sf_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../import/domain/sprite_sheet.dart';
import '../../import/presentation/import_controller.dart';
import '../domain/slice_spec.dart';
import 'frames_controller.dart';
import 'grid_controller.dart';
import 'widgets/grid_preview.dart';

/// ETAPA 2 — definir a grade e recortar os quadros.
class GridPage extends ConsumerWidget {
  const GridPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folha = ref.watch(importControllerProvider).value;
    final grade = ref.watch(gridControllerProvider);

    return SfScaffold(
      body: switch ((folha, grade)) {
        (null, _) => const _SemFolha(),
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

class _SemFolha extends StatelessWidget {
  const _SemFolha();

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.gridNoSheet,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.gapLg),
            SfPrimaryButton(
              label: l10n.gridGoToImport,
              onPressed: () => context.goNamed(AppRoute.import.routeName),
            ),
          ],
        ),
      ),
    );
  }
}

class _Conteudo extends ConsumerWidget {
  const _Conteudo({required this.folha, required this.grade});

  final SpriteSheet folha;
  final GridState grade;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final controller = ref.read(gridControllerProvider.notifier);
    final spec = grade.spec;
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GridPreview(
                  sheet: folha,
                  spec: spec,
                  onEdgeChanged: (edge, delta) => switch (edge) {
                    GridEdge.left => controller.setInsetLeft(
                      spec.insetLeft + delta,
                    ),
                    GridEdge.right => controller.setInsetRight(
                      spec.insetRight + delta,
                    ),
                    GridEdge.top => controller.setInsetTop(
                      spec.insetTop + delta,
                    ),
                    GridEdge.bottom => controller.setInsetBottom(
                      spec.insetBottom + delta,
                    ),
                  },
                ),
                const SizedBox(height: AppDimens.gapMd),
                Text(
                  l10n.importSheetLabel(folha.name, folha.width, folha.height),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.gapMd),
          _CardDaGrade(folha: folha, grade: grade, tamanho: tamanho),
          const SizedBox(height: AppDimens.gapMd),
          _CardDeAjuste(spec: spec),
          const SizedBox(height: AppDimens.gapMd),
          _BotaoEditarFrames(
            habilitado: spec.fitsIn(folha.width, folha.height),
          ),
        ],
      ),
    );
  }
}

/// Recorta a folha e só então vai para o editor.
class _BotaoEditarFrames extends ConsumerWidget {
  const _BotaoEditarFrames({required this.habilitado});

  final bool habilitado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final recortando = ref.watch(framesControllerProvider).isLoading;

    return SfPrimaryButton(
      label: l10n.gridEditFrames,
      onPressed: !habilitado || recortando
          ? null
          : () async {
              final router = GoRouter.of(context);
              final ok = await ref
                  .read(framesControllerProvider.notifier)
                  .slice();
              if (ok) router.goNamed(AppRoute.editor.routeName);
            },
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

    return SfCard(
      title: l10n.gridAutoFit,
      trailing: SfToggle(
        value: grade.autoFit,
        onChanged: controller.setAutoFit,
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
              label: l10n.gridFramesChip(
                spec.frameCount,
                tamanho.width,
                tamanho.height,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Seção "Ajustar", recolhível, com os seis sliders.
class _CardDeAjuste extends ConsumerStatefulWidget {
  const _CardDeAjuste({required this.spec});

  final SliceSpec spec;

  @override
  ConsumerState<_CardDeAjuste> createState() => _CardDeAjusteState();
}

class _CardDeAjusteState extends ConsumerState<_CardDeAjuste> {
  bool _aberto = true;

  /// Limite dos sliders. Mais que isso e a grade não cabe em folha nenhuma.
  static const _maximo = 64.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final controller = ref.read(gridControllerProvider.notifier);
    final spec = widget.spec;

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
                _slider(l10n.gridMargin, spec.margin, controller.setMargin),
                _slider(l10n.gridSpacing, spec.spacing, controller.setSpacing),
                _slider(
                  l10n.gridRight,
                  spec.insetRight,
                  controller.setInsetRight,
                ),
                _slider(l10n.gridLeft, spec.insetLeft, controller.setInsetLeft),
                _slider(l10n.gridTop, spec.insetTop, controller.setInsetTop),
                _slider(
                  l10n.gridBottom,
                  spec.insetBottom,
                  controller.setInsetBottom,
                ),
              ],
            ),
    );
  }

  Widget _slider(String rotulo, int valor, void Function(int) aplicar) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.gapMd),
      child: SfSliderRow(
        label: rotulo,
        value: valor.toDouble(),
        max: _maximo,
        onChanged: (v) => aplicar(v.round()),
      ),
    );
  }
}
