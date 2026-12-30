import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/widgets.dart';

/// Tela da ETAPA 3. O conteúdo chega nessa etapa; aqui só a moldura.
class EditorPage extends StatelessWidget {
  const EditorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SfScaffold(
      actions: const [SfAppBarAction.settings, SfAppBarAction.download],
      showForward: true,
      onForward: () => context.goNamed(AppRoute.export.routeName),
      body: const SfStagePlaceholder(stage: 3),
    );
  }
}
