import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spriteflow/app/app.dart';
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
import 'package:spriteflow/features/import/domain/sprite_sheet_source.dart';
import 'package:spriteflow/features/import/presentation/controllers/import_controller.dart';

final pngMinimo = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
  '+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

final folhaExemplo = SpriteSheet(
  name: 'sprite_sheet.png',
  bytes: pngMinimo,
  width: 296,
  height: 200,
);

const _grade4x4 = GridDetection(
  spec: SliceSpec(columns: 4, rows: 4),
  confidence: DetectionConfidence.high,
);

/// Um sprite na primeira célula (74 x 50) que passa 5 px para a direita.
const _comInvasao = GridDetection(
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

Finder controleDe(String rotulo) => find.descendant(
  of: find.ancestor(of: find.text(rotulo), matching: find.byType(SfSliderRow)),
  matching: find.byType(Slider),
);

/// Arrasta o controle deslizante de [rotulo], a partir de onde ele está.
Future<void> arrastar(WidgetTester tester, String rotulo, double dx) async {
  final controle = controleDe(rotulo);
  await tester.ensureVisible(controle);
  await tester.pumpAndSettle();
  // Aos poucos, como um dedo: a tela se redesenha entre um movimento e outro.
  await tester.timedDrag(
    controle,
    Offset(dx, 0),
    const Duration(milliseconds: 300),
  );
  await tester.pumpAndSettle();
}

class _FonteFixa implements SpriteSheetSource {
  const _FonteFixa(this.folha);
  final SpriteSheet? folha;

  @override
  Future<SpriteSheet?> pick() async => folha;
}

/// Dublê do recorte: devolve um quadro por célula, com o tamanho que a
/// [SliceSpec] calcula.
class _SlicerFalso implements SpriteSlicer {
  int chamadas = 0;
  SliceSpec? ultimaSpec;
  int? ultimaFolga;

  @override
  Future<List<SpriteFrame>> slice(
    Uint8List bytes,
    SliceSpec spec, {
    int cutPadding = 0,
  }) async {
    chamadas++;
    ultimaFolga = cutPadding;
    ultimaSpec = spec;
    final t = spec.frameSizeIn(folhaExemplo.width, folhaExemplo.height);
    return [
      for (var i = 0; i < spec.frameCount; i++)
        SpriteFrame(
          index: i,
          width: t.width,
          height: t.height,
          pngBytes: pngMinimo,
        ),
    ];
  }
}

Future<ProviderContainer> pumpGrade(
  WidgetTester tester, {
  SpriteSheet? folha,
  GridDetection? chute = _grade4x4,
  SpriteSlicer? slicer,
  SharedPreferences? preferencias,
  bool transparente = false,
}) async {
  final container = ProviderContainer(
    overrides: [
      preferencesProvider.overrideWithValue(preferencias),
      spriteSheetSourceProvider.overrideWithValue(_FonteFixa(folha)),
      sheetPixelsReaderProvider.overrideWithValue(
        (_) async => (
          rgba: Uint8List.fromList([0, 0, 0, if (transparente) 0 else 255]),
          width: 1,
          height: 1,
        ),
      ),
      gridDetectorProvider.overrideWithValue((_) async => chute),
      if (slicer != null) spriteSlicerProvider.overrideWithValue(slicer),
    ],
  );
  addTearDown(container.dispose);

  // A tela da grade é alta; na janela padrão de 800x600 o botão do rodapé
  // fica fora do alcance do toque.
  await tester.binding.setSurfaceSize(const Size(425, 871));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SpriteFlowApp(),
    ),
  );
  await tester.pumpAndSettle();

  if (folha != null) {
    await container.read(importControllerProvider.notifier).pick();
    await tester.pumpAndSettle();
  }
  container.read(routerProvider).go(AppRoute.grid.path);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('sem folha, a grade manda importar antes', (tester) async {
    await pumpGrade(tester);

    expect(find.text('Importe uma sprite sheet primeiro'), findsOneWidget);
    expect(find.text('Editar frames'), findsNothing);
  });

  testWidgets('com folha, o auto-ajuste preenche colunas e linhas', (
    tester,
  ) async {
    final container = await pumpGrade(tester, folha: folhaExemplo);

    final grade = container.read(gridControllerProvider).value!;
    expect(grade.spec.columns, 4);
    expect(grade.spec.rows, 4);
    expect(grade.autoFit, isTrue);
    expect(find.text('16 quadros · 74 × 50 px cada'), findsOneWidget);
    // O nome do arquivo não ocupa a tela.
    expect(find.textContaining('.png'), findsNothing);
  });

  testWidgets('mexer no contador desliga o ajuste automático', (tester) async {
    final container = await pumpGrade(tester, folha: folhaExemplo);
    final controller = container.read(gridControllerProvider.notifier);

    controller.setColumns(2);
    await tester.pumpAndSettle();

    final grade = container.read(gridControllerProvider).value!;
    expect(grade.spec.columns, 2);
    expect(grade.autoFit, isFalse);
    expect(find.text('8 quadros · 148 × 50 px cada'), findsOneWidget);
  });

  testWidgets('cada borda mexe só naquele lado', (tester) async {
    final container = await pumpGrade(tester, folha: folhaExemplo);

    await arrastar(tester, 'Esquerda', 40);

    final spec = container.read(gridControllerProvider).value!.spec;
    expect(spec.insetLeft, greaterThan(0));
    expect(spec.insetRight, 0);
    expect(spec.insetTop, 0);
    expect(spec.insetBottom, 0);
  });

  testWidgets('a borda não desce abaixo de zero', (tester) async {
    final container = await pumpGrade(tester, folha: folhaExemplo);

    await arrastar(tester, 'Superior', -1000);

    expect(container.read(gridControllerProvider).value!.spec.insetTop, 0);
  });

  testWidgets('"Editar frames" recorta com a grade atual e vai para o editor', (
    tester,
  ) async {
    final slicer = _SlicerFalso();
    final container = await pumpGrade(
      tester,
      folha: folhaExemplo,
      slicer: slicer,
    );

    await tester.ensureVisible(find.text('Editar frames'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar frames'));
    await tester.pumpAndSettle();

    expect(slicer.chamadas, 1);
    expect(slicer.ultimaSpec?.columns, 4);
    expect(container.read(framesControllerProvider).value, hasLength(16));
    expect(container.read(routerProvider).state.uri.path, AppRoute.editor.path);
  });

  testWidgets('a seta de avançar recorta e vai para o editor, como o botão', (
    tester,
  ) async {
    final slicer = _SlicerFalso();
    final container = await pumpGrade(
      tester,
      folha: folhaExemplo,
      slicer: slicer,
    );

    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    await tester.pumpAndSettle();

    expect(slicer.chamadas, 1);
    expect(container.read(framesControllerProvider).value, hasLength(16));
    expect(container.read(routerProvider).state.uri.path, AppRoute.editor.path);
  });

  testWidgets('a cor das linhas muda e fica guardada', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferencias = await SharedPreferences.getInstance();
    final container = await pumpGrade(
      tester,
      folha: folhaExemplo,
      preferencias: preferencias,
    );
    Color cor() =>
        tester.widget<GridPreview>(find.byType(GridPreview)).lineColor;
    expect(cor(), GridLineColor.white.color);

    // À direita, dentro do mesmo card da prévia.
    final botao = find.byType(SfColorButton);
    final card = find.ancestor(of: botao, matching: find.byType(SfCard));
    expect(
      tester.getRect(botao).right,
      closeTo(tester.getRect(card).right - 15, 1.1),
    );
    expect(
      find.descendant(of: card, matching: find.byType(GridPreview)),
      findsOneWidget,
    );

    for (final (nome, esperada) in [
      ('Linhas pretas', GridLineColor.black),
      ('Linhas vermelhas', GridLineColor.red),
      ('Linhas brancas', GridLineColor.white),
      ('Linhas pretas', GridLineColor.black),
    ]) {
      await tester.tap(botao);
      await tester.pumpAndSettle();
      expect(cor(), esperada.color);
      expect(find.byTooltip(nome), findsOneWidget);
    }
    expect(container.read(gridLineColorProvider), GridLineColor.black);

    // Outra abertura do app, com as mesmas preferências.
    final outra = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(preferencias)],
    );
    addTearDown(outra.dispose);
    expect(outra.read(gridLineColorProvider), GridLineColor.black);
  });

  testWidgets('o fundo muda e fica guardado, em folha transparente', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferencias = await SharedPreferences.getInstance();
    await pumpGrade(
      tester,
      folha: folhaExemplo,
      preferencias: preferencias,
      transparente: true,
    );
    Color? fundo() =>
        tester.widget<GridPreview>(find.byType(GridPreview)).background;
    expect(fundo(), isNull);
    // O ícone das linhas continua no canto.
    expect(
      tester.getCenter(find.byIcon(LucideIcons.paintBucket)).dx,
      lessThan(tester.getCenter(find.byIcon(LucideIcons.grid3x3)).dx),
    );

    for (final (nome, esperado) in [
      ('Fundo branco', GridBackground.white),
      ('Fundo preto', GridBackground.black),
      ('Fundo padrão', GridBackground.standard),
      ('Fundo branco', GridBackground.white),
    ]) {
      await tester.tap(find.byIcon(LucideIcons.paintBucket));
      await tester.pumpAndSettle();
      expect(fundo(), esperado.color);
      expect(find.byTooltip(nome), findsOneWidget);
    }

    final outra = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(preferencias)],
    );
    addTearDown(outra.dispose);
    expect(outra.read(gridBackgroundProvider), GridBackground.white);
  });

  testWidgets('folha sem transparência não mostra o ícone de fundo', (
    tester,
  ) async {
    await pumpGrade(tester, folha: folhaExemplo);
    expect(find.byIcon(LucideIcons.paintBucket), findsNothing);
    expect(find.byIcon(LucideIcons.grid3x3), findsOneWidget);
  });

  testWidgets('as duas setas ficam no canto direito, mesmo em tela estreita', (
    tester,
  ) async {
    await pumpGrade(tester, folha: folhaExemplo);

    for (final largura in [425.0, 360.0, 320.0]) {
      await tester.binding.setSurfaceSize(Size(largura, 871));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'largura $largura');

      final idioma = tester.getCenter(find.byIcon(LucideIcons.globe)).dx;
      final voltar = tester.getCenter(find.byIcon(LucideIcons.chevronLeft)).dx;
      final ir = tester.getCenter(find.byIcon(LucideIcons.chevronRight)).dx;
      expect(idioma < voltar && voltar < ir && ir < largura, isTrue);
      expect(
        tester.getTopRight(find.text('SpriteFlow')).dx,
        lessThan(tester.getTopLeft(find.byIcon(LucideIcons.settings)).dx),
      );
    }
  });

  testWidgets('detecção que falha mantém a grade em 1 x 1', (tester) async {
    final container = await pumpGrade(tester, folha: folhaExemplo, chute: null);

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
    const detectada = SliceSpec(
      columns: 2,
      rows: 1,
      insetLeft: 90,
      insetRight: 90,
      spacingX: 6,
      spacingY: 2,
    );
    final container = await pumpGrade(
      tester,
      folha: folhaExemplo,
      chute: const GridDetection(
        spec: detectada,
        confidence: DetectionConfidence.high,
      ),
    );
    GridState grade() => container.read(gridControllerProvider).value!;

    expect(grade().spec, detectada);
    expect(find.text('2 quadros · 55 × 200 px cada'), findsOneWidget);
    // Uma borda maior que 64 cabe no controle dela.
    final sliders = tester.widgetList<Slider>(
      find.byType(Slider, skipOffstage: false),
    );
    expect(sliders.map((s) => s.value), [0, 6, 90, 90, 0, 0]);

    // Um ajuste manual desliga; religar volta para a detectada.
    await arrastar(tester, 'Superior', 40);
    expect(grade().autoFit, isFalse);
    expect(grade().spec.insetTop, greaterThan(0));

    await tester.ensureVisible(find.byType(SfToggle));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SfToggle));
    await tester.pumpAndSettle();
    expect(grade().autoFit, isTrue);
    expect(grade().spec, detectada);
  });

  testWidgets('o controle de espaçamento usa o trilho inteiro', (tester) async {
    final container = await pumpGrade(tester, folha: folhaExemplo);
    final controle = controleDe('Espaçamento');
    final maximo = tester.widget<Slider>(controle).max;

    // Do começo ao fim, sem travar no meio.
    await arrastar(tester, 'Espaçamento', 1000);
    final spec = container.read(gridControllerProvider).value!.spec;
    expect(spec.spacingX, maximo);
    expect(spec.spacingY, maximo);
  });

  testWidgets('detecção incerta avisa para conferir a grade', (tester) async {
    await pumpGrade(
      tester,
      folha: folhaExemplo,
      chute: const GridDetection(
        spec: SliceSpec(columns: 4, rows: 4),
        confidence: DetectionConfidence.low,
      ),
    );

    expect(find.textContaining('Detecção incerta'), findsOneWidget);
    await arrastar(tester, 'Superior', 40);
    expect(find.textContaining('Detecção incerta'), findsNothing);
  });

  testWidgets('a chave de recorte por sprite só aparece quando faz diferença', (
    tester,
  ) async {
    await pumpGrade(tester, folha: folhaExemplo);
    expect(find.text('Recorte por sprite'), findsNothing);
  });

  testWidgets('o recorte por sprite vem ligado e a chave desliga', (
    tester,
  ) async {
    final slicer = _SlicerFalso();
    final container = await pumpGrade(
      tester,
      folha: folhaExemplo,
      chute: _comInvasao,
      slicer: slicer,
    );
    final quadros = container.read(framesControllerProvider.notifier);

    for (final largura in [425.0, 320.0]) {
      await tester.binding.setSurfaceSize(Size(largura, 871));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'largura $largura');
    }
    expect(find.text('Recorte por sprite'), findsOneWidget);
    // A explicação só aparece ao tocar na interrogação.
    expect(find.textContaining('Cada quadro fica'), findsNothing);
    await tester.tap(find.byType(SfHelpIcon));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cada quadro fica'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle(const Duration(seconds: 7));
    await quadros.slice();
    expect(slicer.ultimaFolga, 5);

    await tester.tap(find.byType(SfToggle).last);
    await tester.pumpAndSettle();
    await quadros.slice();
    expect(slicer.ultimaFolga, 0);
    // Voltar ao editor com a mesma grade mantém os quadros e as edições.
    final antes = container.read(framesControllerProvider).value;
    final chamadas = slicer.chamadas;
    expect(await quadros.slice(), isTrue);
    expect(slicer.chamadas, chamadas);
    expect(container.read(framesControllerProvider).value, same(antes));
    // Não mexe na grade, então o ajuste automático continua ligado.
    expect(container.read(gridControllerProvider).value!.autoFit, isTrue);
  });

  testWidgets('trocar de folha descarta os quadros recortados', (tester) async {
    final slicer = _SlicerFalso();
    final container = await pumpGrade(
      tester,
      folha: folhaExemplo,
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
