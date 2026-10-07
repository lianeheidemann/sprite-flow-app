import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/app.dart';
import 'package:spriteflow/core/l10n/locale_controller.dart';
import 'package:spriteflow/core/router/app_router.dart';
import 'package:spriteflow/core/theme/theme_controller.dart';

/// Monta o app com um container próprio, para poder ler o estado depois.
Future<ProviderContainer> pumpApp(WidgetTester tester) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SpriteFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('abre em /import com a AppBar montada', (tester) async {
    final container = await pumpApp(tester);

    expect(find.text('SpriteFlow'), findsOneWidget);
    // /import já é a tela da ETAPA 1, não um placeholder.
    expect(find.text('Adicionar imagem'), findsOneWidget);
    expect(container.read(routerProvider).state.uri.path, AppRoute.import.path);
  });

  testWidgets('cada rota monta e mostra o placeholder da sua etapa', (
    tester,
  ) async {
    final container = await pumpApp(tester);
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
          // Sem folha importada, a grade pede a importação antes.
          AppRoute.grid => 'Importe uma sprite sheet primeiro',
          _ => 'Em construção',
        }),
        findsOneWidget,
        reason: '${route.name} deveria montar seu conteúdo',
      );
      expect(find.text('SpriteFlow'), findsOneWidget);
    }
  });

  testWidgets('o ícone de sol alterna o tema', (tester) async {
    final container = await pumpApp(tester);

    expect(container.read(themeControllerProvider), ThemeMode.dark);

    await tester.tap(find.byIcon(LucideIcons.sun));
    await tester.pumpAndSettle();

    expect(container.read(themeControllerProvider), ThemeMode.light);
    // No tema claro o ícone vira lua, para voltar ao escuro.
    expect(find.byIcon(LucideIcons.moon), findsOneWidget);
  });

  testWidgets('o ícone de globo troca o idioma e os textos acompanham', (
    tester,
  ) async {
    final container = await pumpApp(tester);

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
    final container = await pumpApp(tester);

    container.read(routerProvider).go(AppRoute.editor.path);
    await tester.pumpAndSettle();

    expect(find.byIcon(LucideIcons.settings), findsOneWidget);
    expect(find.byIcon(LucideIcons.arrowDownToLine), findsOneWidget);
    expect(find.byIcon(LucideIcons.share2), findsNothing);
    expect(find.byIcon(LucideIcons.sun), findsNothing);
  });

  testWidgets('a tela inicial não mostra a seta de voltar', (tester) async {
    await pumpApp(tester);

    expect(find.byIcon(LucideIcons.chevronLeft), findsNothing);
  });

  testWidgets('a seta de voltar leva à etapa anterior do fluxo', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    final router = container.read(routerProvider);

    router.go(AppRoute.export.path);
    await tester.pumpAndSettle();

    for (final esperado in [AppRoute.editor, AppRoute.grid, AppRoute.import]) {
      await tester.tap(find.byIcon(LucideIcons.chevronLeft));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, esperado.path);
    }
    expect(find.byIcon(LucideIcons.chevronLeft), findsNothing);
  });

  testWidgets('voltar de configurações retorna à tela de onde se veio', (
    tester,
  ) async {
    final container = await pumpApp(tester);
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
    final container = await pumpApp(tester);
    final router = container.read(routerProvider);

    router.go(AppRoute.editor.path);
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoute.grid.path);
  });
}
