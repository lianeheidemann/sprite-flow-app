// Teste temporário de ETAPA 0: renderiza cada tela no tamanho do frame do
// Figma (425 x 871) para conferência visual. Rode com `--update-goldens`.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spriteflow/app.dart';
import 'package:spriteflow/core/router/app_router.dart';

void main() {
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

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${route.name}.png'),
      );
    });
  }
}
