import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/app/app_router.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/theme/interface_scale.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_controller.dart';
import 'package:spriteflow/features/import/data/sheet_eraser.dart';
import 'package:spriteflow/features/import/domain/eraser_stroke.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/presentation/controllers/eraser_image.dart';
import 'package:spriteflow/features/import/presentation/controllers/import_controller.dart';
import 'package:spriteflow/features/import/presentation/widgets/eraser_view.dart';

import '../../../helpers/pump_app.dart';

const _red = 0xC81E28;

/// Uma folha toda vermelha, com a coluna da direita transparente.
Future<EraserImage> _redImage(int width, int height) {
  final rgba = Uint8List(width * height * 4);
  for (var i = 0; i < width * height; i++) {
    if (i % width == width - 1) continue;
    rgba.setAll(i * 4, [0xC8, 0x1E, 0x28, 255]);
  }
  final done = Completer<EraserImage>();
  ui.decodeImageFromPixels(
    rgba,
    width,
    height,
    ui.PixelFormat.rgba8888,
    (image) => done.complete((image: image, rgba: rgba)),
  );
  return done.future;
}

typedef _App = ({ProviderContainer container, List<List<EraserStroke>> erased});

Future<_App> _pump(
  WidgetTester tester, {
  AppRoute route = AppRoute.import,
  Size size = phoneSize,
  bool fail = false,
}) async {
  final image = (await tester.runAsync(
    () => _redImage(sampleSheet.width, sampleSheet.height),
  ))!;
  addTearDown(image.image.dispose);
  final erased = <List<EraserStroke>>[];
  var detections = 0;
  final container = ProviderContainer(
    overrides: [
      spriteSheetSourceProvider.overrideWithValue(
        FakeSheetSource(sheet: sampleSheet),
      ),
      sheetCropperProvider.overrideWithValue((_, _) async => tinyPng),
      sheetEraserProvider.overrideWithValue((_, strokes) async {
        if (fail) throw StateError('sem memória');
        erased.add([...strokes]);
        return tinyPng;
      }),
      eraserImageProvider.overrideWith((_) async => image),
      sheetPixelsReaderProvider.overrideWithValue(
        (_) async => (rgba: Uint8List(4), width: 1, height: 1),
      ),
      gridDetectorProvider.overrideWithValue(
        (_) async => GridDetection(
          spec: SliceSpec(columns: ++detections, rows: 1),
          confidence: DetectionConfidence.high,
        ),
      ),
    ],
  );
  await pumpApp(tester, container, size: size);
  await container.read(importControllerProvider.notifier).pick();
  container.read(routerProvider).go(route.path);
  await tester.pumpAndSettle();
  return (container: container, erased: erased);
}

Future<void> _tapTip(WidgetTester tester, String tooltip) async {
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester) =>
    _tapTip(tester, 'Apagar partes da imagem');

EraserView _view(WidgetTester tester) => tester.widget(find.byType(EraserView));

SpriteSheet _sheet(_App app) =>
    app.container.read(importControllerProvider).value!;

/// Um toque no meio da folha, que é o meio da área da borracha.
Future<void> _dab(WidgetTester tester, [Offset by = Offset.zero]) async {
  await tester.tapAt(tester.getCenter(find.byType(EraserView)) + by);
  await tester.pumpAndSettle();
}

