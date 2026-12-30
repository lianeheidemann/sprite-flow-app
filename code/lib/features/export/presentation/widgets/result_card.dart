import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/editor.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';
import 'package:spriteflow/features/export/presentation/controllers/export_controller.dart';
import 'package:spriteflow/features/export/presentation/widgets/animation_player.dart';
import 'package:spriteflow/features/export/presentation/widgets/sheet_view.dart';

/// O que vai para o arquivo: a animação ou os quadros, com nome e tamanho.
class ResultCard extends ConsumerWidget {
  const ResultCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final job = ref.watch(exportJobProvider);
    final images = ref.watch(frameImagesProvider).value ?? const {};
    final frame = outputSize(canvasOf(job.frames), job.scale);
    // Só a folha é maior que um quadro.
    final size = job.format == ExportFormat.spriteSheet
        ? sheetSize(frame, job.frames.length)
        : frame;

    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.radiusControl),
            child: SizedBox(
              height: AppDimens.previewHeight,
              width: double.infinity,
              child: SfCheckerboard(
                dark: context.sf.checkerDark,
                light: context.sf.checkerLight,
                child: job.format.isAnimated
                    ? AnimationPlayer(job: job, images: images)
                    : SheetView(frames: job.frames, images: images),
              ),
            ),
          ),
          const SizedBox(height: AppDimens.gapMd),
          Text(
            l10n.commonFileLabel(
              ref.watch(exportFileNameProvider),
              size.width,
              size.height,
            ),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppDimens.gapXs),
          IntrinsicWidth(
            child: SfCountChip(
              label: l10n.commonFramesChip(
                job.frames.length,
                frame.width,
                frame.height,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
