import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/widgets/sf_app_bar.dart';

/// Scaffold padrão das telas: fundo do tema, [SfAppBar] no topo e a divisória
/// fina que o Figma mostra acima da área segura inferior.
///
/// O voltar do sistema (botão ou gesto do Android) faz o mesmo que a seta da
/// AppBar: sem isso, como o fluxo navega com `go`, ele fecharia o app em vez
/// de voltar uma etapa.
class SfScaffold extends StatelessWidget {
  const SfScaffold({
    super.key,
    required this.body,
    this.actions,
    this.showForward = false,
    this.onForward,
    this.bottomDivider = true,
  });

  final Widget body;

  /// Ações da AppBar. `null` usa o conjunto padrão de [SfAppBar].
  final List<SfAppBarAction>? actions;

  /// Seta de avançar da AppBar; veja [SfAppBar.showForward].
  final bool showForward;
  final VoidCallback? onForward;

  final bool bottomDivider;

  @override
  Widget build(BuildContext context) {
    final actions = this.actions;
    // Só intercepta quando não há nada empilhado: aí o Navigator fecharia o
    // app, e o certo é ir para a etapa anterior.
    final interceptBack = !context.canPop() && context.canGoBack;
    return PopScope(
      canPop: !interceptBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.goBack();
      },
      child: Scaffold(
        appBar: actions == null
            ? SfAppBar(showForward: showForward, onForward: onForward)
            : SfAppBar(
                actions: actions,
                showForward: showForward,
                onForward: onForward,
              ),
        body: Column(
          children: [
            Expanded(child: body),
            if (bottomDivider) const Divider(),
            SizedBox(height: MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    );
  }
}
