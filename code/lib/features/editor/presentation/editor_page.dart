import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';
import 'package:spriteflow/features/editor/presentation/widgets/editor_body.dart';
import 'package:spriteflow/features/editor/presentation/widgets/no_frames.dart';

/// ETAPA 3 — editar os quadros.
class EditorPage extends ConsumerWidget {
  const EditorPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasFrames = ref.watch(
      editorControllerProvider.select((s) => s.frames.isNotEmpty),
    );
    return SfScaffold(
      actions: const [SfAppBarAction.settings, SfAppBarAction.download],
      showForward: hasFrames,
      onForward: () => context.goToRoute(AppRoute.export),
      bottomDivider: !hasFrames,
      body: hasFrames ? const EditorBody() : const NoFrames(),
    );
  }
}
