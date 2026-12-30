import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/grid/data/sheet_pixels_reader.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_cut.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/presentation/import_controller.dart';

/// Lê os pixels de uma folha. Trocável nos testes.
typedef SheetPixelsReader = Future<SheetPixels> Function(Uint8List bytes);

/// Descobre a grade a partir dos pixels. Trocável nos testes.
typedef GridDetectorFn = Future<GridDetection?> Function(SheetPixels pixels);

final sheetPixelsReaderProvider = Provider<SheetPixelsReader>(
  (ref) => readSheetPixels,
);

final gridDetectorProvider = Provider<GridDetectorFn>((ref) => detectGrid);

/// Estado da tela da grade.
@immutable
class GridState {
  const GridState({
    required this.spec,
    required this.autoFit,
    this.detection,
    this.spriteCut = true,
    this.transparent = false,
  });

  static const inicial = GridState(
    spec: SliceSpec(columns: 1, rows: 1),
    autoFit: false,
  );

  final SliceSpec spec;

  /// Quando ligado, a grade é a detectada; qualquer ajuste manual desliga.
  final bool autoFit;

  /// O que a leitura da folha descobriu. `null` quando não deu para detectar:
  /// aí a grade é toda manual.
  final GridDetection? detection;

  /// Se o usuário quer o recorte por sprite. Só tem efeito quando algum
  /// sprite passa da sua célula; veja [cutPadding].
  final bool spriteCut;

  /// Se a folha tem partes transparentes.
  final bool transparent;

  /// Folga que o recorte por sprite precisa nesta grade. Zero quando todos os
  /// sprites cabem nas suas células.
  int cutPadding(int sheetWidth, int sheetHeight) => spriteCutPadding(
    spec,
    detection?.islands ?? const [],
    sheetWidth: sheetWidth,
    sheetHeight: sheetHeight,
  );

  GridState copyWith({SliceSpec? spec, bool? autoFit, bool? spriteCut}) =>
      GridState(
        spec: spec ?? this.spec,
        autoFit: autoFit ?? this.autoFit,
        detection: detection,
        spriteCut: spriteCut ?? this.spriteCut,
        transparent: transparent,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GridState &&
          other.spec == spec &&
          other.autoFit == autoFit &&
          other.detection == detection &&
          other.spriteCut == spriteCut &&
          other.transparent == transparent;

  @override
  int get hashCode =>
      Object.hash(spec, autoFit, detection, spriteCut, transparent);
}

/// Controla a grade: detecta ao receber a folha e aplica os ajustes manuais.
class GridController extends AsyncNotifier<GridState> {
  @override
  Future<GridState> build() async {
    final folha = ref.watch(importControllerProvider).value;
    if (folha == null) return GridState.inicial;
    final pixels = await _lerPixels(folha);
    final deteccao = pixels == null ? null : await _detectar(folha, pixels);
    return GridState(
      spec: deteccao?.spec ?? GridState.inicial.spec,
      autoFit: deteccao != null,
      detection: deteccao,
      transparent: pixels != null && hasTransparency(pixels.rgba),
    );
  }

  Future<SheetPixels?> _lerPixels(SpriteSheet folha) async {
    try {
      return await ref.read(sheetPixelsReaderProvider)(folha.bytes);
    } on Object {
      return null;
    }
  }

  /// Uma falha aqui nunca impede de continuar: o usuário ajusta à mão.
  Future<GridDetection?> _detectar(
    SpriteSheet folha,
    SheetPixels pixels,
  ) async {
    try {
      final deteccao = await ref.read(gridDetectorProvider)(pixels);
      if (deteccao == null) return null;
      return deteccao.spec.fitsIn(folha.width, folha.height) ? deteccao : null;
    } on Object {
      return null;
    }
  }

  void _atualizar(SliceSpec Function(SliceSpec) mudar) {
    final atual = state.value;
    if (atual == null) return;
    final folha = ref.read(importControllerProvider).value;
    final novo = mudar(atual.spec);
    if (novo == atual.spec) return;
    // Rejeita o ajuste que zeraria algum quadro, em vez de entrar num estado
    // impossível de desfazer pelos controles.
    if (folha != null && !novo.fitsIn(folha.width, folha.height)) return;
    state = AsyncValue.data(atual.copyWith(spec: novo, autoFit: false));
  }

  void setColumns(int columns) {
    if (columns < 1) return;
    _atualizar((s) => s.copyWith(columns: columns));
  }

  void setRows(int rows) {
    if (rows < 1) return;
    _atualizar((s) => s.copyWith(rows: rows));
  }

  void setMargin(int value) =>
      _atualizar((s) => s.copyWith(margin: _nn(value)));

  /// A tela tem um controle só para os dois eixos.
  void setSpacing(int value) =>
      _atualizar((s) => s.copyWith(spacingX: _nn(value), spacingY: _nn(value)));

  void setInsetLeft(int v) => _atualizar((s) => s.copyWith(insetLeft: _nn(v)));
  void setInsetRight(int v) =>
      _atualizar((s) => s.copyWith(insetRight: _nn(v)));
  void setInsetTop(int v) => _atualizar((s) => s.copyWith(insetTop: _nn(v)));
  void setInsetBottom(int v) =>
      _atualizar((s) => s.copyWith(insetBottom: _nn(v)));

  static int _nn(int v) => v < 0 ? 0 : v;

  /// Liga ou desliga o "Ajuste automático". Ligar volta para a grade
  /// detectada; sem detecção, não há para onde voltar.
  void setAutoFit(bool ligado) {
    final atual = state.value;
    if (atual == null) return;
    final detectada = atual.detection?.spec;
    if (ligado && detectada == null) return;
    state = AsyncValue.data(
      atual.copyWith(spec: ligado ? detectada : null, autoFit: ligado),
    );
  }

  void setSpriteCut(bool ligado) {
    final atual = state.value;
    if (atual == null) return;
    state = AsyncValue.data(atual.copyWith(spriteCut: ligado));
  }
}

final gridControllerProvider = AsyncNotifierProvider<GridController, GridState>(
  GridController.new,
);
