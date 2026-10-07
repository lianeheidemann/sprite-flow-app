import 'package:flutter/material.dart';

import '../../../core/widgets/widgets.dart';

/// Tela da ETAPA 6. O conteúdo chega nessa etapa; aqui só a moldura.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SfScaffold(
      actions: const [SfAppBarAction.language, SfAppBarAction.theme],
      body: const SfStagePlaceholder(stage: 6),
    );
  }
}
