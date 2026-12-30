import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/app/app_router.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/interface_scale.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_controller.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/presentation/controllers/import_controller.dart';
import 'package:spriteflow/features/import/presentation/widgets/crop_view.dart';

import '../../../helpers/pump_app.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  AppRoute route = AppRoute.import,
  Size size = phoneSize,
  SheetCropper? cropper,
}) async {
  var detections = 0;
  final container = ProviderContainer(
    overrides: [
      spriteSheetSourceProvider.overrideWithValue(
        FakeSheetSource(sheet: sampleSheet),
      ),
      sheetCropperProvider.overrideWithValue(
        cropper ?? (_, _) async => tinyPng,
      ),
      sheetPixelsReaderProvider.overrideWithValue(
        (_) async => (rgba: Uint8List(4), width: 1, height: 1),
      ),
      // Uma coluna a mais a cada leitura, para dar para ver quando ela refaz.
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
  return container;
}

/// Onde a imagem está na tela.
Rect _image(WidgetTester tester) => tester.getRect(
  find.descendant(of: find.byType(CropView), matching: find.byType(Image)),
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Recortar imagem'));
  await tester.pumpAndSettle();
}

/// Tira a metade esquerda, arrastando a borda.
Future<void> _dropLeftHalf(WidgetTester tester) async {
  final image = _image(tester);
  await tester.dragFrom(image.centerLeft, Offset(image.width / 2, 0));
  await tester.pumpAndSettle();
}

void main() {
  for (final route in [AppRoute.import, AppRoute.grid]) {
    testWidgets('em ${route.name}, o ícone recorta e volta para a tela', (
      tester,
    ) async {
      (Uint8List, PixelRect)? asked;
      final container = await _pump(
        tester,
        route: route,
        cropper: (bytes, area) async {
          asked = (bytes, area);
          return tinyPng;
        },
      );
      await _open(tester);
      expect(find.text('296 × 200 px'), findsOneWidget);

      await _dropLeftHalf(tester);
      expect(find.text('148 × 200 px'), findsOneWidget);
      await tester.tap(find.text('Recortar'));
      await tester.pumpAndSettle();

      expect(asked, (
        sampleSheet.bytes,
        (left: 148, top: 0, width: 148, height: 200),
      ));
      expect(find.byType(CropView), findsNothing);
      expect(pathOf(container), route.path);
      final sheet = container.read(importControllerProvider).value!;
      expect((sheet.width, sheet.height), (148, 200));
      expect(sheet.name, sampleSheet.name);
      expect(sheet.uncropped, sampleSheet);
    });
  }

  testWidgets('recortar na grade procura a grade de novo', (tester) async {
    final container = await _pump(tester, route: AppRoute.grid);
    expect(container.read(gridControllerProvider).value!.spec.columns, 1);
    await _open(tester);
    await _dropLeftHalf(tester);
    await tester.tap(find.text('Recortar'));
    await tester.pumpAndSettle();
    expect(container.read(gridControllerProvider).value!.spec.columns, 2);
    expect(find.text('2 quadros · 74 × 200 px cada'), findsOneWidget);

    // Sem mudar o recorte, a grade fica como estava.
    await _open(tester);
    await tester.tap(find.text('Recortar'));
    await tester.pumpAndSettle();
    expect(container.read(gridControllerProvider).value!.spec.columns, 2);
  });

  testWidgets('abrir de novo mostra o original, e dá para desfazer', (
    tester,
  ) async {
    final container = await _pump(tester);
    await _open(tester);
    await _dropLeftHalf(tester);
    await tester.tap(find.text('Recortar'));
    await tester.pumpAndSettle();

    await _open(tester);
    expect(find.text('148 × 200 px'), findsOneWidget);
    // A imagem continua inteira, com a proporção da original.
    expect(_image(tester).size.aspectRatio, closeTo(296 / 200, 0.01));

    await tester.tap(find.byTooltip('Imagem inteira'));
    await tester.pumpAndSettle();
    expect(find.text('296 × 200 px'), findsOneWidget);
    await tester.tap(find.text('Recortar'));
    await tester.pumpAndSettle();
    expect(container.read(importControllerProvider).value, sampleSheet);
  });

  testWidgets('voltar não recorta', (tester) async {
    final container = await _pump(tester);
    await _open(tester);
    await _dropLeftHalf(tester);
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(pathOf(container), AppRoute.import.path);
    expect(container.read(importControllerProvider).value, sampleSheet);
  });

  testWidgets('os cantos mudam os dois lados; o meio move a área', (
    tester,
  ) async {
    (int, int, int, int)? asked;
    await _pump(
      tester,
      cropper: (_, area) async {
        asked = (area.left, area.top, area.width, area.height);
        return tinyPng;
      },
    );
    await _open(tester);
    final image = _image(tester);
    final (w, h) = (image.width, image.height);
    await tester.dragFrom(image.bottomRight, Offset(-w / 2, -h / 2));
    await tester.pumpAndSettle();
    expect(find.text('148 × 100 px'), findsOneWidget);

    // Além do fim da imagem, a área para na borda, do mesmo tamanho.
    await tester.dragFrom(
      image.topLeft + Offset(w / 4, h / 4),
      Offset(w / 4, h * 2),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recortar'));
    await tester.pumpAndSettle();
    expect(asked, (74, 100, 148, 100));
  });

  testWidgets('se o recorte falha, avisa e continua na tela', (tester) async {
    final container = await _pump(
      tester,
      cropper: (_, _) async => throw StateError('sem memória'),
    );
    await _open(tester);
    await _dropLeftHalf(tester);
    await tester.tap(find.text('Recortar'));
    await tester.pumpAndSettle();
    expect(find.text('Não foi possível recortar'), findsOneWidget);
    expect(find.byType(CropView), findsOneWidget);
    expect(container.read(importControllerProvider).value, sampleSheet);
  });

  for (final width in [320.0, 360.0, 425.0]) {
    testWidgets('nada é cortado em $width', (tester) async {
      final container = await _pump(tester, size: Size(width, 640));
      if (width == 320) {
        container.read(interfaceScaleProvider.notifier).set(1.2);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      await _open(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Recortar').hitTestable(), findsOneWidget);
      expect(_image(tester).width, greaterThan(AppDimens.cropHandleReach));
    });
  }

  test('um recorte de um recorte continua ligado à folha importada', () {
    const area = (left: 10, top: 10, width: 50, height: 50);
    final once = SpriteSheet.cropped(sampleSheet, area: area, bytes: tinyPng);
    final twice = SpriteSheet.cropped(once, area: area, bytes: tinyPng);
    expect(twice.uncropped, same(sampleSheet));
    expect(twice, once);
    expect(once == sampleSheet, isFalse);
  });
}
