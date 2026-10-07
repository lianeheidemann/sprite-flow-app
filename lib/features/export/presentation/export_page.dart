import 'package:flutter/material.dart';

import '../../../core/widgets/widgets.dart';

/// Tela da ETAPA 5. O conteúdo chega nessa etapa; aqui só a moldura.
class ExportPage extends StatelessWidget {
  const ExportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SfScaffold(
      actions: const [SfAppBarAction.settings],
      body: const SfStagePlaceholder(stage: 5),
    );
  }
}
