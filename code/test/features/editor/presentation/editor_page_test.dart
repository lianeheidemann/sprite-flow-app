import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/interface_scale.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_strip.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_tile.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_view.dart';
import 'package:spriteflow/features/editor/presentation/widgets/playback_card.dart';
import 'package:spriteflow/features/grid/presentation/controllers/frames_controller.dart';

import '../../../helpers/editor_frames.dart';
import '../../../helpers/pump_app.dart';

Future<ProviderContainer> pumpEditor(
  WidgetTester tester, {
  int frames = 16,
  Size size = phoneSize,
}) async {
  final container = editorContainer(frames: frames);
  await container.read(framesControllerProvider.future);
  await pumpApp(tester, container, size: size, route: AppRoute.editor);
  return container;
}

void main() {
  EditorState read(ProviderContainer c) => c.read(editorControllerProvider);

  /// O quadro que está na tela, pela legenda da prévia.
  Finder caption(int number, int count) => find.text('$number / $count');

  testWidgets(
    'abaixo da reprodução, a pílula à esquerda e as opções à direita',
    (tester) async {
      await pumpEditor(tester);
      final text = tester.getRect(caption(1, 16));
      final play = tester.getRect(find.byIcon(LucideIcons.play));
      final scrub = tester.getRect(find.byType(SfScrubBar));
      final pill = tester.getRect(
        find.ancestor(of: find.text('Quadro 1'), matching: find.byType(SfPill)),
      );
      expect(pill.top, greaterThan(text.bottom));
      expect(pill.left, closeTo(text.left, 0.5));
      for (final icon in [
        LucideIcons.moon,
        LucideIcons.square,
        LucideIcons.repeat,
        LucideIcons.gauge,
      ]) {
        final rect = tester.getRect(find.byIcon(icon));
        expect(rect.left, greaterThan(play.right));
        expect(rect.center.dy, closeTo(pill.center.dy, 1));
      }
      // O `Icon` ocupa a área de toque; o desenho fica no centro dela.
      final gauge = tester.getRect(find.byIcon(LucideIcons.gauge));
      expect(
        gauge.center.dx + AppDimens.toggleIconSize / 2,
        closeTo(scrub.right, 0.5),
      );
      // A reprodução continua no centro.
      expect(play.center.dx, closeTo(phoneSize.width / 2, 0.5));
    },
  );

  testWidgets('mover altera só o quadro selecionado', (tester) async {
    final container = await pumpEditor(tester);
    await tester.tap(find.bySemanticsLabel('Quadro 4'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(SfGlyphs.plus).first);
    await tester.pumpAndSettle();

    final frames = read(container).frames;
    expect(frames[3].x, 1);
    expect(find.text('1 px'), findsOneWidget);
    expect(
      [
        for (final f in frames)
          if (f.isEdited) f.id,
      ],
      [frames[3].id],
    );
    // A pílula diz qual quadro muda.
    expect(find.widgetWithText(SfPill, 'Quadro 4'), findsOneWidget);
  });

  testWidgets('arrastar a imagem move o quadro na escala da tela', (
    tester,
  ) async {
    final container = await pumpEditor(tester);
    final stage = find
        .descendant(
          of: find.byType(PlaybackCard),
          matching: find.byType(FrameView),
        )
        .first;
    // 60 x 40 em 165 de altura.
    final scale = tester.getSize(stage).height / 40;

    await tester.timedDrag(
      stage,
      Offset(10 * scale, -5 * scale),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    final frame = read(container).frames[0];
    // O início do gesto pode comer um pixel.
    expect(frame.x, closeTo(10, 1));
    expect(frame.y, closeTo(-5, 1));
    expect(read(container).frames.skip(1).any((f) => f.isEdited), isFalse);
  });

  testWidgets('o botão de desfazer ajustes limpa só o quadro selecionado', (
    tester,
  ) async {
    final container = await pumpEditor(tester);
    final controller = container.read(editorControllerProvider.notifier)
      ..setPosition(x: 5)
      ..setTrim(top: 3)
      ..select(1)
      ..setPosition(y: 2);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Desfazer ajustes do quadro'));
    await tester.pumpAndSettle();
    expect(read(container).frames[1].isEdited, isFalse);
    expect(read(container).frames[0].isEdited, isTrue);
    controller.select(0);
  });

  for (final width in [320.0, 425.0]) {
    testWidgets('as opções de alinhar ficam no centro, em $width', (
      tester,
    ) async {
      await pumpEditor(tester, size: Size(width, 871));
      await tester.tap(find.text('Alinhar'));
      await tester.pumpAndSettle();
      final middle = tester.getCenter(find.byType(SfBottomPanel)).dx;
      for (final option in [
        'Centralizar na horizontal',
        'Centralizar na vertical',
      ]) {
        expect(
          tester.getCenter(find.byTooltip(option)).dx,
          closeTo(middle, 0.5),
          reason: option,
        );
      }
    });
  }

  testWidgets('alinhar vale para todos ou só para o selecionado', (
    tester,
  ) async {
    final container = await pumpEditor(tester, frames: 3);
    await tester.tap(find.text('Alinhar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Alinhar à direita'));
    await tester.pumpAndSettle();
    expect([for (final f in read(container).frames) f.x], [45, 45, 45]);

    await tester.tap(find.text('Todos'));
    await tester.pumpAndSettle();
    expect(find.text('Todos'), findsNothing);
    await tester.tap(find.byTooltip('Alinhar ao topo'));
    await tester.pumpAndSettle();
    expect([for (final f in read(container).frames) f.y], [-5, 0, 0]);
  });

  testWidgets('duplicar, reordenar, excluir e desfazer', (tester) async {
    final container = await pumpEditor(tester, frames: 3);
    List<int> ids() => [for (final f in read(container).frames) f.id];
    final [a, b, c] = ids();

    await tester.tap(find.byTooltip('Mover para a frente'));
    await tester.pumpAndSettle();
    expect(ids(), [b, a, c]);
    expect(read(container).selectedIndex, 1);

    await tester.tap(find.byTooltip('Duplicar quadro'));
    await tester.pumpAndSettle();
    expect(ids().toSet(), hasLength(4));
    expect(read(container).selectedIndex, 2);

    await tester.tap(find.byTooltip('Excluir quadro'));
    await tester.pumpAndSettle();
    expect(ids(), [b, a, c]);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(ids(), hasLength(4));
    expect(read(container).selectedIndex, 2);
  });

  testWidgets('segurar um quadro abre duplicar e deletar', (tester) async {
    final container = await pumpEditor(tester, frames: 3);
    List<int> ids() => [for (final f in read(container).frames) f.id];
    final [a, b, c] = ids();
    Future<void> hold(int number) async {
      await tester.longPress(find.bySemanticsLabel('Quadro $number').first);
      await tester.pumpAndSettle();
    }

    await hold(2);
    expect(read(container).selectedIndex, 1);
    await tester.tap(find.text('Duplicar'));
    await tester.pumpAndSettle();
    expect(ids(), [a, b, isNot(anyOf(a, b, c)), c]);
    expect(read(container).selectedIndex, 2);

    await hold(1);
    await tester.tap(find.text('Deletar'));
    await tester.pumpAndSettle();
    expect(ids(), hasLength(3));
    expect(ids().first, b);
    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(ids().first, a);

    // Um toque fora fecha sem mudar nada.
    await hold(4);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Deletar'), findsNothing);
    expect(ids(), hasLength(4));
  });

  for (final (width, scale) in [(320.0, 1.2), (360.0, 1.0), (425.0, 1.0)]) {
    testWidgets('o menu do quadro cabe em $width', (tester) async {
      final container = await pumpEditor(tester, size: Size(width, 850));
      container.read(interfaceScaleProvider.notifier).set(scale);
      await tester.pumpAndSettle();
      final tile = find.byType(FrameTile).hitTestable().last;
      final number = tester.widget<FrameTile>(tile).number;
      await tester.longPress(tile);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(read(container).selectedIndex, number - 1);
      for (final label in ['Duplicar', 'Deletar']) {
        final rect = tester.getRect(find.text(label).hitTestable());
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(width));
      }
    });
  }

  testWidgets('o aviso fica acima dos botões do Android', (tester) async {
    await pumpEditor(tester, frames: 3);
    await showSystemBars(tester);
    await tester.tap(find.byTooltip('Excluir quadro'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Desfazer')).bottom,
      lessThanOrEqualTo(phoneSize.height - navigationBar),
    );
  });

  testWidgets('o último quadro não pode ser excluído', (tester) async {
    final container = await pumpEditor(tester, frames: 1);
    await tester.tap(find.byTooltip('Excluir quadro'));
    await tester.pumpAndSettle();
    await tester.longPress(find.byType(FrameTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deletar'));
    await tester.pumpAndSettle();
    expect(read(container).frames, hasLength(1));
  });

  testWidgets('reproduz, e pausar seleciona o quadro que está na tela', (
    tester,
  ) async {
    final container = await pumpEditor(tester);
    await tester.tap(find.byTooltip('Reproduzir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 460));
    expect(caption(6, 16), findsOneWidget);
    // Durante a reprodução, a seleção não muda.
    expect(read(container).selectedIndex, 0);

    await tester.tap(find.byTooltip('Pausar'));
    await tester.pumpAndSettle();
    expect(read(container).selectedIndex, 5);
    expect(caption(6, 16), findsOneWidget);
  });

  testWidgets('sem repetir, para sozinho no fim', (tester) async {
    final container = await pumpEditor(tester, frames: 4);
    await tester.tap(find.byTooltip('Repetir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Reproduzir'));
    await tester.pumpAndSettle();
    expect(read(container).selectedIndex, 3);
    expect(find.byTooltip('Reproduzir'), findsOneWidget);
  });

  testWidgets('anterior e próximo', (tester) async {
    await pumpEditor(tester);
    await tester.tap(find.byTooltip('Quadro anterior'));
    await tester.pumpAndSettle();
    expect(caption(16, 16), findsOneWidget);
    await tester.tap(find.byTooltip('Próximo quadro'));
    await tester.pumpAndSettle();
    expect(caption(1, 16), findsOneWidget);
  });

  testWidgets('a velocidade abre uma barra, que muda sem parar a animação', (
    tester,
  ) async {
    final container = await pumpEditor(tester);
    expect(find.text('Velocidade'), findsNothing);
    await tester.tap(find.byTooltip('Reproduzir'));
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.gauge));
    await tester.pump(const Duration(milliseconds: 300));
    // Abrir não muda a velocidade.
    expect(read(container).speed, 100);

    final slider = find.descendant(
      of: find.ancestor(
        of: find.text('Velocidade'),
        matching: find.byType(SfSliderRow),
      ),
      matching: find.byType(Slider),
    );
    final rect = tester.getRect(slider);
    for (final (x, speed) in [
      (rect.right - 2, 200),
      (rect.left + 2, 25),
      (rect.left + rect.width * 2 / 7, 75),
    ]) {
      await tester.tapAt(Offset(x, rect.center.dy));
      await tester.pump(const Duration(milliseconds: 300));
      expect(read(container).speed, speed);
      // Na barra e na legenda da prévia.
      expect(find.text('$speed%'), findsNWidgets(2));
    }
    expect(find.byTooltip('Pausar'), findsOneWidget);

    await tester.tap(find.byTooltip('Pausar'));
    await tester.pumpAndSettle();
    expect(find.text('Velocidade'), findsNothing);
    expect(read(container).speed, 75);
  });

  for (final scale in [1.0, 1.2]) {
    testWidgets('a barra de velocidade cabe em 320 a $scale', (tester) async {
      final container = await pumpEditor(tester, size: const Size(320, 640));
      container.read(interfaceScaleProvider.notifier).set(scale);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LucideIcons.gauge));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final row = tester.getRect(
        find.ancestor(
          of: find.text('Velocidade'),
          matching: find.byType(SfSliderRow),
        ),
      );
      expect(row.left, greaterThan(0));
      expect(row.right, lessThan(320));
    });
  }

  group('layout', () {
    for (final size in const [
      Size(320, 568),
      Size(360, 640),
      Size(425, 871),
      Size(411, 780),
      Size(800, 360),
    ]) {
      testWidgets('$size: as áreas nunca se sobrepõem', (tester) async {
        await pumpEditor(tester, size: size, frames: 120);
        Rect? upper;
        for (final label in ['Mover', 'Alinhar']) {
          final tab = find.text(label);
          await tester.ensureVisible(tab);
          await tester.tap(tab);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final top = tester
              .getRect(find.byType(PlaybackCard))
              .expandToInclude(tester.getRect(find.byType(FrameStrip)));
          final panel = tester.getRect(find.byType(SfBottomPanel));
          final tabs = tester.getRect(find.byType(SfSegmentedTabs));
          expect(panel.top, greaterThanOrEqualTo(top.bottom + 8));
          expect(panel.bottom, lessThanOrEqualTo(tabs.top));
          // Trocar de aba não mexe na área de cima.
          upper ??= top;
          expect(top, upper);
        }
        if (size.height > size.width) {
          expect(
            tester.getRect(find.byType(SfSegmentedTabs)).bottom,
            closeTo(size.height, 8),
          );
        }
      });
    }

    testWidgets('o conteúdo de Mover rola até o último controle', (
      tester,
    ) async {
      await pumpEditor(tester, size: const Size(320, 568));
      final last = find.text('Esquerda');
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      expect(last.hitTestable(), findsOneWidget);
    });

    testWidgets('a alça recolhe o painel e trocar de aba o abre', (
      tester,
    ) async {
      await pumpEditor(tester);
      await tester.tap(find.byTooltip('Recolher painel'));
      await tester.pumpAndSettle();
      expect(find.text('Posição X'), findsNothing);
      await tester.tap(find.text('Mover'));
      await tester.pumpAndSettle();
      expect(find.text('Posição X'), findsOneWidget);
    });
  });
}
