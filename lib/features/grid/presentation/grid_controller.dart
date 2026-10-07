import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../import/domain/sprite_sheet.dart';
import '../../import/presentation/import_controller.dart';
import '../data/sheet_pixels_reader.dart';
import '../domain/grid_detector.dart';
import '../domain/slice_spec.dart';

/// Lê os pixels de uma folha. Trocável nos testes.
typedef SheetPixelsReader = Future<SheetPixels> Function(Uint8List pngBytes);

/// Chuta colunas e linhas a partir dos pixels. Trocável nos testes.
typedef GridDetectorFn = Future<GridGuess?> Function(SheetPixels pixels);

final sheetPixelsReaderProvider = Provider<SheetPixelsReader>(
  (ref) => readSheetPixels,
);

final gridDetectorProvider = Provider<GridDetectorFn>((ref) => detectGrid);

/// Estado da tela da grade.
@immutable
class GridState {
  const GridState({required this.spec, required this.autoFit});

  static const inicial = GridState(
    spec: SliceSpec(columns: 1, rows: 1),
    autoFit: true,
  );

  final SliceSpec spec;

  /// Quando ligado, colunas e linhas vêm da detecção; mexer nos contadores
  /// desliga.
  final bool autoFit;

  GridState copyWith({SliceSpec? spec, bool? autoFit}) =>
      GridState(spec: spec ?? this.spec, autoFit: autoFit ?? this.autoFit);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GridState && other.spec == spec && other.autoFit == autoFit;

  @override
  int get hashCode => Object.hash(spec, autoFit);
}

/// Controla a grade: detecta ao receber a folha e aplica os ajustes manuais.
class GridController extends AsyncNotifier<GridState> {
  @override
  Future<GridState> build() async {
    final folha = ref.watch(importControllerProvider).value;
    if (folha == null) return GridState.inicial;
    return GridState.inicial.copyWith(
      spec: await _detectar(folha, GridState.inicial.spec),
    );
  }

  SpriteSheet? get _folha => ref.read(importControllerProvider).value;

  Future<SliceSpec> _detectar(SpriteSheet folha, SliceSpec base) async {
    final pixels = await ref.read(sheetPixelsReaderProvider)(folha.bytes);
    final chute = await ref.read(gridDetectorProvider)(pixels);
    if (chute == null) return base;
    final candidato = base.copyWith(
      columns: chute.columns,
      rows: chute.rows,
    );
    // Uma detecção que não cabe na folha é pior que nenhuma.
    return candidato.fitsIn(folha.width, folha.height) ? candidato : base;
  }

  void _atualizar(SliceSpec Function(SliceSpec) mudar, {bool? autoFit}) {
    final atual = state.value;
    if (atual == null) return;
    final folha = _folha;
    final novo = mudar(atual.spec);
    // Rejeita o ajuste que zeraria algum quadro, em vez de entrar num estado
    // impossível de desfazer pelos controles.
    if (folha != null && !novo.fitsIn(folha.width, folha.height)) return;
    state = AsyncValue.data(
      atual.copyWith(spec: novo, autoFit: autoFit ?? atual.autoFit),
    );
  }

  void setColumns(int columns) {
    if (columns < 1) return;
    _atualizar((s) => s.copyWith(columns: columns), autoFit: false);
  }

  void setRows(int rows) {
    if (rows < 1) return;
    _atualizar((s) => s.copyWith(rows: rows), autoFit: false);
  }

  void setMargin(int value) => _atualizar((s) => s.copyWith(margin: _nn(value)));
  void setSpacing(int value) =>
      _atualizar((s) => s.copyWith(spacing: _nn(value)));
  void setInsetLeft(int v) => _atualizar((s) => s.copyWith(insetLeft: _nn(v)));
  void setInsetRight(int v) => _atualizar((s) => s.copyWith(insetRight: _nn(v)));
  void setInsetTop(int v) => _atualizar((s) => s.copyWith(insetTop: _nn(v)));
  void setInsetBottom(int v) =>
      _atualizar((s) => s.copyWith(insetBottom: _nn(v)));

  static int _nn(int v) => v < 0 ? 0 : v;

  /// Liga ou desliga o "Ajuste automático". Ligar dispara nova detecção.
  Future<void> setAutoFit(bool ligado) async {
    final atual = state.value;
    if (atual == null) return;
    if (!ligado) {
      state = AsyncValue.data(atual.copyWith(autoFit: false));
      return;
    }
    final folha = _folha;
    if (folha == null) {
      state = AsyncValue.data(atual.copyWith(autoFit: true));
      return;
    }
    state = const AsyncValue<GridState>.loading();
    state = await AsyncValue.guard(() async {
      final spec = await _detectar(folha, atual.spec);
      return atual.copyWith(spec: spec, autoFit: true);
    });
  }
}

final gridControllerProvider = AsyncNotifierProvider<GridController, GridState>(
  GridController.new,
);
