import 'package:flutter/material.dart';

import 'sf_app_bar.dart';

/// Scaffold padrão das telas: fundo do tema, [SfAppBar] no topo e a divisória
/// fina que o Figma mostra acima da área segura inferior.
class SfScaffold extends StatelessWidget {
  const SfScaffold({
    super.key,
    required this.body,
    this.actions,
    this.bottomDivider = true,
  });

  final Widget body;

  /// Ações da AppBar. `null` usa o conjunto padrão de [SfAppBar].
  final List<SfAppBarAction>? actions;

  final bool bottomDivider;

  @override
  Widget build(BuildContext context) {
    final actions = this.actions;
    return Scaffold(
      appBar: actions == null ? const SfAppBar() : SfAppBar(actions: actions),
      body: Column(
        children: [
          Expanded(child: body),
          if (bottomDivider) const Divider(),
          SizedBox(height: MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }
}
