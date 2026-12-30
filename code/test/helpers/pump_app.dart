import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spriteflow/app/app.dart';
import 'package:spriteflow/app/app_router.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet_source.dart';

/// A tela das referências visuais.
const phoneSize = Size(425, 871);

/// Mostra o app inteiro, com o estado em [container], que é descartado no fim
/// do teste.
Future<void> pumpApp(
  WidgetTester tester,
  ProviderContainer container, {
  Size? size,
  AppRoute? route,
}) async {
  addTearDown(container.dispose);
  if (size != null) {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }
  if (route != null) container.read(routerProvider).go(route.path);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SpriteFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Altura dos botões de navegação do Android.
const navigationBar = 48.0;

/// Mostra os botões do Android no pé da tela e, com [keyboard], o teclado.
/// Medidas da tela, sem o tamanho da interface.
Future<void> showSystemBars(WidgetTester tester, {double keyboard = 0}) async {
  final view = tester.view;
  final ratio = view.devicePixelRatio;
  const bar = navigationBar;
  view
    ..viewPadding = FakeViewPadding(bottom: bar * ratio)
    ..padding = FakeViewPadding(bottom: keyboard > 0 ? 0 : bar * ratio)
    ..viewInsets = FakeViewPadding(bottom: keyboard * ratio);
  addTearDown(view.resetViewPadding);
  addTearDown(view.resetPadding);
  addTearDown(view.resetViewInsets);
  await tester.pumpAndSettle();
}

/// O endereço da tela atual.
String pathOf(ProviderContainer container) =>
    container.read(routerProvider).state.uri.path;

/// PNG 1 x 1 válido — só precisa decodificar; as dimensões exibidas vêm do
/// modelo, não dos bytes.
final Uint8List tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
  '+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

final sampleSheet = SpriteSheet(
  name: 'sprite_sheet.png',
  bytes: tinyPng,
  width: 296,
  height: 200,
);

/// Entrega [sheet], ou falha com [error], no lugar do seletor de arquivos.
class FakeSheetSource implements SpriteSheetSource {
  FakeSheetSource({this.sheet, this.error});

  SpriteSheet? sheet;
  Object? error;
  int calls = 0;

  @override
  Future<SpriteSheet?> pick() async {
    calls++;
    final error = this.error;
    if (error != null) throw error;
    return sheet;
  }
}
