import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/app/app_router.dart';
import 'package:spriteflow/core/l10n/locale_controller.dart';
import 'package:spriteflow/core/navigation/app_route.dart';

import '../helpers/editor_frames.dart';
import '../helpers/pump_app.dart';

Future<ProviderContainer> _open(
  WidgetTester tester, [
  ProviderContainer? container,
]) async {
  container ??= ProviderContainer();
  await pumpApp(tester, container);
  return container;
}

void main() {
  testWidgets('abre em /import com a AppBar montada', (tester) async {
    final container = await _open(tester);

    expect(find.text('SpriteFlow'), findsOneWidget);
    expect(find.text('Adicionar imagem'), findsOneWidget);
    expect(container.read(routerProvider).state.uri.path, AppRoute.import.path);
  });

  testWidgets('cada rota monta e mostra o seu conteúdo', (tester) async {
    final container = await _open(tester);
    final router = container.read(routerProvider);

    for (final route in AppRoute.values) {
      router.go(route.path);
      await tester.pumpAndSettle();

      expect(
        router.state.uri.path,
        route.path,
        reason: 'esperava estar em ${route.path}',
      );
      expect(
        find.text(switch (route) {
          AppRoute.import => 'Adicionar imagem',
          // Sem folha importada, grade e editor pedem a importação antes.
          AppRoute.grid ||
          AppRoute.editor ||
          AppRoute.export ||
          AppRoute.preview ||
          AppRoute.crop ||
          AppRoute.eraser => 'Importe uma sprite sheet primeiro',
          AppRoute.settings => 'Tamanho da interface',
        }),
        findsOneWidget,
        reason: '${route.name} deveria montar seu conteúdo',
      );
      expect(find.text('SpriteFlow'), findsOneWidget);
    }
  });

  testWidgets('nenhuma tela mostra o ícone de compartilhar', (tester) async {
    final container = await _open(tester);

    for (final route in AppRoute.values) {
      container.read(routerProvider).go(route.path);
      await tester.pumpAndSettle();
      expect(find.byIcon(LucideIcons.share2), findsNothing, reason: route.name);
    }
  });

  testWidgets('o app é escuro mesmo com o celular no modo claro', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final container = await _open(tester);

    for (final route in AppRoute.values) {
      container.read(routerProvider).go(route.path);
      await tester.pumpAndSettle();
      final theme = Theme.of(tester.element(find.byType(Scaffold).last));
      expect(theme.brightness, Brightness.dark, reason: route.name);
      expect(find.byIcon(LucideIcons.sun), findsNothing, reason: route.name);
    }
  });

  testWidgets('o ícone de globo troca o idioma e os textos acompanham', (
    tester,
  ) async {
    final container = await _open(tester);

    expect(container.read(localeControllerProvider), defaultLocale);
    expect(find.text('Adicionar imagem'), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.globe));
    await tester.pumpAndSettle();

    expect(container.read(localeControllerProvider), const Locale('en'));
    expect(find.text('Add image'), findsOneWidget);
  });

  testWidgets('o editor mostra só configurações e download na AppBar', (
    tester,
  ) async {
    final container = await _open(tester);

    container.read(routerProvider).go(AppRoute.editor.path);
    await tester.pumpAndSettle();

    expect(find.byIcon(LucideIcons.settings), findsOneWidget);
    expect(find.byIcon(LucideIcons.arrowDownToLine), findsOneWidget);
    expect(find.byIcon(LucideIcons.share2), findsNothing);
    expect(find.byIcon(LucideIcons.sun), findsNothing);
  });

  testWidgets('a tela inicial não mostra a seta de voltar', (tester) async {
    await _open(tester);

    expect(find.byIcon(LucideIcons.chevronLeft), findsNothing);
  });

  testWidgets('cada seta só aparece onde há para onde ir', (tester) async {
    final container = await _open(tester);
    final router = container.read(routerProvider);

    // (voltar, avançar), sem nenhuma folha importada.
    const expected = {
      AppRoute.import: (false, false),
      AppRoute.grid: (true, false),
      AppRoute.editor: (true, false),
      AppRoute.export: (true, false),
      AppRoute.preview: (true, false),
      AppRoute.settings: (true, false),
    };
    for (final MapEntry(key: route, value: (back, forward))
        in expected.entries) {
      router.go(route.path);
      await tester.pumpAndSettle();
      expect(
        find.byIcon(LucideIcons.chevronLeft),
        back ? findsOneWidget : findsNothing,
        reason: 'voltar em ${route.name}',
      );
      expect(
        find.byIcon(LucideIcons.chevronRight),
        forward ? findsOneWidget : findsNothing,
        reason: 'avançar em ${route.name}',
      );
    }
  });

  testWidgets('a seta de avançar leva do editor à exportação', (tester) async {
    final container = await _open(tester, editorContainer());
    final router = container.read(routerProvider);
    router.go(AppRoute.editor.path);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ir para a próxima tela'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoute.export.path);
  });

  testWidgets('a seta de voltar leva à etapa anterior do fluxo', (
    tester,
  ) async {
    final container = await _open(tester);
    final router = container.read(routerProvider);

    router.go(AppRoute.preview.path);
    await tester.pumpAndSettle();

    for (final expected in [
      AppRoute.export,
      AppRoute.editor,
      AppRoute.grid,
      AppRoute.import,
    ]) {
      await tester.tap(find.byIcon(LucideIcons.chevronLeft));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, expected.path);
    }
    expect(find.byIcon(LucideIcons.chevronLeft), findsNothing);
  });

  testWidgets('voltar de configurações retorna à tela de onde se veio', (
    tester,
  ) async {
    final container = await _open(tester);
    final router = container.read(routerProvider);

    router.go(AppRoute.editor.path);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(LucideIcons.settings));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoute.settings.path);

    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoute.editor.path);
  });

  testWidgets('o voltar do sistema também volta uma etapa', (tester) async {
    final container = await _open(tester);
    final router = container.read(routerProvider);

    router.go(AppRoute.editor.path);
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoute.grid.path);
  });
}
