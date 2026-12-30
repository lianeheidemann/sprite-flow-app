import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/app/app_router.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/theme/interface_scale.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_view.dart';
import 'package:spriteflow/features/export/data/file_saver.dart';
import 'package:spriteflow/features/export/domain/export_job.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';
import 'package:spriteflow/features/export/presentation/controllers/export_controller.dart';
import 'package:spriteflow/features/grid/presentation/controllers/frames_controller.dart';

import '../../../helpers/editor_frames.dart';
import '../../../helpers/pump_app.dart';

final _file = Uint8List.fromList([1, 2, 3]);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  AppRoute route = AppRoute.export,
  int frames = 16,
  // Sem repetição, a animação da prévia termina e o teste não espera para
  // sempre.
  bool loop = false,
  Size size = phoneSize,
  Future<Uint8List> Function(ExportJob)? exporter,
  FileSaver? saver,
}) async {
  final container = ProviderContainer(
    overrides: [
      framesControllerProvider.overrideWith(
        () => FixedFrames(fakeFrames(frames)),
      ),
      animationExporterProvider.overrideWithValue(
        exporter ?? (_) async => _file,
      ),
      fileSaverProvider.overrideWithValue(
        saver ?? (_, _, _) async => (folder: null),
      ),
    ],
  );
  await container.read(framesControllerProvider.future);
  if (!loop) container.read(editorControllerProvider.notifier).toggleLoop();
  await pumpApp(tester, container, size: size, route: route);
  return container;
}

