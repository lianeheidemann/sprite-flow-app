import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/editor.dart';
import 'package:spriteflow/features/export/presentation/widgets/file_name_card.dart';
import 'package:spriteflow/features/export/presentation/widgets/format_card.dart';
import 'package:spriteflow/features/export/presentation/widgets/scale_card.dart';
import 'package:spriteflow/features/export/presentation/widgets/summary_card.dart';

/// ETAPA 4 — escolher o formato, o tamanho e o nome do arquivo.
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
          ? SfPageBody(
              cards: const [
                SummaryCard(),
                FormatCard(),
                ScaleCard(),
                FileNameCard(),
              ],
              actions: [
                SfPrimaryButton(
                  label: AppL10n.of(context).exportSave,
                  onPressed: next,
                ),
              ],
            )
          : const NoFrames(),
    );
  }
}