void main() {
  for (final route in [AppRoute.import, AppRoute.grid]) {
    testWidgets('em ${route.name}, apagar e aplicar volta para a tela', (
      tester,
    ) async {
      final app = await _pump(tester, route: route);
      await _open(tester);
      await tester.dragFrom(
        tester.getCenter(find.byType(EraserView)),
        const Offset(40, 0),
      );
      await tester.pumpAndSettle();
      await _tapText(tester, 'Aplicar');

      expect(pathOf(app.container), route.path);
      final stroke = app.erased.single.single;
      expect(stroke.color, isNull);
      expect(stroke.points.first, (x: 148, y: 100));
      expect(stroke.points.last.x, greaterThan(160));
      expect(stroke.points.last.y, 100);
      final sheet = _sheet(app);
      expect((sheet.width, sheet.height), (296, 200));
      expect(sheet.imported, sampleSheet);
      expect(sheet.strokes, [stroke]);
    });
  }

  testWidgets('pintar usa a cor do fundo, a escolhida ou a da imagem', (
    tester,
  ) async {
    await _pump(tester);
    await _open(tester);
    // Sem o pincel, não há cor para escolher.
    expect(find.byTooltip('Cor do pincel'), findsNothing);
    await _tapTip(tester, 'Pintar com uma cor');
    expect(_view(tester).color, _red);

    await _tapTip(tester, 'Cor do pincel');
    expect(find.text('C81E28'), findsOneWidget);
    // Só vale um código inteiro, e só no OK.
    await tester.enterText(find.byType(TextField), '00ff');
    await tester.pumpAndSettle();
    await _tapText(tester, 'OK');
    expect(find.text('OK'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '#00ff7f');
    await tester.pumpAndSettle();
    expect(_view(tester).color, _red);
    await _tapText(tester, 'OK');
    expect(find.text('OK'), findsNothing);
    expect(_view(tester).color, 0x00FF7F);
    await _dab(tester);
    expect(_view(tester).strokes.single.color, 0x00FF7F);

    // Na folha, a cor original; em cima do traço, a dele.
    Future<void> pickAt(Offset by) async {
      await _tapTip(tester, 'Cor do pincel');
      await _tapTip(tester, 'Pegar cor da imagem');
      expect(find.byIcon(LucideIcons.pipette), findsOneWidget);
      await _dab(tester, by);
      expect(find.byIcon(LucideIcons.pipette), findsNothing);
    }

    await pickAt(const Offset(60, 0));
    expect(_view(tester).color, _red);
    await pickAt(Offset.zero);
    expect(_view(tester).color, 0x00FF7F);
    expect(_view(tester).strokes, hasLength(1));
  });

  testWidgets('o pincel em uso é maior e a cor sai de trás dele', (
    tester,
  ) async {
    await _pump(tester);
    await _open(tester);
    final eraser = find.byTooltip('Deixar transparente');
    final brush = find.byTooltip('Pintar com uma cor');
    final view = tester.getRect(find.byType(EraserView));
    expect(tester.getSize(brush), tester.getSize(eraser));

    await _tapTip(tester, 'Pintar com uma cor');
    final color = tester.getRect(find.byTooltip('Cor do pincel'));
    final tool = tester.getRect(brush);
    expect(tool.height, greaterThan(tester.getSize(eraser).height));
    expect(tool.width, greaterThan(color.width));
    expect(color.left, closeTo(tool.right, 2));
    expect(color.center.dy, closeTo(tool.center.dy, 0.5));
    // A imagem não muda de lugar.
    expect(tester.getRect(find.byType(EraserView)), view);

    await _tapTip(tester, 'Deixar transparente');
    expect(find.byTooltip('Cor do pincel'), findsNothing);
  });

  testWidgets('um toque na paleta ou na área de cor já vale', (tester) async {
    await _pump(tester);
    await _open(tester);
    await _tapTip(tester, 'Pintar com uma cor');
    await _tapTip(tester, 'Cor do pincel');
    final area = find.byType(SfColorArea);
    Future<void> touch(Finder target, double x, double y) async {
      final rect = tester.getRect(target).deflate(0.01);
      await tester.tapAt(
        rect.topLeft + Offset(rect.width * x, rect.height * y),
      );
      await tester.pumpAndSettle();
    }

    // Uma cor da paleta fecha a área; o círculo colorido a abre.
    await _tapTip(tester, '#FFD54F');
    expect(_view(tester).color, 0xFFD54F);
    expect(find.text('FFD54F'), findsOneWidget);
    expect(area, findsNothing);
    await _tapTip(tester, 'Outra cor');
    expect(area, findsOneWidget);
    expect(_view(tester).color, 0xFFD54F);

    // Um código digitado aparece na área.
    await tester.enterText(find.byType(TextField), '800000');
    await tester.pumpAndSettle();
    final shown = tester.widget<SfColorArea>(area).color;
    expect((shown.hue, shown.saturation), (0, 1));
    expect(shown.value, closeTo(0.5, 0.01));

    // Os cantos: cor pura, branco e preto. A matiz não se perde.
    await touch(find.byType(SfHueBar), 0.5, 0.5);
    expect(tester.widget<SfColorArea>(area).color.hue, closeTo(180, 1));
    await touch(area, 1, 0);
    expect(_view(tester).color, 0x00FFFF);
    expect(find.text('00FFFF'), findsOneWidget);
    await touch(area, 0, 0);
    expect(_view(tester).color, 0xFFFFFF);
    await touch(area, 0.5, 1);
    expect(_view(tester).color, 0);
    await touch(area, 1, 0);
    expect(_view(tester).color, 0x00FFFF);

    // Arrastar para baixo escurece, sem fechar o painel.
    final top = tester.getTopLeft(area);
    await tester.dragFrom(
      tester.getRect(area).topRight + const Offset(-1, 1),
      const Offset(0, 400),
    );
    await tester.pumpAndSettle();
    expect(_view(tester).color, 0);
    expect(tester.getTopLeft(area), top);

    // Fechar tocando fora mantém a escolha, sem desenhar.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(_view(tester).color, 0);
    expect(_view(tester).strokes, isEmpty);
  });

  testWidgets('desfazer tira um traço por vez, mesmo depois de aplicar', (
    tester,
  ) async {
    final app = await _pump(tester);
    await _open(tester);
    await _dab(tester);
    await _dab(tester, const Offset(30, 0));
    await _tapText(tester, 'Aplicar');
    expect(_sheet(app).strokes, hasLength(2));

    await _open(tester);
    await _tapTip(tester, 'Desfazer');
    await _tapText(tester, 'Aplicar');
    expect(_sheet(app).strokes, hasLength(1));

    await _open(tester);
    await _tapTip(tester, 'Desfazer');
    await _tapText(tester, 'Aplicar');
    expect(_sheet(app), same(sampleSheet));
  });

  testWidgets('refazer devolve os traços, até haver um novo', (tester) async {
    final app = await _pump(tester);
    await _open(tester);
    List<EraserStroke> strokes() => [..._view(tester).strokes];
    void expectEnabled({required bool undo, required bool redo}) {
      bool enabled(String tip) =>
          tester
              .widget<SfIconButton>(
                find.ancestor(
                  of: find.byTooltip(tip),
                  matching: find.byType(SfIconButton),
                ),
              )
              .onPressed !=
          null;
      expect((enabled('Desfazer'), enabled('Refazer')), (undo, redo));
    }

    expectEnabled(undo: false, redo: false);
    await _dab(tester);
    await _tapTip(tester, 'Pintar com uma cor');
    await _dab(tester, const Offset(30, 0));
    final drawn = strokes();
    expect([for (final s in drawn) s.color], [null, _red]);
    expectEnabled(undo: true, redo: false);

    await _tapTip(tester, 'Desfazer');
    expect(strokes(), [drawn.first]);
    expectEnabled(undo: true, redo: true);
    await _tapTip(tester, 'Desfazer');
    expect(strokes(), isEmpty);
    expectEnabled(undo: false, redo: true);
    await _tapTip(tester, 'Refazer');
    expect(strokes(), [drawn.first]);
    await _tapTip(tester, 'Refazer');
    expect(strokes(), drawn);
    expectEnabled(undo: true, redo: false);

    // Um traço novo apaga o que podia ser refeito.
    await _tapTip(tester, 'Desfazer');
    await _dab(tester, const Offset(-30, 0));
    expectEnabled(undo: true, redo: false);
    final kept = strokes();

    // Só vai para o arquivo o que está na tela.
    await _dab(tester, const Offset(0, 20));
    await _tapTip(tester, 'Desfazer');
    await _tapText(tester, 'Aplicar');
    expect(_sheet(app).strokes, kept);

    // Um traço já aplicado também pode ser desfeito e refeito.
    await _open(tester);
    expectEnabled(undo: true, redo: false);
    await _tapTip(tester, 'Desfazer');
    await _tapTip(tester, 'Refazer');
    expect(strokes(), kept);
  });

  testWidgets('voltar não salva', (tester) async {
    final app = await _pump(tester);
    await _open(tester);
    await _dab(tester);
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(app.erased, isEmpty);
    expect(_sheet(app), same(sampleSheet));
  });

  testWidgets('se falhar, avisa e mantém os traços', (tester) async {
    final app = await _pump(tester, fail: true);
    await _open(tester);
    await _dab(tester);
    await _tapText(tester, 'Aplicar');
    expect(find.text('Não foi possível apagar'), findsOneWidget);
    expect(_view(tester).strokes, hasLength(1));
    expect(_sheet(app), same(sampleSheet));
  });

  testWidgets('dois dedos aproximam sem deixar risco', (tester) async {
    await _pump(tester);
    await _open(tester);
    final center = tester.getCenter(find.byType(EraserView));
    final left = await tester.startGesture(center - const Offset(20, 0));
    final right = await tester.startGesture(center + const Offset(20, 0));
    await left.moveBy(const Offset(-60, 0));
    await right.moveBy(const Offset(60, 0));
    await tester.pump();
    await left.up();
    // O dedo que sobra também não desenha.
    await right.moveBy(const Offset(0, 40));
    await right.up();
    await tester.pumpAndSettle();
    expect(_view(tester).strokes, isEmpty);

    // Quatro vezes maior: o mesmo movimento cobre menos pixels.
    await _dab(tester);
    await _dab(tester, const Offset(80, 0));
    final [first, second] = _view(tester).strokes;
    expect(first.points.single, (x: 148, y: 100));
    final fit = 296 / tester.getSize(find.byType(EraserView)).width;
    expect(second.points.single.x - 148, closeTo(80 * fit / 4, 1.5));
  });

  testWidgets('recorte e borracha se somam, e cada um se desfaz sozinho', (
    tester,
  ) async {
    final app = await _pump(tester);
    final import = app.container.read(importControllerProvider.notifier);
    const area = (left: 100, top: 50, width: 80, height: 60);
    await import.crop(area);
    await tester.pumpAndSettle();
    await _open(tester);
    await _dab(tester);
    await _tapText(tester, 'Aplicar');
    // O meio do recorte, contado na folha inteira.
    final strokes = _sheet(app).strokes;
    expect(strokes.single.points.single, (x: 140, y: 80));
    expect(_sheet(app).cropArea, area);

    await import.crop(sampleSheet.fullArea);
    expect(_sheet(app).strokes, strokes);
    expect((_sheet(app).width, _sheet(app).height), (296, 200));

    await import.crop(area);
    await import.erase(const []);
    expect(_sheet(app).strokes, isEmpty);
    expect(_sheet(app).cropArea, area);
  });

  testWidgets('apagar mantém a grade ajustada à mão', (tester) async {
    final app = await _pump(tester, route: AppRoute.grid);
    final grid = app.container.read(gridControllerProvider.notifier)
      ..setColumns(5)
      ..setSpriteCut(false);
    Future<GridState> eraseAt(int x) async {
      await app.container.read(importControllerProvider.notifier).erase([
        EraserStroke(points: [(x: x, y: 1)], size: 1),
      ]);
      await tester.pumpAndSettle();
      return app.container.read(gridControllerProvider).value!;
    }

    var state = await eraseAt(1);
    expect(state.spec.columns, 5);
    expect(state.autoFit, isFalse);
    expect(state.spriteCut, isFalse);

    // Com o ajuste automático, vale a detecção mais nova.
    grid.setAutoFit(true);
    state = await eraseAt(2);
    expect(state.spec.columns, 3);
    expect(state.autoFit, isTrue);
  });

  for (final width in [320.0, 360.0, 425.0]) {
    testWidgets('nada é cortado em $width', (tester) async {
      final app = await _pump(tester, size: Size(width, 640));
      if (width == 320) {
        app.container.read(interfaceScaleProvider.notifier).set(1.2);
        await tester.pumpAndSettle();
      }
      await showSystemBars(tester);
      const bottom = 640 - navigationBar;
      await _open(tester);
      await _tapTip(tester, 'Pintar com uma cor');
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byType(SfPrimaryButton)).bottom,
        lessThanOrEqualTo(bottom),
      );
      expect(find.text('Aplicar').hitTestable(), findsOneWidget);
      final card = tester.getRect(find.byType(SfCard)).deflate(1);
      for (final tip in [
        'Deixar transparente',
        'Pintar com uma cor',
        'Cor do pincel',
        'Desfazer',
        'Refazer',
      ]) {
        final button = find.byTooltip(tip).hitTestable();
        expect(button, findsOneWidget);
        expect(tester.getRect(button).right, lessThan(card.right));
      }
      // A área aberta, porque a cor da folha não está na paleta.
      await _tapTip(tester, 'Cor do pincel');
      expect(tester.takeException(), isNull);
      expect(find.text('OK').hitTestable(), findsOneWidget);
      for (final tip in ['#FFFFFF', 'Pegar cor da imagem']) {
        expect(find.byTooltip(tip).hitTestable(), findsOneWidget);
      }
      // Nada fica embaixo dos botões do Android, com a área aberta ou não.
      expect(
        tester.getRect(find.byType(SfHueBar)).bottom,
        lessThanOrEqualTo(bottom),
      );
      await _tapTip(tester, '#FFFFFF');
      expect(tester.getRect(find.text('OK')).bottom, lessThan(bottom));
      await _tapTip(tester, 'Outra cor');
      // Com o teclado, o campo e o OK continuam ao alcance.
      await showSystemBars(tester, keyboard: 280);
      await tester.ensureVisible(find.byType(SfHueBar));
      await tester.pumpAndSettle();
      expect(find.byType(SfHueBar).hitTestable(), findsOneWidget);
      await tester.ensureVisible(find.text('OK'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('OK').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('a prévia é igual ao arquivo, pixel a pixel', (tester) async {
    const width = 40;
    const height = 30;
    const scale = 10;
    const strokes = [
      EraserStroke(points: [(x: 3, y: 3), (x: 30, y: 21)], size: 6),
      EraserStroke(
        points: [(x: 36, y: 2), (x: 20, y: 28)],
        size: 3,
        color: 0x2040FF,
      ),
      EraserStroke(points: [(x: 25, y: 15)], size: 1),
    ];
    final key = GlobalKey();
    final image = (await tester.runAsync(() => _redImage(width, height)))!;
    addTearDown(image.image.dispose);
    final painter = EraserPainter(
      image: image.image,
      area: (left: 0, top: 0, width: width, height: height),
      origin: Offset.zero,
      scale: scale.toDouble(),
      strokes: [
        for (final stroke in strokes)
          (
            path: pathOfCoverage(StrokeCoverage.of(stroke)),
            color: stroke.color,
          ),
      ],
    );
    await tester.pumpWidget(
      Center(
        child: RepaintBoundary(
          key: key,
          child: CustomPaint(
            painter: painter,
            size: Size(width * scale.toDouble(), height * scale.toDouble()),
          ),
        ),
      ),
    );
    final (shown, file) = (await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final shot = await boundary.toImage();
      final shown = (await shot.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      ))!.buffer.asUint8List();
      shot.dispose();
      final source = img.Image.fromBytes(
        width: width,
        height: height,
        bytes: image.rgba.buffer,
        numChannels: 4,
      );
      final bytes = await eraseSheet(img.encodePng(source), strokes);
      return (shown, img.decodePng(bytes)!);
    }))!;
    for (final p in file) {
      final i =
          ((p.y * scale + scale ~/ 2) * width * scale +
              p.x * scale +
              scale ~/ 2) *
          4;
      expect(shown.sublist(i, i + 4), [
        p.r,
        p.g,
        p.b,
        p.a,
      ], reason: '(${p.x}, ${p.y})');
    }
  });
}
