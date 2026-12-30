import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spriteflow/app/app_router.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/preferences/saved_choice.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_frame.dart';
import 'package:spriteflow/features/grid/domain/sprite_slicer.dart';
import 'package:spriteflow/features/grid/presentation/controllers/frames_controller.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_colors.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_controller.dart';
import 'package:spriteflow/features/grid/presentation/widgets/grid_preview.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/presentation/controllers/import_controller.dart';

import '../../../helpers/pump_app.dart';

const _grid4x4 = GridDetection(
  spec: SliceSpec(columns: 4, rows: 4),
  confidence: DetectionConfidence.high,
);

/// Um sprite na primeira célula (74 x 50) que passa 5 px para a direita.
const _overflowing = GridDetection(
  spec: SliceSpec(columns: 4, rows: 4),
  confidence: DetectionConfidence.high,
  islands: [
    (
      bounds: (left: 10, top: 5, width: 69, height: 40),
      centerX: 40,
      centerY: 25,
      mass: 900,
    ),
  ],
);

Finder sliderOf(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(SfSliderRow)),
  matching: find.byType(Slider),
);

/// Arrasta o controle deslizante de [label], a partir de onde ele está.
Future<void> dragSlider(WidgetTester tester, String label, double dx) async {
  final slider = sliderOf(label);
  await tester.ensureVisible(slider);
  await tester.pumpAndSettle();
  // Aos poucos, como um dedo: a tela se redesenha entre um movimento e outro.
  await tester.timedDrag(
    slider,
    Offset(dx, 0),
    const Duration(milliseconds: 300),
  );
  await tester.pumpAndSettle();
}

/// Dublê do recorte: devolve um quadro por célula, com o tamanho que a
/// [SliceSpec] calcula.
class _FakeSlicer implements SpriteSlicer {
  int calls = 0;
  SliceSpec? lastSpec;
  int? lastPadding;

  @override
  Future<List<SpriteFrame>> slice(
    Uint8List bytes,
    SliceSpec spec, {
    int cutPadding = 0,
  }) async {
    calls++;
    lastPadding = cutPadding;
    lastSpec = spec;
    final t = spec.frameSizeIn(sampleSheet.width, sampleSheet.height);
    return [
      for (var i = 0; i < spec.frameCount; i++)
        SpriteFrame(
          index: i,
          width: t.width,
          height: t.height,
          pngBytes: tinyPng,
        ),
    ];
  }
}

