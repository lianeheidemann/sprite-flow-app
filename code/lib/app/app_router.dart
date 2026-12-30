import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/features/editor/presentation/editor_page.dart';
import 'package:spriteflow/features/export/presentation/export_page.dart';
import 'package:spriteflow/features/export/presentation/preview_page.dart';
import 'package:spriteflow/features/grid/presentation/grid_page.dart';
import 'package:spriteflow/features/import/presentation/import_page.dart';
import 'package:spriteflow/features/settings/presentation/settings_page.dart';

/// A tela de cada rota.
Widget _pageOf(AppRoute route) => switch (route) {
  AppRoute.import => const ImportPage(),
  AppRoute.grid => const GridPage(),
  AppRoute.editor => const EditorPage(),
  AppRoute.export => const ExportPage(),
  AppRoute.preview => const PreviewPage(),
  AppRoute.settings => const SettingsPage(),
};

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: AppRoute.import.path,
    routes: [
      for (final route in AppRoute.values)
        GoRoute(
          path: route.path,
          name: route.routeName,
          builder: (_, _) => _pageOf(route),
        ),
    ],
  ),
);
