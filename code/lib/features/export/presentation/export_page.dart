import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';
import 'package:spriteflow/features/editor/presentation/controllers/frame_images.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_view.dart';
import 'package:spriteflow/features/editor/presentation/widgets/no_frames.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';
import 'package:spriteflow/features/export/presentation/export_controller.dart';

/// ETAPA 5 — escolher o formato, o tamanho e o nome do arquivo.
class ExportPage extends ConsumerWidget {
  const ExportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasFrames = ref.watch(
      editorControllerProvider.select((s) => s.frames.isNotEmpty),
    );
    void next() => context.goToRoute(AppRoute.preview);
    return SfScaffold(
      actions: const [SfAppBarAction.settings],
      showForward: hasFrames,
      onForward: next,
      body: hasFrames
          ? Column(
              children: [
                const Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      AppDimens.gutter,
                      AppDimens.gapSm,
                      AppDimens.gutter,
                      AppDimens.gapMd,
                    ),
                    child: Column(
                      spacing: AppDimens.gapMd,
                      children: [
                        _SummaryCard(),
                        _FormatCard(),
                        _ScaleCard(),
                        _FileNameCard(),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.gutter,
                    AppDimens.gapSm,
                    AppDimens.gutter,
                    AppDimens.gapMd,
                  ),
                  child: SfPrimaryButton(
                    label: AppL10n.of(context).exportSave,
                    onPressed: next,
                  ),
                ),
              ],
            )
          : const NoFrames(),
    );
  }
}

/// O que será exportado, sem controles.
class _SummaryCard extends ConsumerWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final job = ref.watch(exportJobProvider);
    final images = ref.watch(frameImagesProvider).value ?? const {};
    final canvas = canvasOf(job.frames);
    final seconds = NumberFormat(
      '0.00',
      l10n.localeName,
    ).format(job.frames.length / job.fps);

    return SfCard(
      child: Row(
        spacing: AppDimens.gapMd,
        children: [
          Container(
            width: AppDimens.exportThumbSize,
            height: AppDimens.exportThumbSize,
            padding: const EdgeInsets.all(AppDimens.gapXs),
            decoration: BoxDecoration(
              color: context.sf.surfaceInput,
              borderRadius: BorderRadius.circular(AppDimens.radiusControl),
            ),
            child: FrameView(
              frame: job.frames.first,
              image: images[job.frames.first.source],
            ),
          ),
          Expanded(
            child: Column(
              spacing: AppDimens.gapXs,
              children: [
                _SummaryRow(
                  l10n.exportCanvas,
                  l10n.exportPixels(canvas.width, canvas.height),
                ),
                _SummaryRow(
                  l10n.exportAnimation,
                  job.loop
                      ? l10n.exportFpsLoop(job.fps)
                      : l10n.exportFps(job.fps),
                ),
                _SummaryRow(
                  l10n.exportFrames,
                  l10n.exportFramesDuration(job.frames.length, seconds),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        spacing: AppDimens.gapSm,
        children: [
          Text(label, style: texts.bodyMedium),
          // Em telas estreitas, um valor longo encolhe em vez de ser cortado.
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(value, style: texts.labelMedium),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormatCard extends ConsumerWidget {
  const _FormatCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final selected = ref.watch(
      exportControllerProvider.select((s) => s.format),
    );
    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.exportFormat,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppDimens.gapSm),
          Wrap(
            spacing: AppDimens.gapSm,
            runSpacing: AppDimens.gapSm,
            children: [
              for (final format in ExportFormat.values)
                SfChoiceChip(
                  label: switch (format) {
                    ExportFormat.gif => l10n.exportFormatGif,
                    ExportFormat.apng => l10n.exportFormatApng,
                    ExportFormat.spriteSheet => l10n.exportFormatSheet,
                    ExportFormat.pngZip => l10n.exportFormatZip,
                    ExportFormat.webp => l10n.exportFormatWebp,
                  },
                  selected: format == selected,
                  leadingIcon: format == selected ? LucideIcons.check : null,
                  onPressed: () => ref
                      .read(exportControllerProvider.notifier)
                      .setFormat(format),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScaleCard extends ConsumerStatefulWidget {
  const _ScaleCard();

  @override
  ConsumerState<_ScaleCard> createState() => _ScaleCardState();
}

class _ScaleCardState extends ConsumerState<_ScaleCard> {
  static const _step = 0.25;
  static const _maxScale = 3.0;

  final _width = TextEditingController();
  var _custom = false;

  @override
  void dispose() {
    _width.dispose();
    super.dispose();
  }

  void _setWidth(String text, PixelSize canvas, double limit) {
    final width = int.tryParse(text);
    if (width == null || width < 1) return;
    ref
        .read(exportControllerProvider.notifier)
        .setScale(math.min(width / canvas.width, limit));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final job = ref.watch(exportJobProvider);
    final canvas = canvasOf(job.frames);
    final limit = maxScaleFor(canvas, job.frames.length);
    final size = outputSize(canvas, job.scale);
    // O fim do trilho é o último passo que cabe na memória.
    final max = (limit / _step).floorToDouble() * _step;
    final sliderMax = max.clamp(_step, _maxScale);
    final divisions = ((sliderMax - _step) / _step).round();

    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SfSliderRow(
            label: l10n.exportScale,
            valueLabel: l10n.commonPercent((job.scale * 100).round()),
            value: job.scale,
            min: _step,
            max: sliderMax,
            divisions: divisions > 0 ? divisions : null,
            onChanged: (scale) {
              ref.read(exportControllerProvider.notifier).setScale(scale);
              _width.text = '${outputSize(canvas, scale).width}';
            },
          ),
          const SizedBox(height: AppDimens.gapSm),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: AppDimens.gapSm,
              runSpacing: AppDimens.gapSm,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppDimens.gapSm,
                  children: [
                    SfChoiceChip(
                      label: l10n.exportCustom,
                      selected: _custom,
                      onPressed: () => setState(() {
                        _custom = !_custom;
                        _width.text = '${size.width}';
                      }),
                    ),
                    if (_custom)
                      SizedBox(
                        width: AppDimens.numberFieldWidth,
                        child: SfTextField(
                          controller: _width,
                          label: l10n.exportWidth,
                          suffixText: l10n.exportPx,
                          dense: true,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                          onChanged: (text) => _setWidth(text, canvas, limit),
                          // Um valor vazio ou grande demais volta para o que vale.
                          onDone: () => _width.text =
                              '${outputSize(canvas, ref.read(exportJobProvider).scale).width}',
                        ),
                      ),
                  ],
                ),
                Text(
                  l10n.exportFinalSize(size.width, size.height),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FileNameCard extends ConsumerStatefulWidget {
  const _FileNameCard();

  @override
  ConsumerState<_FileNameCard> createState() => _FileNameCardState();
}

class _FileNameCardState extends ConsumerState<_FileNameCard> {
  late final _name = TextEditingController(
    text: ref.read(exportControllerProvider).fileName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final format = ref.watch(exportControllerProvider.select((s) => s.format));
    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.exportFileName,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppDimens.gapSm),
          SfTextField(
            controller: _name,
            label: l10n.exportFileName,
            suffixText: '.${format.extension}',
            onChanged: ref.read(exportControllerProvider.notifier).setFileName,
          ),
        ],
      ),
    );
  }
}
