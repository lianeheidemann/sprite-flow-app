import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/editor/presentation/editor_page.dart';
import '../../features/export/presentation/export_page.dart';
import '../../features/grid/presentation/grid_page.dart';
import '../../features/import/presentation/import_page.dart';
import '../../features/settings/presentation/settings_page.dart';

/// Rotas do app. O fluxo principal é import → grid → editor → export;
/// settings é acessível de qualquer tela pela AppBar.
enum AppRoute {
  import('/import'),
  grid('/grid'),
  editor('/editor'),
  export('/export'),
  settings('/settings');

  const AppRoute(this.path);

  final String path;

  /// Nome usado em `context.goNamed` / `pushNamed`.
  String get routeName => name;
}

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
        path: AppRoute.settings.path,
        name: AppRoute.settings.routeName,
        builder: (_, _) => const SettingsPage(),
      ),
    ],
  );
});
