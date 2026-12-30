import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:spriteflow/features/editor/presentation/editor_page.dart';
import 'package:spriteflow/features/export/presentation/export_page.dart';
import 'package:spriteflow/features/export/presentation/preview_page.dart';
import 'package:spriteflow/features/grid/presentation/grid_page.dart';
import 'package:spriteflow/features/import/presentation/import_page.dart';
import 'package:spriteflow/features/settings/presentation/settings_page.dart';

/// Rotas do app. O fluxo principal é import → grid → editor → export → preview;
/// settings é acessível de qualquer tela pela AppBar.
enum AppRoute {
  import('/import'),
  grid('/grid'),
  editor('/editor'),
  export('/export'),
  preview('/preview'),
  settings('/settings');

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
  };

  /// Rota correspondente a [path], ou `null` se não for uma das telas.
  static AppRoute? fromPath(String path) {
    for (final route in values) {
      if (route.path == path) return route;
    }
    return null;
  }
}

/// Volta para a tela anterior: desempilha quando algo foi empilhado (como
/// configurações) e, senão, vai para a etapa anterior do fluxo.
///
/// Devolve `false` quando já está na tela inicial e não há para onde voltar.
bool goBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
    return true;
  }
  final parent = AppRoute.fromPath(GoRouterState.of(context).uri.path)?.parent;
  if (parent == null) return false;
  context.goNamed(parent.routeName);
  return true;
}

/// `true` quando [goBack] tem para onde levar a partir desta tela.
bool canGoBack(BuildContext context) =>
    context.canPop() ||
    AppRoute.fromPath(GoRouterState.of(context).uri.path)?.parent != null;

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoute.import.path,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoute.import.path,
        name: AppRoute.import.routeName,
        builder: (_, _) => const ImportPage(),
      ),
      GoRoute(
        path: AppRoute.grid.path,
        name: AppRoute.grid.routeName,
        builder: (_, _) => const GridPage(),
      ),
      GoRoute(
        path: AppRoute.editor.path,
        name: AppRoute.editor.routeName,
        builder: (_, _) => const EditorPage(),
      ),
      GoRoute(
        path: AppRoute.export.path,
        name: AppRoute.export.routeName,
        builder: (_, _) => const ExportPage(),
      ),
      GoRoute(
        path: AppRoute.preview.path,
        name: AppRoute.preview.routeName,
        builder: (_, _) => const PreviewPage(),
      ),
      GoRoute(
        path: AppRoute.settings.path,
        name: AppRoute.settings.routeName,
        builder: (_, _) => const SettingsPage(),
      ),
    ],
  );
});
