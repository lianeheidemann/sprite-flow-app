import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spriteflow/core/theme/app_colors.dart';
import 'package:spriteflow/core/theme/interface_scale.dart';

/// Cores das linhas da grade: sempre há uma que contrasta com a folha.
enum GridLineColor {
  white(AppColors.gridWhite),
  black(AppColors.gridBlack),
  red(AppColors.gridRed);

  const GridLineColor(this.color);

  final Color color;
}

/// Fundo da prévia, visível onde a folha é transparente. Só ajuda a enxergar:
/// não vai para os quadros nem para o arquivo exportado.
enum GridBackground {
  /// O fundo do próprio card.
  standard(null),
  white(AppColors.gridBackgroundWhite),
  black(AppColors.gridBlack);

  const GridBackground(this.color);

  final Color? color;
}

/// Uma escolha que passa para a próxima opção a cada toque e continua a mesma
/// ao abrir o app de novo.
class CyclingChoice<T extends Enum> extends Notifier<T> {
  CyclingChoice(this._key, this._options);

  final String _key;
  final List<T> _options;

  @override
  T build() {
    final saved = ref.watch(preferencesProvider)?.get(_key);
    return _options.asNameMap()[saved] ?? _options.first;
  }

  void next() {
    state = _options[(state.index + 1) % _options.length];
    ref.read(preferencesProvider)?.setString(_key, state.name).ignore();
  }
}

final gridLineColorProvider =
    NotifierProvider<CyclingChoice<GridLineColor>, GridLineColor>(
      () => CyclingChoice('grid_line_color', GridLineColor.values),
    );

final gridBackgroundProvider =
    NotifierProvider<CyclingChoice<GridBackground>, GridBackground>(
      () => CyclingChoice('grid_background', GridBackground.values),
    );
