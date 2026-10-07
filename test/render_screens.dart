// Teste temporário de ETAPA 0: renderiza cada tela no tamanho do frame do
// Figma (425 x 871) para conferência visual contra o design.
// Nao tem sufixo `_test` de proposito: goldens dependem da rasterizacao da
// plataforma, entao ficam fora do `flutter test` padrao. Rode sob demanda:
//   flutter test test/render_screens.dart                 (verifica)
//   flutter test test/render_screens.dart --update-goldens (regera)
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spriteflow/app.dart';
import 'package:spriteflow/core/router/app_router.dart';

/// Carrega as fontes reais — sem isso o flutter_test desenha todo texto como
/// retângulos e a comparação visual com o Figma não vale nada.
Future<void> loadFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final loader = FontLoader(family);
    for (final asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await load('Inter', [
    'assets/fonts/Inter-Regular.ttf',
    'assets/fonts/Inter-Medium.ttf',
    'assets/fonts/Inter-SemiBold.ttf',
  ]);
  // Os IconData do lucide usam fontPackage, então a família efetiva leva o
  // prefixo `packages/<pacote>/`.
  await load('packages/lucide_icons_flutter/Lucide', [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ]);
}

/// Resolve o logo fora do relógio falso do teste, para que ele já esteja no
/// cache quando o frame for capturado.
Future<void> warmLogo() async {
  const provider = AssetImage('assets/images/spriteflow_logo.png');
  final done = Completer<void>();
  final stream = provider.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (_, _) {
      if (!done.isCompleted) done.complete();
      stream.removeListener(listener);
    },
    onError: (_, _) {
      if (!done.isCompleted) done.complete();
      stream.removeListener(listener);
    },
  );
  stream.addListener(listener);
  await done.future;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  for (final route in AppRoute.values) {
    testWidgets('render ${route.name}', (tester) async {
      await tester.binding.setSurfaceSize(const Size(425, 871));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SpriteFlowApp(),
        ),
      );
      await tester.pumpAndSettle();

      container.read(routerProvider).go(route.path);
      await tester.pumpAndSettle();

      // Aquece o cache de imagens: sem isso o Image.asset do logo ainda não
      // resolveu quando o golden é capturado.
      await tester.runAsync(warmLogo);
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${route.name}.png'),
      );
    });
  }
}
