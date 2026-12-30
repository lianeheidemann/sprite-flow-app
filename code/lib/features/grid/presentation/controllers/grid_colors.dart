import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/preferences/saved_choice.dart';
import 'package:spriteflow/core/theme/app_colors.dart';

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

final gridLineColorProvider =
    NotifierProvider<CyclingChoice<GridLineColor>, GridLineColor>(
      () => CyclingChoice('grid_line_color', GridLineColor.values),
    );

final gridBackgroundProvider =
    NotifierProvider<CyclingChoice<GridBackground>, GridBackground>(
      () => CyclingChoice('grid_background', GridBackground.values),
    );
