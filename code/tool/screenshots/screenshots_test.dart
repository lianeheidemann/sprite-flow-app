// Gera os prints da interface usados no README, em docs/screenshots/.
//
//   flutter test tool/screenshots --update-goldens
//
// Fica fora de `test/` de propósito: goldens variam entre máquinas (fontes,
// antialiasing), então não entram no `flutter test` do CI.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spriteflow/app/app.dart';
import 'package:spriteflow/app/app_router.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';
import 'package:spriteflow/features/editor/presentation/controllers/frame_images.dart';
import 'package:spriteflow/features/export/presentation/controllers/export_controller.dart';
import 'package:spriteflow/features/grid/data/image_sprite_slicer.dart';
import 'package:spriteflow/features/grid/data/sheet_pixels_reader.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_frame.dart';
import 'package:spriteflow/features/grid/domain/sprite_slicer.dart';
import 'package:spriteflow/features/grid/presentation/controllers/frames_controller.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_controller.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet_source.dart';
import 'package:spriteflow/features/import/presentation/controllers/import_controller.dart';

/// A folha usada em todas as capturas. O espaço antes de `.png` é do arquivo.
const _folhaDeTeste = '../assets/sprites/sprite-1-svg-motion-gallery-v1 .png';

const _logo = 'assets/images/spriteflow_logo.png';

/// Tamanho do frame do Figma, renderizado em 2x.
const _tamanho = Size(425, 871);
const _pixelRatio = 2.0;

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

/// Entrega sempre a mesma folha, no lugar do seletor de arquivos.
class _FonteFixa implements SpriteSheetSource {
  const _FonteFixa(this.folha);

  final SpriteSheet folha;

  @override
  Future<SpriteSheet?> pick() async => folha;
}

class _RecorteFixo implements SpriteSlicer {
  const _RecorteFixo(this.quadros);

  final List<SpriteFrame> quadros;

  @override
  Future<List<SpriteFrame>> slice(
    Uint8List bytes,
    SliceSpec spec, {
    int cutPadding = 0,
  }) async => quadros;
}

Future<void> _capturar(
  WidgetTester tester,
  String nome, {
  bool importar = false,
  AppRoute rota = AppRoute.import,
  Future<void> Function()? preparar,
}) async {
  tester.view
    ..physicalSize = _tamanho * _pixelRatio
    ..devicePixelRatio = _pixelRatio;
  addTearDown(tester.view.reset);

  // Folha, pixels e grade são calculados de verdade, mas fora do relógio falso
  // do teste, que não espera o codec nem outro isolate.
  final (folha, pixels, grade, quadros, imagens) = (await tester.runAsync(
    () async {
      final bytes = await File(_folhaDeTeste).readAsBytes();
      final pixels = await readSheetPixels(bytes);
      final folha = SpriteSheet(
        name: 'sprite-1-svg-motion-gallery-v1.png',
        bytes: bytes,
        width: pixels.width,
        height: pixels.height,
      );
      final grade = (await detectGrid(pixels))!;
      final quadros = await const ImageSpriteSlicer().slice(bytes, grade.spec);
      return (folha, pixels, grade, quadros, await decodeFrames(quadros));
    },
  ))!;

  final container = ProviderContainer(
    overrides: [
      spriteSheetSourceProvider.overrideWithValue(_FonteFixa(folha)),
      sheetPixelsReaderProvider.overrideWithValue((_) async => pixels),
      gridDetectorProvider.overrideWithValue((_) async => grade),
      frameImagesProvider.overrideWith((_) async => imagens),
      spriteSlicerProvider.overrideWithValue(_RecorteFixo(quadros)),
      animationExporterProvider.overrideWithValue((_) async => folha.bytes),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SpriteFlowApp(),
    ),
  );
  await tester.pumpAndSettle();

  if (importar) {
    await container.read(importControllerProvider.notifier).pick();
    await tester.pumpAndSettle();
  }
  if (const {
    AppRoute.editor,
    AppRoute.export,
    AppRoute.preview,
  }.contains(rota)) {
    await container.read(gridControllerProvider.future);
    await container.read(framesControllerProvider.notifier).slice();
  }
  // Com repetição, a animação da prévia nunca termina. Assim, ela para no
  // último quadro.
  if (rota == AppRoute.preview) {
    container.read(editorControllerProvider.notifier).toggleLoop();
  }
  // Sempre o mesmo nome, em vez do sorteado.
  container
      .read(exportControllerProvider.notifier)
      .setFileName('SpriteFlow_248259');
  container.read(routerProvider).go(rota.path);
  await tester.pumpAndSettle();

  await tester.runAsync(() async {
    await warmImage(const AssetImage(_logo));
    await warmImage(MemoryImage(folha.bytes));
  });
  await tester.pumpAndSettle();
  await preparar?.call();
  await tester.pumpAndSettle();

  // captureImage do golden ignora o devicePixelRatio da view; por isso a
  // imagem é gerada aqui, já em 2x.
  final camada = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final imagem = await tester.runAsync(
    () => camada.toImage(Offset.zero & (_tamanho * _pixelRatio)),
  );
  await expectLater(
    Future<ui.Image>.value(imagem),
    matchesGoldenFile('../../../docs/screenshots/$nome.png'),
  );
  imagem!.dispose();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  testWidgets('importar', (tester) => _capturar(tester, 'import'));

  testWidgets(
    'importar com prévia',
    (tester) => _capturar(tester, 'import_preview', importar: true),
  );

  testWidgets(
    'grade',
    (tester) => _capturar(tester, 'grid', importar: true, rota: AppRoute.grid),
  );

  testWidgets(
    'mover',
    (tester) =>
        _capturar(tester, 'editor_move', importar: true, rota: AppRoute.editor),
  );

  testWidgets(
    'alinhar',
    (tester) => _capturar(
      tester,
      'editor_align',
      importar: true,
      rota: AppRoute.editor,
      preparar: () => tester.tap(find.text('Alinhar')),
    ),
  );

  testWidgets(
    'exportar',
    (tester) =>
        _capturar(tester, 'export', importar: true, rota: AppRoute.export),
  );

  testWidgets(
    'pré-visualizar',
    (tester) =>
        _capturar(tester, 'preview', importar: true, rota: AppRoute.preview),
  );

  testWidgets(
    'configurações',
    (tester) => _capturar(tester, 'settings', rota: AppRoute.settings),
  );
}
