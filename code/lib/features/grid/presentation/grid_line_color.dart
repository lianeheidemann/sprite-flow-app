import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/interface_scale.dart';

/// Cores das linhas da grade: sempre há uma que contrasta com a folha.
enum GridLineColor {
  white(AppColors.gridWhite),
  black(AppColors.gridBlack),
  red(AppColors.gridRed);

  const GridLineColor(this.color);

  final Color color;
}

/// A cor escolhida, que continua a mesma ao abrir o app de novo.
class GridLineColorController extends Notifier<GridLineColor> {
  static const _key = 'grid_line_color';

  @override
  GridLineColor build() {
    final saved = ref.watch(preferencesProvider)?.get(_key);
    return GridLineColor.values.asNameMap()[saved] ?? GridLineColor.white;
  }

  /// Passa para a próxima cor; depois da última, volta à primeira.
  void next() {
    const colors = GridLineColor.values;
    state = colors[(state.index + 1) % colors.length];
    ref.read(preferencesProvider)?.setString(_key, state.name).ignore();
  }
}

final gridLineColorProvider =
    NotifierProvider<GridLineColorController, GridLineColor>(
      GridLineColorController.new,
    );
