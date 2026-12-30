import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_typography.dart';
import 'sf_colors.dart';

abstract final class AppTheme {
  /// Tema escuro — o único desenhado no Figma, e o padrão do app.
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

  /// Tema claro — PLACEHOLDER.
  ///
  /// O Figma não tem frames de tema claro. Os valores abaixo apenas invertem os
  /// papéis do tema escuro para que o botão de alternância já funcione; serão
  /// substituídos quando os frames claros existirem.
  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onPrimary,
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF0A1220),
      outline: Color(0xFFC9D6EA),
      outlineVariant: Color(0xFFE2E9F4),
    );

    return _base(
      scheme: scheme,
      background: const Color(0xFFF2F5FA),
      extension: const SfColors(
        surfaceInput: Color(0xFFEDF2FA),
        surfaceField: Color(0xFFEDF2FA),
        selected: Color(0xFFD3E3FD),
        accentChip: Color(0xFFD3E3FD),
        toggleOn: AppColors.toggleOn,
        onSurfaceMuted: Color(0xFF5B6880),
        sliderTrack: Color(0xFFCBC8D4),
        sliderActive: AppColors.primary,
        scrubTrack: Color(0xFFD8DDE6),
        scrubThumb: Color(0xFF8A8A8A),
        checkerDark: AppColors.checkerDark,
        checkerLight: AppColors.checkerLight,
        stageDark: AppColors.background,
        panelHandle: Color(0xFFA9B4C6),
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
