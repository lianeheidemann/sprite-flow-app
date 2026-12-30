import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';
import 'package:spriteflow/features/editor/presentation/controllers/frame_images.dart';
import 'package:spriteflow/features/editor/presentation/widgets/no_frames.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';
import 'package:spriteflow/features/export/presentation/export_controller.dart';
import 'package:spriteflow/features/export/presentation/widgets/animation_player.dart';
import 'package:spriteflow/features/export/presentation/widgets/sheet_view.dart';

/// ETAPA 5 — conferir o resultado antes de salvar.
class PreviewPage extends ConsumerWidget {
  const PreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasFrames = ref.watch(
      editorControllerProvider.select((s) => s.frames.isNotEmpty),
    );
    return SfScaffold(
      actions: const [SfAppBarAction.settings],
      body: hasFrames ? const _Preview() : const NoFrames(),
    );
  }
}

enum _Tab { sheet, player }

class _Preview extends ConsumerStatefulWidget {
  const _Preview();

  @override
  ConsumerState<_Preview> createState() => _PreviewState();
}

class _PreviewState extends ConsumerState<_Preview> {
  var _tab = _Tab.sheet;
  var _saving = false;

  Future<void> _save(Uint8List bytes) async {
    final l10n = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    String? message;
    try {
      final saved = await ref.read(fileSaverProvider)(
        ref.read(exportFileNameProvider),
        ref.read(exportControllerProvider).format,
        bytes,
      );
      if (saved) message = l10n.exportSaved;
    } on Object {
      message = l10n.exportSaveFailed;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (message != null) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final texts = Theme.of(context).textTheme;
    final sf = context.sf;
    final job = ref.watch(exportJobProvider);
    final images = ref.watch(frameImagesProvider).value ?? const {};
    final file = ref.watch(exportFileProvider);
    final frame = outputSize(canvasOf(job.frames), job.scale);
    final layout = sheetLayout(job.frames.length);
    // Só a folha é maior que um quadro.
    final size = job.format == ExportFormat.spriteSheet
        ? (
            width: frame.width * layout.columns,
            height: frame.height * layout.rows,
          )
        : frame;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.gutter,
              vertical: AppDimens.gapSm,
            ),
            child: Column(
              spacing: AppDimens.gapMd,
              children: [
                SfCard(
                  padding: const EdgeInsets.all(AppDimens.gapSm),
                  child: SfSegmentedTabs(
                    labels: [l10n.previewSheet, l10n.previewPlayer],
                    selectedIndex: _tab.index,
                    onChanged: (i) => setState(() => _tab = _Tab.values[i]),
                  ),
                ),
                SfCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusControl,
                        ),
                        child: SizedBox(
                          height: AppDimens.previewHeight,
                          width: double.infinity,
                          child: SfCheckerboard(
                            dark: sf.checkerDark,
                            light: sf.checkerLight,
                            child: switch (_tab) {
                              _Tab.sheet => SheetView(
                                frames: job.frames,
                                images: images,
                              ),
                              _Tab.player => AnimationPlayer(
                                job: job,
                                images: images,
                              ),
                            },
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
                        style: texts.bodyMedium,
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
                ),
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
          child: Column(
            spacing: AppDimens.gapMd,
            children: [
              if (file.isLoading)
                SfPrimaryButton(label: l10n.previewPreparing)
              else if (file.value case final bytes?)
                SfPrimaryButton(
                  label: l10n.previewApprove,
                  onPressed: _saving ? null : () => _save(bytes),
                )
              else ...[
                Text(l10n.previewFailed, style: texts.titleMedium),
                SfPrimaryButton(
                  label: l10n.commonRetry,
                  onPressed: () => ref.invalidate(exportFileProvider),
                ),
              ],
              FractionallySizedBox(
                widthFactor: 0.4,
                child: SfSecondaryButton(
                  label: l10n.previewBack,
                  onPressed: context.goBack,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
