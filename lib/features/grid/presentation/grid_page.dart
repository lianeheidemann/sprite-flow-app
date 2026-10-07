import 'package:flutter/material.dart';

import '../../../core/widgets/widgets.dart';

/// Tela da ETAPA 2. O conteúdo chega nessa etapa; aqui só a moldura.
class GridPage extends StatelessWidget {
  const GridPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SfScaffold(
      actions: const [
        SfAppBarAction.settings,
        SfAppBarAction.language,
        SfAppBarAction.share,
        SfAppBarAction.theme,
      ],
      body: const SfStagePlaceholder(stage: 2),
    );
  }
}
