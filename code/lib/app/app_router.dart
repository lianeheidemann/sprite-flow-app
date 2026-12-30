import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/features/editor/editor.dart';
import 'package:spriteflow/features/export/export.dart';
import 'package:spriteflow/features/grid/grid.dart';
import 'package:spriteflow/features/import/import.dart';
import 'package:spriteflow/features/settings/settings.dart';

/// A tela de cada rota.
Widget _pageOf(AppRoute route) => switch (route) {
  AppRoute.import => const ImportPage(),
  AppRoute.grid => const GridPage(),
  AppRoute.editor => const EditorPage(),
  AppRoute.export => const ExportPage(),
  AppRoute.preview => const PreviewPage(),
  AppRoute.settings => const SettingsPage(),
  AppRoute.crop => const CropPage(),
  AppRoute.eraser => const EraserPage(),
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
