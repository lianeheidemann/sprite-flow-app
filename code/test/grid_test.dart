import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/app.dart';
import 'package:spriteflow/core/router/app_router.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_slicer.dart';
import 'package:spriteflow/features/grid/presentation/frames_controller.dart';
import 'package:spriteflow/features/grid/presentation/grid_controller.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet_source.dart';
import 'package:spriteflow/features/import/presentation/import_controller.dart';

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

  @override
  Future<List<SpriteFrame>> slice(Uint8List bytes, SliceSpec spec) async {
    chamadas++;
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
  GridGuess? chute = (columns: 4, rows: 4),
  SpriteSlicer? slicer,
}) async {
  final container = ProviderContainer(
    overrides: [
      spriteSheetSourceProvider.overrideWithValue(_FonteFixa(folha)),
      sheetPixelsReaderProvider.overrideWithValue(
        (_) async => (rgba: Uint8List(4), width: 1, height: 1),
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

  testWidgets('os +/- da borda mexem só naquele lado', (tester) async {
    final container = await pumpGrade(tester, folha: folhaExemplo);

    await tester.tap(find.byTooltip('Aumentar Esquerda'));
    await tester.pumpAndSettle();

    final spec = container.read(gridControllerProvider).value!.spec;
    expect(spec.insetLeft, 1);
    expect(spec.insetRight, 0);
    expect(spec.insetTop, 0);
    expect(spec.insetBottom, 0);
  });

  testWidgets('a borda não desce abaixo de zero', (tester) async {
    final container = await pumpGrade(tester, folha: folhaExemplo);

    await tester.tap(find.byTooltip('Diminuir Superior'));
    await tester.pumpAndSettle();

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

  testWidgets('as duas setas ficam no canto direito, mesmo em tela estreita', (
    tester,
  ) async {
    await pumpGrade(tester, folha: folhaExemplo);

    for (final largura in [425.0, 360.0, 320.0]) {
      await tester.binding.setSurfaceSize(Size(largura, 871));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'largura $largura');

      final tema = tester.getCenter(find.byIcon(LucideIcons.sun)).dx;
      final voltar = tester.getCenter(find.byIcon(LucideIcons.chevronLeft)).dx;
      final ir = tester.getCenter(find.byIcon(LucideIcons.chevronRight)).dx;
      expect(tema < voltar && voltar < ir && ir < largura, isTrue);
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
