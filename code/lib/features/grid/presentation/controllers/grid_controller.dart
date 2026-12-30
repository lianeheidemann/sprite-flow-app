import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/grid/data/sheet_pixels_reader.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_cut.dart';
import 'package:spriteflow/features/import/import.dart';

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

  static const empty = GridState(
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
  /// A folha da grade atual.
  SpriteSheet? _sheet;

  @override
  Future<GridState> build() async {
    final sheet = ref.watch(importControllerProvider).value;
    // A borracha não muda o tamanho: o que a pessoa ajustou continua valendo.
    final before = _sheet;
    final kept =
        sheet != null &&
            before != null &&
            identical(sheet.imported, before.imported) &&
            sheet.cropArea == before.cropArea
        ? state.value
        : null;
    _sheet = sheet;
    if (sheet == null) return GridState.empty;
    final pixels = await _readPixels(sheet);
    final detection = pixels == null ? null : await _detect(sheet, pixels);
    final manual = kept != null && !kept.autoFit ? kept.spec : null;
    return GridState(
      spec: manual ?? detection?.spec ?? GridState.empty.spec,
      autoFit: manual == null && detection != null,
      detection: detection,
      spriteCut: kept?.spriteCut ?? true,
      transparent: pixels != null && hasTransparency(pixels.rgba),
    );
  }

  Future<SheetPixels?> _readPixels(SpriteSheet sheet) async {
    try {
      return await ref.read(sheetPixelsReaderProvider)(sheet.bytes);
    } on Object {
      return null;
    }
  }

  /// Uma falha aqui nunca impede de continuar: o usuário ajusta à mão.
  Future<GridDetection?> _detect(SpriteSheet sheet, SheetPixels pixels) async {
    try {
      final detection = await ref.read(gridDetectorProvider)(pixels);
      if (detection == null) return null;
      return detection.spec.fitsIn(sheet.width, sheet.height)
          ? detection
          : null;
    } on Object {
      return null;
    }
  }

  void _update(SliceSpec Function(SliceSpec) change) {
    final current = state.value;
    if (current == null) return;
    final sheet = ref.read(importControllerProvider).value;
    final next = change(current.spec);
    if (next == current.spec) return;
    // Rejeita o ajuste que zeraria algum quadro, em vez de entrar num estado
    // impossível de desfazer pelos controles.
    if (sheet != null && !next.fitsIn(sheet.width, sheet.height)) return;
    state = AsyncValue.data(current.copyWith(spec: next, autoFit: false));
  }

  void setColumns(int columns) {
    if (columns < 1) return;
    _update((s) => s.copyWith(columns: columns));
  }

  void setRows(int rows) {
    if (rows < 1) return;
    _update((s) => s.copyWith(rows: rows));
  }

  void setMargin(int value) =>
      _update((s) => s.copyWith(margin: _notNegative(value)));

  /// A tela tem um controle só para os dois eixos.
  void setSpacing(int value) => _update(
    (s) => s.copyWith(
      spacingX: _notNegative(value),
      spacingY: _notNegative(value),
    ),
  );

  void setInsetLeft(int v) =>
      _update((s) => s.copyWith(insetLeft: _notNegative(v)));
  void setInsetRight(int v) =>
      _update((s) => s.copyWith(insetRight: _notNegative(v)));
  void setInsetTop(int v) =>
      _update((s) => s.copyWith(insetTop: _notNegative(v)));
  void setInsetBottom(int v) =>
      _update((s) => s.copyWith(insetBottom: _notNegative(v)));

  static int _notNegative(int v) => v < 0 ? 0 : v;

  /// Liga ou desliga o "Ajuste automático". Ligar volta para a grade
  /// detectada; sem detecção, não há para onde voltar.
  void setAutoFit(bool enabled) {
    final current = state.value;
    if (current == null) return;
    final detected = current.detection?.spec;
    if (enabled && detected == null) return;
    state = AsyncValue.data(
      current.copyWith(spec: enabled ? detected : null, autoFit: enabled),
    );
  }

  void setSpriteCut(bool enabled) {
    final current = state.value;
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(spriteCut: enabled));
  }
}

final gridControllerProvider = AsyncNotifierProvider<GridController, GridState>(
  GridController.new,
);
