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
import 'package:spriteflow/features/import/presentation/controllers/eraser_image.dart';
import 'package:spriteflow/features/import/presentation/controllers/import_controller.dart';
import 'package:spriteflow/features/import/presentation/widgets/eraser_view.dart';

import '../../test/helpers/pump_app.dart';

/// A folha usada em todas as capturas. O espaço antes de `.png` é do arquivo.
const _testSheet = '../assets/sprites/sprite-1-svg-motion-gallery-v1 .png';

const _logo = 'assets/images/spriteflow_logo.png';

/// Tamanho do frame do Figma, renderizado em 2x.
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

class _FixedSlicer implements SpriteSlicer {
  const _FixedSlicer(this.frames);

  final List<SpriteFrame> frames;

  @override
  Future<List<SpriteFrame>> slice(
    Uint8List bytes,
    SliceSpec spec, {
    int cutPadding = 0,
  }) async => frames;
}

Future<void> _capture(
  WidgetTester tester,
  String name, {
  bool import = false,
  AppRoute route = AppRoute.import,
  Future<void> Function()? prepare,
}) async {
  tester.view
    ..physicalSize = phoneSize * _pixelRatio
    ..devicePixelRatio = _pixelRatio;
  addTearDown(tester.view.reset);

  // Folha, pixels e grade são calculados de verdade, mas fora do relógio falso
  // do teste, que não espera o codec nem outro isolate.
  final (sheet, pixels, grid, frames, images, eraserImage) = (await tester
      .runAsync(() async {
        final bytes = await File(_testSheet).readAsBytes();
        final pixels = await readSheetPixels(bytes);
        final sheet = SpriteSheet(
          name: 'sprite-1-svg-motion-gallery-v1.png',
          bytes: bytes,
          width: pixels.width,
          height: pixels.height,
        );
        final grid = (await detectGrid(pixels))!;
        final frames = await const ImageSpriteSlicer().slice(bytes, grid.spec);
        final codec = await ui.instantiateImageCodec(bytes);
        final image = (await codec.getNextFrame()).image;
        codec.dispose();
        final images = await decodeFrames(frames);
        return (
          sheet,
          pixels,
          grid,
          frames,
          images,
          (image: image, rgba: pixels.rgba),
        );
      }))!;

  final container = ProviderContainer(
    overrides: [
      spriteSheetSourceProvider.overrideWithValue(
        FakeSheetSource(sheet: sheet),
      ),
      sheetPixelsReaderProvider.overrideWithValue((_) async => pixels),
      gridDetectorProvider.overrideWithValue((_) async => grid),
      eraserImageProvider.overrideWith((_) async => eraserImage),
      frameImagesProvider.overrideWith((_) async => images),
      spriteSlicerProvider.overrideWithValue(_FixedSlicer(frames)),
      animationExporterProvider.overrideWithValue((_) async => sheet.bytes),
    ],
  );

  await pumpApp(tester, container);

  if (import) {
    await container.read(importControllerProvider.notifier).pick();
    await tester.pumpAndSettle();
  }
  if (const {
    AppRoute.editor,
    AppRoute.export,
    AppRoute.preview,
  }.contains(route)) {
    await container.read(gridControllerProvider.future);
    await container.read(framesControllerProvider.notifier).slice();
  }
  // Com repetição, a animação da prévia nunca termina. Assim, ela para no
  // último quadro.
  if (route == AppRoute.preview) {
    container.read(editorControllerProvider.notifier).toggleLoop();
  }
  // Sempre o mesmo nome, em vez do sorteado.
  container
      .read(exportControllerProvider.notifier)
      .setFileName('SpriteFlow_248259');
  container.read(routerProvider).go(route.path);
  await tester.pumpAndSettle();

  await tester.runAsync(() async {
    await warmImage(const AssetImage(_logo));
    await warmImage(MemoryImage(sheet.bytes));
  });
  await tester.pumpAndSettle();
  await prepare?.call();
  await tester.pumpAndSettle();

  // captureImage do golden ignora o devicePixelRatio da view; por isso a
  // imagem é gerada aqui, já em 2x.
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final image = await tester.runAsync(
    () => layer.toImage(Offset.zero & (phoneSize * _pixelRatio)),
  );
  await expectLater(
    Future<ui.Image>.value(image),
    matchesGoldenFile('../../../docs/screenshots/$name.png'),
  );
  image!.dispose();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  testWidgets('importar', (tester) => _capture(tester, 'import'));

  testWidgets(
    'importar com prévia',
    (tester) => _capture(tester, 'import_preview', import: true),
  );

  testWidgets(
    'recortar',
    (tester) => _capture(tester, 'crop', import: true, route: AppRoute.crop),
  );

  testWidgets(
    'borracha',
    (tester) => _capture(
      tester,
      'eraser',
      import: true,
      route: AppRoute.eraser,
      prepare: () async {
        final sheet = tester.getRect(find.byType(EraserView));
        await tester.dragFrom(
          sheet.center + const Offset(-150, -30),
          const Offset(70, 0),
        );
        await tester.tap(find.byTooltip('Pintar com uma cor'));
        await tester.pumpAndSettle();
        await tester.dragFrom(
          sheet.center + const Offset(30, 30),
          const Offset(90, 0),
        );
      },
    ),
  );

  testWidgets(
    'grade',
    (tester) => _capture(tester, 'grid', import: true, route: AppRoute.grid),
  );

  testWidgets(
    'mover',
    (tester) =>
        _capture(tester, 'editor_move', import: true, route: AppRoute.editor),
  );

  testWidgets(
    'alinhar',
    (tester) => _capture(
      tester,
      'editor_align',
      import: true,
      route: AppRoute.editor,
      prepare: () => tester.tap(find.text('Alinhar')),
    ),
  );

  testWidgets(
    'exportar',
    (tester) =>
        _capture(tester, 'export', import: true, route: AppRoute.export),
  );

  testWidgets(
    'pré-visualizar',
    (tester) =>
        _capture(tester, 'preview', import: true, route: AppRoute.preview),
  );

  testWidgets(
    'configurações',
    (tester) => _capture(tester, 'settings', route: AppRoute.settings),
  );
}
