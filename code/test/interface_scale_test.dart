import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spriteflow/app/app.dart';
import 'package:spriteflow/app/app_router.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/preferences/saved_choice.dart';
import 'package:spriteflow/core/theme/interface_scale.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';
import 'package:spriteflow/features/export/presentation/controllers/export_controller.dart';
import 'package:spriteflow/features/grid/presentation/controllers/frames_controller.dart';

import 'helpers/editor_frames.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  AppRoute route = AppRoute.settings,
  Size size = const Size(425, 871),
  SharedPreferences? preferences,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final container = ProviderContainer(
    overrides: [
      preferencesProvider.overrideWithValue(preferences),
      framesControllerProvider.overrideWith(() => FixedFrames(fakeFrames(16))),
      animationExporterProvider.overrideWithValue((_) async => Uint8List(1)),
    ],
  );
  addTearDown(container.dispose);
  await container.read(framesControllerProvider.future);
  container.read(routerProvider).go(route.path);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SpriteFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('a barra muda tudo ao soltar, e só ao soltar', (tester) async {
    final container = await _pump(tester);
    final title = find.text('Tamanho da interface');
    final before = tester.getRect(title);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Slider)),
    );
    await gesture.moveBy(const Offset(-40, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('50'), findsOneWidget);
    expect(tester.getRect(title), before);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(container.read(interfaceScaleProvider), 0.5);
    expect(tester.getRect(title).height, closeTo(before.height / 2, 0.6));

    // O toque continua acertando os controles na escala nova.
    final slider = tester.getRect(find.byType(Slider));
    await tester.tapAt(slider.centerRight - const Offset(2, 0));
    await tester.pumpAndSettle();
    expect(container.read(interfaceScaleProvider), 1.2);
  });

  testWidgets('o campo aceita um valor e o corrige', (tester) async {
    final container = await _pump(tester);
    for (final (typed, scale, shown) in [
      ('70', 0.7, '70'),
      ('83', 0.85, '85'),
      ('999', 1.2, '120'),
      ('1', 0.5, '50'),
      ('', 0.5, '50'),
    ]) {
      await tester.enterText(find.byType(TextField), typed);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(container.read(interfaceScaleProvider), scale);
      expect(find.text(shown), findsOneWidget);
    }
  });

  testWidgets('o tamanho escolhido continua ao abrir de novo', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final first = await _pump(tester, preferences: preferences);
    first.read(interfaceScaleProvider.notifier).set(0.7);
    await tester.pumpAndSettle();

    final second = ProviderContainer(
      overrides: [
        preferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
      ],
    );
    addTearDown(second.dispose);
    expect(second.read(interfaceScaleProvider), 0.7);
  });

  testWidgets('margens do sistema e teclado acompanham a escala', (
    tester,
  ) async {
    late MediaQueryData media;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(400, 800),
          padding: EdgeInsets.only(top: 30),
          viewInsets: EdgeInsets.only(bottom: 300),
        ),
        child: InterfaceScale(
          scale: 0.5,
          child: Builder(
            builder: (context) {
              media = MediaQuery.of(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(media.size, const Size(800, 1600));
    expect(media.padding.top, 60);
    expect(media.viewInsets.bottom, 600);
  });

  for (final width in [320.0, 360.0, 425.0]) {
    for (final scale in [0.5, 1.2]) {
      testWidgets('nenhuma tela é cortada em $width a $scale', (tester) async {
        final container = await _pump(tester, size: Size(width, 700));
        container.read(interfaceScaleProvider.notifier).set(scale);
        // Com repetição, a animação da prévia nunca termina.
        container.read(editorControllerProvider.notifier).toggleLoop();
        for (final route in AppRoute.values) {
          container.read(routerProvider).go(route.path);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: route.path);
        }
      });
    }
  }
}
