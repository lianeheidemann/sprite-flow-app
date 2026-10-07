import 'package:flutter/material.dart';

import '../../../core/widgets/widgets.dart';

/// Tela da ETAPA 1. O conteúdo chega nessa etapa; aqui só a moldura.
class ImportPage extends StatelessWidget {
  const ImportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SfScaffold(
      actions: const [
        SfAppBarAction.settings,
        SfAppBarAction.language,
        SfAppBarAction.share,
        SfAppBarAction.theme,
      ],
      body: const SfWatermark(child: SfStagePlaceholder(stage: 1)),
    );
  }
}
