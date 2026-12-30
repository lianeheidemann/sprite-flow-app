import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/editor.dart';
import 'package:spriteflow/features/export/presentation/widgets/approve_button.dart';
import 'package:spriteflow/features/export/presentation/widgets/result_card.dart';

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
      body: hasFrames
          ? SfPageBody(
              cards: const [ResultCard()],
              actions: [
                const ApproveButton(),
                FractionallySizedBox(
                  widthFactor: 0.4,
                  child: SfSecondaryButton(
                    label: AppL10n.of(context).previewBack,
                    onPressed: context.goBack,
                  ),
                ),
              ],
            )
          : const NoFrames(),
    );
  }
}