Future<ProviderContainer> pumpGrid(
  WidgetTester tester, {
  SpriteSheet? sheet,
  GridDetection? detection = _grid4x4,
  SpriteSlicer? slicer,
  SharedPreferences? preferences,
  bool transparent = false,
}) async {
  final container = ProviderContainer(
    overrides: [
      preferencesProvider.overrideWithValue(preferences),
      spriteSheetSourceProvider.overrideWithValue(
        FakeSheetSource(sheet: sheet),
      ),
      sheetPixelsReaderProvider.overrideWithValue(
        (_) async => (
          rgba: Uint8List.fromList([0, 0, 0, if (transparent) 0 else 255]),
          width: 1,
          height: 1,
        ),
      ),
      gridDetectorProvider.overrideWithValue((_) async => detection),
      if (slicer != null) spriteSlicerProvider.overrideWithValue(slicer),
    ],
  );
  // Na janela padrão, de 800 x 600, o botão do rodapé fica fora do alcance
  // do toque.
  await pumpApp(tester, container, size: phoneSize);

  if (sheet != null) {
    await container.read(importControllerProvider.notifier).pick();
    await tester.pumpAndSettle();
  }
  container.read(routerProvider).go(AppRoute.grid.path);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('sem folha, a grade manda importar antes', (tester) async {
    await pumpGrid(tester);

    expect(find.text('Importe uma sprite sheet primeiro'), findsOneWidget);
    expect(find.text('Editar frames'), findsNothing);
  });

  testWidgets('com folha, o auto-ajuste preenche colunas e linhas', (
    tester,
  ) async {
    final container = await pumpGrid(tester, sheet: sampleSheet);

    final grid = container.read(gridControllerProvider).value!;
    expect(grid.spec.columns, 4);
    expect(grid.spec.rows, 4);
    expect(grid.autoFit, isTrue);
    expect(find.text('16 quadros · 74 × 50 px cada'), findsOneWidget);
    // O nome do arquivo não ocupa a tela.
    expect(find.textContaining('.png'), findsNothing);
  });

  testWidgets('mexer no contador desliga o ajuste automático', (tester) async {
    final container = await pumpGrid(tester, sheet: sampleSheet);
    final controller = container.read(gridControllerProvider.notifier);

    controller.setColumns(2);
    await tester.pumpAndSettle();

    final grid = container.read(gridControllerProvider).value!;
    expect(grid.spec.columns, 2);
    expect(grid.autoFit, isFalse);
    expect(find.text('8 quadros · 148 × 50 px cada'), findsOneWidget);
  });

  testWidgets('cada borda mexe só naquele lado', (tester) async {
    final container = await pumpGrid(tester, sheet: sampleSheet);

    await dragSlider(tester, 'Esquerda', 40);

    final spec = container.read(gridControllerProvider).value!.spec;
    expect(spec.insetLeft, greaterThan(0));
    expect(spec.insetRight, 0);
    expect(spec.insetTop, 0);
    expect(spec.insetBottom, 0);
  });

  testWidgets('a borda não desce abaixo de zero', (tester) async {
    final container = await pumpGrid(tester, sheet: sampleSheet);

    await dragSlider(tester, 'Superior', -1000);

    expect(container.read(gridControllerProvider).value!.spec.insetTop, 0);
  });

  testWidgets('"Editar frames" recorta com a grade atual e vai para o editor', (
    tester,
  ) async {
    final slicer = _FakeSlicer();
    final container = await pumpGrid(
      tester,
      sheet: sampleSheet,
      slicer: slicer,
    );

    await tester.ensureVisible(find.text('Editar frames'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar frames'));
    await tester.pumpAndSettle();

    expect(slicer.calls, 1);
    expect(slicer.lastSpec?.columns, 4);
    expect(container.read(framesControllerProvider).value, hasLength(16));
    expect(container.read(routerProvider).state.uri.path, AppRoute.editor.path);
  });

  testWidgets('a seta de avançar recorta e vai para o editor, como o botão', (
    tester,
  ) async {
    final slicer = _FakeSlicer();
    final container = await pumpGrid(
      tester,
      sheet: sampleSheet,
      slicer: slicer,
    );

    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    await tester.pumpAndSettle();

    expect(slicer.calls, 1);
    expect(container.read(framesControllerProvider).value, hasLength(16));
    expect(container.read(routerProvider).state.uri.path, AppRoute.editor.path);
  });

  testWidgets('a cor das linhas muda e fica guardada', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = await pumpGrid(
      tester,
      sheet: sampleSheet,
      preferences: preferences,
    );
    Color color() =>
        tester.widget<GridPreview>(find.byType(GridPreview)).lineColor;
    expect(color(), GridLineColor.white.color);

    // À direita, dentro do mesmo card da prévia.
    final button = find.byType(SfColorButton);
    final card = find.ancestor(of: button, matching: find.byType(SfCard));
    expect(
      tester.getRect(button).right,
      closeTo(tester.getRect(card).right - 15, 1.1),
    );
    expect(
      find.descendant(of: card, matching: find.byType(GridPreview)),
      findsOneWidget,
    );

    for (final (name, expected) in [
      ('Linhas pretas', GridLineColor.black),
      ('Linhas vermelhas', GridLineColor.red),
      ('Linhas brancas', GridLineColor.white),
      ('Linhas pretas', GridLineColor.black),
    ]) {
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(color(), expected.color);
      expect(find.byTooltip(name), findsOneWidget);
    }
    expect(container.read(gridLineColorProvider), GridLineColor.black);

    // Outra abertura do app, com as mesmas preferências.
    final other = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(other.dispose);
    expect(other.read(gridLineColorProvider), GridLineColor.black);
  });

  testWidgets('o fundo muda e fica guardado, em folha transparente', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await pumpGrid(
      tester,
      sheet: sampleSheet,
      preferences: preferences,
      transparent: true,
    );
    Color? background() =>
        tester.widget<GridPreview>(find.byType(GridPreview)).background;
    expect(background(), isNull);
    // O ícone das linhas continua no canto.
    expect(
      tester.getCenter(find.byIcon(LucideIcons.paintBucket)).dx,
      lessThan(tester.getCenter(find.byIcon(LucideIcons.grid3x3)).dx),
    );

    for (final (name, expected) in [
      ('Fundo branco', GridBackground.white),
      ('Fundo preto', GridBackground.black),
      ('Fundo padrão', GridBackground.standard),
      ('Fundo branco', GridBackground.white),
    ]) {
      await tester.tap(find.byIcon(LucideIcons.paintBucket));
      await tester.pumpAndSettle();
      expect(background(), expected.color);
      expect(find.byTooltip(name), findsOneWidget);
    }

    final other = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(other.dispose);
    expect(other.read(gridBackgroundProvider), GridBackground.white);
  });

  testWidgets('folha sem transparência não mostra o ícone de fundo', (
    tester,
  ) async {
    await pumpGrid(tester, sheet: sampleSheet);
    expect(find.byIcon(LucideIcons.paintBucket), findsNothing);
    expect(find.byIcon(LucideIcons.grid3x3), findsOneWidget);
  });

  testWidgets('as duas setas ficam no canto direito, mesmo em tela estreita', (
    tester,
  ) async {
    await pumpGrid(tester, sheet: sampleSheet);

    for (final width in [425.0, 360.0, 320.0]) {
      await tester.binding.setSurfaceSize(Size(width, 871));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'largura $width');

      final idioma = tester.getCenter(find.byIcon(LucideIcons.globe)).dx;
      final back = tester.getCenter(find.byIcon(LucideIcons.chevronLeft)).dx;
      final forward = tester
          .getCenter(find.byIcon(LucideIcons.chevronRight))
          .dx;
      expect(idioma < back && back < forward && forward < width, isTrue);
      expect(
        tester.getTopRight(find.text('SpriteFlow')).dx,
        lessThan(tester.getTopLeft(find.byIcon(LucideIcons.settings)).dx),
      );
    }
  });

  testWidgets('detecção que falha mantém a grade em 1 x 1', (tester) async {
    final container = await pumpGrid(
      tester,
      sheet: sampleSheet,
      detection: null,
    );

    final spec = container.read(gridControllerProvider).value!.spec;
    expect(spec.columns, 1);
    expect(spec.rows, 1);
    expect(find.text('1 quadros · 296 × 200 px cada'), findsOneWidget);
    expect(find.textContaining('Não foi possível detectar'), findsOneWidget);
    // Sem grade detectada, a chave não tem o que ligar.
    await tester.tap(find.byType(SfToggle));
    await tester.pumpAndSettle();
    expect(container.read(gridControllerProvider).value!.autoFit, isFalse);
  });

  testWidgets('margens e espaçamentos detectados vão para a grade', (
    tester,
  ) async {
    const detected = SliceSpec(
      columns: 2,
      rows: 1,
      insetLeft: 90,
      insetRight: 90,
      spacingX: 6,
      spacingY: 2,
    );
    final container = await pumpGrid(
      tester,
      sheet: sampleSheet,
      detection: const GridDetection(
        spec: detected,
        confidence: DetectionConfidence.high,
      ),
    );
    GridState grid() => container.read(gridControllerProvider).value!;

    expect(grid().spec, detected);
    expect(find.text('2 quadros · 55 × 200 px cada'), findsOneWidget);
    // Uma borda maior que 64 cabe no controle dela.
    final sliders = tester.widgetList<Slider>(
      find.byType(Slider, skipOffstage: false),
    );
    expect(sliders.map((s) => s.value), [0, 6, 90, 90, 0, 0]);

    // Um ajuste manual desliga; religar volta para a detectada.
    await dragSlider(tester, 'Superior', 40);
    expect(grid().autoFit, isFalse);
    expect(grid().spec.insetTop, greaterThan(0));

    await tester.ensureVisible(find.byType(SfToggle));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SfToggle));
    await tester.pumpAndSettle();
    expect(grid().autoFit, isTrue);
    expect(grid().spec, detected);
  });

  testWidgets('o controle de espaçamento usa o trilho inteiro', (tester) async {
    final container = await pumpGrid(tester, sheet: sampleSheet);
    final slider = sliderOf('Espaçamento');
    final max = tester.widget<Slider>(slider).max;

    // Do começo ao fim, sem travar no meio.
    await dragSlider(tester, 'Espaçamento', 1000);
    final spec = container.read(gridControllerProvider).value!.spec;
    expect(spec.spacingX, max);
    expect(spec.spacingY, max);
  });

  testWidgets('detecção incerta avisa para conferir a grade', (tester) async {
    await pumpGrid(
      tester,
      sheet: sampleSheet,
      detection: const GridDetection(
        spec: SliceSpec(columns: 4, rows: 4),
        confidence: DetectionConfidence.low,
      ),
    );

    expect(find.textContaining('Detecção incerta'), findsOneWidget);
    await dragSlider(tester, 'Superior', 40);
    expect(find.textContaining('Detecção incerta'), findsNothing);
  });

  testWidgets('a chave de recorte por sprite só aparece quando faz diferença', (
    tester,
  ) async {
    await pumpGrid(tester, sheet: sampleSheet);
    expect(find.text('Recorte por sprite'), findsNothing);
  });

  testWidgets('o recorte por sprite vem ligado e a chave desliga', (
    tester,
  ) async {
    final slicer = _FakeSlicer();
    final container = await pumpGrid(
      tester,
      sheet: sampleSheet,
      detection: _overflowing,
      slicer: slicer,
    );
    final frames = container.read(framesControllerProvider.notifier);

    for (final width in [425.0, 320.0]) {
      await tester.binding.setSurfaceSize(Size(width, 871));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'largura $width');
    }
    expect(find.text('Recorte por sprite'), findsOneWidget);
    // A explicação só aparece ao tocar na interrogação.
    expect(find.textContaining('Cada quadro fica'), findsNothing);
    await tester.tap(find.byType(SfHelpIcon));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cada quadro fica'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle(const Duration(seconds: 7));
    await frames.slice();
    expect(slicer.lastPadding, 5);

    await tester.tap(find.byType(SfToggle).last);
    await tester.pumpAndSettle();
    await frames.slice();
    expect(slicer.lastPadding, 0);
    // Voltar ao editor com a mesma grade mantém os quadros e as edições.
    final before = container.read(framesControllerProvider).value;
    final calls = slicer.calls;
    expect(await frames.slice(), isTrue);
    expect(slicer.calls, calls);
    expect(container.read(framesControllerProvider).value, same(before));
    // Não mexe na grade, então o ajuste automático continua ligado.
    expect(container.read(gridControllerProvider).value!.autoFit, isTrue);
  });

  testWidgets('trocar de folha descarta os quadros recortados', (tester) async {
    final slicer = _FakeSlicer();
    final container = await pumpGrid(
      tester,
      sheet: sampleSheet,
      slicer: slicer,
    );

    await tester.ensureVisible(find.text('Editar frames'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar frames'));
    await tester.pumpAndSettle();
    expect(container.read(framesControllerProvider).value, hasLength(16));

    await container.read(importControllerProvider.notifier).pick();
    await tester.pumpAndSettle();

    // O Riverpod segura o valor anterior enquanto o `build` assíncrono roda,
    // então esperamos o novo resultado em vez de olhar o estado intermediário.
    expect(await container.read(framesControllerProvider.future), isEmpty);
  });
}
