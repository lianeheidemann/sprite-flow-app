import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/app/app_router.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet_source.dart';
import 'package:spriteflow/features/import/presentation/controllers/import_controller.dart';

import '../../../helpers/pump_app.dart';

Future<ProviderContainer> pumpImport(
  WidgetTester tester,
  SpriteSheetSource source,
) async {
  final container = ProviderContainer(
    overrides: [spriteSheetSourceProvider.overrideWithValue(source)],
  );
  await pumpApp(tester, container);
  return container;
}

void main() {
  testWidgets('tela vazia mostra o alvo de adicionar imagem', (tester) async {
    await pumpImport(tester, FakeSheetSource());

    expect(find.text('Adicionar imagem'), findsOneWidget);
    expect(find.text('PNG ou JPG'), findsOneWidget);
  });

  testWidgets('escolher um PNG mostra o preview com nome e dimensões', (
    tester,
  ) async {
    final source = FakeSheetSource(sheet: sampleSheet);
    await pumpImport(tester, source);

    await tester.tap(find.text('Adicionar imagem'));
    await tester.pumpAndSettle();

    expect(source.calls, 1);
    expect(find.text('sprite_sheet.png · 296 × 200 px'), findsOneWidget);
    expect(find.text('Escolher outro arquivo'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
    expect(find.text('Adicionar imagem'), findsNothing);
  });

  testWidgets('cancelar o seletor não descarta a folha já carregada', (
    tester,
  ) async {
    final source = FakeSheetSource(sheet: sampleSheet);
    final container = await pumpImport(tester, source);

    await tester.tap(find.text('Adicionar imagem'));
    await tester.pumpAndSettle();

    // Segunda escolha: o usuário cancela.
    source.sheet = null;
    await tester.tap(find.text('Escolher outro arquivo'));
    await tester.pumpAndSettle();

    expect(source.calls, 2);
    expect(container.read(importControllerProvider).value, sampleSheet);
    expect(find.text('sprite_sheet.png · 296 × 200 px'), findsOneWidget);
  });

  testWidgets('arquivo ilegível mostra o erro e permite tentar de novo', (
    tester,
  ) async {
    final source = FakeSheetSource(
      error: const SpriteSheetException(SpriteSheetErrorKind.notAnImage),
    );
    await pumpImport(tester, source);

    await tester.tap(find.text('Adicionar imagem'));
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível ler essa imagem'), findsOneWidget);

    source
      ..error = null
      ..sheet = sampleSheet;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();

    expect(find.text('sprite_sheet.png · 296 × 200 px'), findsOneWidget);
  });

  testWidgets('"Continuar" leva para a grade', (tester) async {
    final container = await pumpImport(
      tester,
      FakeSheetSource(sheet: sampleSheet),
    );

    await tester.tap(find.text('Adicionar imagem'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    // Só `pump`: a grade dispara a detecção num isolate, que o relógio falso
    // do `pumpAndSettle` não consegue aguardar.
    await tester.pump();

    expect(container.read(routerProvider).state.uri.path, AppRoute.grid.path);
  });

  testWidgets('a seta de avançar surge com a folha e leva para a grade', (
    tester,
  ) async {
    final container = await pumpImport(
      tester,
      FakeSheetSource(sheet: sampleSheet),
    );
    expect(find.byIcon(LucideIcons.chevronRight), findsNothing);

    await tester.tap(find.text('Adicionar imagem'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    // Só `pump`, pelo mesmo motivo do teste de "Continuar".
    await tester.pump();

    expect(container.read(routerProvider).state.uri.path, AppRoute.grid.path);
  });

  testWidgets('a legenda acompanha o idioma', (tester) async {
    await pumpImport(tester, FakeSheetSource(sheet: sampleSheet));

    await tester.tap(find.text('Adicionar imagem'));
    await tester.pumpAndSettle();
    expect(find.text('Escolher outro arquivo'), findsOneWidget);

    await tester.tap(find.byTooltip('Idioma'));
    await tester.pumpAndSettle();
    expect(find.text('Choose another file'), findsOneWidget);
    // O separador e o "x" da legenda não dependem de idioma.
    expect(find.text('sprite_sheet.png · 296 × 200 px'), findsOneWidget);
  });

  test('o controller começa vazio', () {
    final container = ProviderContainer(
      overrides: [
        spriteSheetSourceProvider.overrideWithValue(FakeSheetSource()),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(importControllerProvider).value, isNull);
    expect(
      listEquals(sampleSheet.bytes, tinyPng),
      isTrue,
      reason: 'os bytes originais não podem ser recomprimidos',
    );
  });
}
