import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/editor.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';
import 'package:spriteflow/features/export/presentation/controllers/export_controller.dart';

/// O que será exportado, sem controles.
class SummaryCard extends ConsumerWidget {
  const SummaryCard({super.key});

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
