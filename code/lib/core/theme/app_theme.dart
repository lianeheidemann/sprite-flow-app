import 'package:flutter/material.dart';

import 'package:spriteflow/core/theme/app_colors.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/app_typography.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';

abstract final class AppTheme {
  /// Tema escuro, o único do app.
  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSurface,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      outline: AppColors.outline,
      outlineVariant: AppColors.divider,
    );

    return _base(
      scheme: scheme,
      background: AppColors.background,
      extension: const SfColors(
        surfaceInput: AppColors.surfaceInput,
        surfaceField: AppColors.surfaceField,
        selected: AppColors.selected,
        accentChip: AppColors.accentChip,
        toggleOn: AppColors.toggleOn,
        onSurfaceMuted: AppColors.onSurfaceMuted,
        sliderTrack: AppColors.sliderTrack,
        sliderActive: AppColors.sliderActive,
        scrubTrack: AppColors.scrubTrack,
        scrubThumb: AppColors.scrubThumb,
        checkerDark: AppColors.checkerDark,
        checkerLight: AppColors.checkerLight,
        stageDark: AppColors.background,
        panelHandle: AppColors.panelHandle,
      ),
    );
  }

  static ThemeData _base({
    required ColorScheme scheme,
    required Color background,
    required SfColors extension,
  }) {
    final textTheme = AppTypography.textTheme(
      scheme.onSurface,
      extension.onSurfaceMuted,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      fontFamily: AppTypography.fontFamily,
      textTheme: textTheme,
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      iconTheme: IconThemeData(
        color: scheme.onSurface,
        size: AppDimens.appBarIconSize,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: AppDimens.appBarHeight,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(
          color: scheme.onSurface,
          size: AppDimens.appBarIconSize,
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[extension],
    );
  }
}
