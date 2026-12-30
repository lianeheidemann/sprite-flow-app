// Renderiza cada tela no tamanho do frame do Figma (425 x 871) para
// conferência visual contra o design.
//
// Não tem sufixo `_test` de propósito: goldens dependem da rasterização da
// plataforma, então ficam fora do `flutter test` padrão. Rode sob demanda:
//   flutter test test/render_screens.dart                 (verifica)
//   flutter test test/render_screens.dart --update-goldens (regera)
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spriteflow/app/app.dart';
import 'package:spriteflow/app/app_router.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_controller.dart';
import 'package:spriteflow/features/import/data/file_picker_sprite_sheet_source.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet_source.dart';
import 'package:spriteflow/features/import/presentation/controllers/import_controller.dart';

const _logo = 'assets/images/spriteflow_logo.png';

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

/// Resolve uma imagem fora do relógio falso do teste, para que ela já esteja no
/// cache quando o frame for capturado.
Future<void> warmImage(ImageProvider provider) async {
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

/// Fonte de teste: entrega o próprio logo do app como se fosse a sprite sheet,
/// só para ter uma imagem real no preview.
class _FonteDoLogo implements SpriteSheetSource {
  const _FonteDoLogo(this.folha);

  final SpriteSheet folha;

  @override
  Future<SpriteSheet?> pick() async => folha;
}

Future<void> _pump(WidgetTester tester, ProviderContainer container) async {
  await tester.binding.setSurfaceSize(const Size(425, 871));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SpriteFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  for (final route in AppRoute.values) {
    testWidgets('render ${route.name}', (tester) async {
      final container = ProviderContainer();
      await _pump(tester, container);

      container.read(routerProvider).go(route.path);
      await tester.pumpAndSettle();

      await tester.runAsync(() => warmImage(const AssetImage(_logo)));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${route.name}.png'),
      );
    });
  }

  testWidgets('render import_preview', (tester) async {
    final folha = await _folhaDoLogo();

    final container = ProviderContainer(
      overrides: [
        spriteSheetSourceProvider.overrideWithValue(_FonteDoLogo(folha)),
      ],
    );
    await _pump(tester, container);

    await container.read(importControllerProvider.notifier).pick();
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await warmImage(const AssetImage(_logo));
      await warmImage(MemoryImage(folha.bytes));
    });
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/import_preview.png'),
    );
  });

  testWidgets('render grid_preview', (tester) async {
    final folha = await _folhaDoLogo();

    final container = ProviderContainer(
      overrides: [
        spriteSheetSourceProvider.overrideWithValue(_FonteDoLogo(folha)),
        // A detecção real roda num isolate, que o relógio falso do teste não
        // espera; aqui só interessa o desenho da grade.
        sheetPixelsReaderProvider.overrideWithValue(
          (_) async => (rgba: Uint8List(4), width: 1, height: 1),
        ),
        gridDetectorProvider.overrideWithValue(
          (_) async => const GridDetection(
            spec: SliceSpec(columns: 4, rows: 4),
            confidence: DetectionConfidence.high,
          ),
        ),
      ],
    );
    await _pump(tester, container);

    await container.read(importControllerProvider.notifier).pick();
    await tester.pumpAndSettle();
    container.read(routerProvider).go(AppRoute.grid.path);
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await warmImage(const AssetImage(_logo));
      await warmImage(MemoryImage(folha.bytes));
    });
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/grid_preview.png'),
    );
  });
}

/// Monta uma folha a partir do logo do app, com as dimensões reais do PNG.
Future<SpriteSheet> _folhaDoLogo() async {
  late final SpriteSheet folha;
  await TestWidgetsFlutterBinding.instance.runAsync(() async {
    final data = await rootBundle.load(_logo);
    final bytes = data.buffer.asUint8List();
    final (largura, altura) = await decodeImageSize(bytes);
    folha = SpriteSheet(
      name: 'spriteflow_logo.png',
      bytes: bytes,
      width: largura,
      height: altura,
    );
  });
  return folha;
}