void main() {
  testWidgets('o resumo usa a velocidade e a repetição do editor', (
    tester,
  ) async {
    final container = await _pump(tester, loop: true);
    expect(find.text('60 × 40 px'), findsOneWidget);
    expect(find.text('12 FPS · loop'), findsOneWidget);
    expect(find.text('16 · 1,33 s'), findsOneWidget);

    container.read(editorControllerProvider.notifier)
      ..setSpeed(200)
      ..toggleLoop();
    await tester.pumpAndSettle();
    expect(find.text('24 FPS'), findsOneWidget);
    expect(find.text('16 · 0,67 s'), findsOneWidget);
  });

  testWidgets('a extensão acompanha o formato', (tester) async {
    final container = await _pump(tester);
    for (final (label, format) in [
      ('APNG', ExportFormat.apng),
      ('Sprite sheet', ExportFormat.spriteSheet),
      ('PNG (ZIP)', ExportFormat.pngZip),
      ('WebP', ExportFormat.webp),
      ('GIF', ExportFormat.gif),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(container.read(exportControllerProvider).format, format);
      expect(
        container.read(exportFileNameProvider),
        endsWith('.${format.extension}'),
      );
    }
  });

  testWidgets('a escala e a largura digitada mudam a saída', (tester) async {
    final container = await _pump(tester);
    final slider = find.byType(Slider);
    await tester.ensureVisible(slider);
    await tester.timedDrag(
      slider,
      const Offset(1000, 0),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    expect(find.text('300%'), findsOneWidget);
    expect(find.text('Saída final: 180 × 120 px'), findsOneWidget);

    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    final field = find.byType(TextField).first;
    expect(tester.widget<TextField>(field).controller!.text, '180');
    await tester.enterText(field, '90');
    await tester.pumpAndSettle();
    expect(find.text('Saída final: 90 × 60 px'), findsOneWidget);
    expect(container.read(exportJobProvider).scale, 1.5);

    // Um campo vazio volta para o valor que está valendo.
    await tester.enterText(field, '');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, '90');
  });

  testWidgets('exportar e pré-visualizar têm as setas do topo', (tester) async {
    final container = await _pump(tester);
    expect(find.byIcon(LucideIcons.chevronLeft), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    await tester.pumpAndSettle();
    expect(pathOf(container), AppRoute.preview.path);

    // A última tela só volta.
    expect(find.byIcon(LucideIcons.chevronRight), findsNothing);
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(pathOf(container), AppRoute.export.path);
  });

  testWidgets('o ícone de baixar do editor abre a exportação', (tester) async {
    final container = await _pump(tester, route: AppRoute.editor);
    await tester.tap(find.byIcon(LucideIcons.arrowDownToLine));
    await tester.pumpAndSettle();
    expect(pathOf(container), AppRoute.export.path);
  });

  testWidgets('salvar leva à prévia, e voltar mantém as escolhas', (
    tester,
  ) async {
    final container = await _pump(tester);
    // O nome só é perguntado na hora de salvar.
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('WebP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(pathOf(container), AppRoute.preview.path);
    expect(find.textContaining('.webp · 60 × 40 px'), findsOneWidget);

    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();
    expect(pathOf(container), AppRoute.export.path);
    expect(container.read(exportControllerProvider).format, ExportFormat.webp);
  });

  testWidgets('aprovar pergunta o nome e salva o arquivo gerado', (
    tester,
  ) async {
    final done = Completer<Uint8List>();
    (String, ExportFormat, Uint8List)? saved;
    final container = await _pump(
      tester,
      route: AppRoute.preview,
      exporter: (_) => done.future,
      saver: (name, format, bytes) async {
        saved = (name, format, bytes);
        return (folder: 'Pictures/SpriteFlow');
      },
    );
    // Enquanto o arquivo não fica pronto, não dá para salvar.
    expect(find.text('Preparando…'), findsOneWidget);
    expect(find.text('Aprovar pré-visualização'), findsNothing);

    done.complete(_file);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aprovar pré-visualização'));
    await tester.pumpAndSettle();
    expect(saved, isNull);
    expect(find.text('.gif'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    final suggested = container.read(exportControllerProvider).fileName;
    expect(field.controller!.text, suggested);
    // Já selecionado, para digitar por cima.
    expect(field.controller!.selection.textInside(suggested), suggested);

    await tester.enterText(find.byType(TextField), 'meu/gato');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(saved, ('meu_gato.gif', ExportFormat.gif, _file));
    expect(find.byType(SfDialog), findsNothing);
    expect(find.text('Salvo em Pictures/SpriteFlow'), findsOneWidget);
  });

  testWidgets('confirmar no teclado também salva', (tester) async {
    String? saved;
    await _pump(
      tester,
      route: AppRoute.preview,
      saver: (name, _, _) async {
        saved = name;
        return (folder: null);
      },
    );
    await tester.tap(find.text('Aprovar pré-visualização'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'gato');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(saved, 'gato.gif');
    expect(find.text('Arquivo salvo'), findsOneWidget);
  });

  testWidgets('desistir não salva nem mostra nada; falhar avisa', (
    tester,
  ) async {
    var calls = 0;
    await _pump(
      tester,
      route: AppRoute.preview,
      saver: (_, _, _) async =>
          ++calls == 1 ? null : throw StateError('disco cheio'),
    );
    Future<void> approve(String button) async {
      await tester.tap(find.text('Aprovar pré-visualização'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
    }

    await approve('Cancelar');
    expect(calls, 0);
    // Desistir na página de arquivos do sistema.
    await approve('Salvar');
    expect(calls, 1);
    expect(find.byType(SnackBar), findsNothing);

    await approve('Salvar');
    expect(find.text('Não foi possível salvar'), findsOneWidget);
  });

  testWidgets('se gerar o arquivo falha, dá para tentar de novo', (
    tester,
  ) async {
    var calls = 0;
    await _pump(
      tester,
      route: AppRoute.preview,
      exporter: (_) async =>
          ++calls == 1 ? throw StateError('sem memória') : _file,
    );
    expect(find.text('Não foi possível gerar o arquivo'), findsOneWidget);
    expect(calls, 1);
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Aprovar pré-visualização'), findsOneWidget);
  });

  testWidgets('a prévia mostra o que o formato gera', (tester) async {
    final container = await _pump(tester, route: AppRoute.preview, frames: 4);
    for (final (format, views) in [
      (ExportFormat.gif, 1),
      (ExportFormat.apng, 1),
      (ExportFormat.webp, 1),
      (ExportFormat.spriteSheet, 4),
      (ExportFormat.pngZip, 4),
    ]) {
      container.read(exportControllerProvider.notifier).setFormat(format);
      await tester.pumpAndSettle();
      expect(find.byType(FrameView), findsNWidgets(views), reason: format.name);
      expect(find.text('4 quadros · 60 × 40 px cada'), findsOneWidget);
    }
    expect(find.byType(SfSegmentedTabs), findsNothing);
  });

  testWidgets('a animação anda pelos quadros', (tester) async {
    final container = await _pump(tester, frames: 4, loop: true);
    container.read(routerProvider).go(AppRoute.preview.path);
    await tester.pump();
    await tester.pump();

    int shown() => tester.widget<FrameView>(find.byType(FrameView)).frame.id;
    final first = shown();
    // 4 quadros a 12 por segundo dão uma volta em 333 ms.
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown(), first + 1);
    await tester.pump(const Duration(milliseconds: 270));
    expect(shown(), first);

    // Sem repetição, para no último, e um toque recomeça.
    container.read(editorControllerProvider.notifier).toggleLoop();
    await tester.pumpAndSettle();
    expect(shown(), first + 3);
    await tester.tap(find.byType(FrameView));
    await tester.pump();
    expect(shown(), first);
    await tester.pumpAndSettle();
    expect(shown(), first + 3);
  });

  testWidgets('a folha mostra o tamanho total', (tester) async {
    final container = await _pump(tester);
    container
        .read(exportControllerProvider.notifier)
        .setFormat(ExportFormat.spriteSheet);
    container.read(routerProvider).go(AppRoute.preview.path);
    await tester.pumpAndSettle();
    // 16 quadros: 4 × 4.
    expect(find.textContaining('.png · 240 × 160 px'), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 425.0]) {
    testWidgets('nada é cortado em $width', (tester) async {
      final container = await _pump(tester, size: Size(width, 640));
      await tester.ensureVisible(find.text('Custom'));
      await tester.tap(find.text('Custom'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // O botão fica sempre à vista.
      expect(find.byType(SfPrimaryButton).hitTestable(), findsOneWidget);

      container.read(routerProvider).go(AppRoute.preview.path);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // A janela do nome, com a interface ampliada e o teclado aberto.
      container.read(interfaceScaleProvider.notifier).set(1.2);
      tester.view.viewInsets = FakeViewPadding(
        bottom: 300 * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aprovar pré-visualização'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Cancelar').hitTestable(), findsOneWidget);
      expect(find.text('Salvar').hitTestable(), findsOneWidget);
    });
  }
}
