import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Rotas do app. O fluxo principal é import → grid → editor → export → preview;
/// settings é acessível de qualquer tela pela AppBar, e crop e
/// eraser, das duas primeiras.
///
/// Só os endereços ficam aqui. Quem liga cada um à sua tela é
/// `app/app_router.dart`, para o `core` não depender das telas.
enum AppRoute {
  import('/import'),
  grid('/grid'),
  editor('/editor'),
  export('/export'),
  preview('/preview'),
  settings('/settings'),
  crop('/crop'),
  eraser('/eraser');

  const AppRoute(this.path);

  final String path;

  /// Nome usado em `context.goNamed` / `pushNamed`.
  String get routeName => name;

  /// Tela anterior no fluxo, para onde o botão de voltar leva quando não há
  /// histórico na pilha (o fluxo navega com `go`, que substitui a pilha).
  /// `null` na tela inicial.
  AppRoute? get parent => switch (this) {
    AppRoute.import => null,
    AppRoute.grid => AppRoute.import,
    AppRoute.editor => AppRoute.grid,
    AppRoute.export => AppRoute.editor,
    AppRoute.preview => AppRoute.export,
    AppRoute.settings => AppRoute.import,
    AppRoute.crop || AppRoute.eraser => AppRoute.import,
  };

  /// Rota correspondente a [path], ou `null` se não for uma das telas.
  static AppRoute? fromPath(String path) {
    for (final route in values) {
      if (route.path == path) return route;
    }
    return null;
  }
}

extension AppNavigation on BuildContext {
  /// Vai para uma etapa do fluxo, no lugar da tela atual.
  void goToRoute(AppRoute route) => goNamed(route.routeName);

  /// Abre uma tela por cima da atual, para voltar a ela depois.
  void pushRoute(AppRoute route) => pushNamed<void>(route.routeName);

  AppRoute? get _previousRoute =>
      AppRoute.fromPath(GoRouterState.of(this).uri.path)?.parent;

  /// `true` quando [goBack] tem para onde levar a partir desta tela.
  bool get canGoBack => canPop() || _previousRoute != null;

  /// Volta para a tela anterior: desempilha quando algo foi empilhado (como
  /// configurações) e, senão, vai para a etapa anterior do fluxo.
  void goBack() {
    if (canPop()) {
      pop();
    } else if (_previousRoute case final previous?) {
      goToRoute(previous);
    }
  }
}
