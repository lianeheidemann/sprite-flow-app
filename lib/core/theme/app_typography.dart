import 'package:flutter/material.dart';

/// Escala tipográfica do SpriteFlow.
///
/// A família é Inter (TTFs estáticos em `assets/fonts`). O tamanho do título da
/// AppBar (17 / w500) veio do Figma; os demais foram derivados das alturas dos
/// nós de texto e ainda serão confirmados contra o Figma.
abstract final class AppTypography {
  static const fontFamily = 'Inter';

  /// "SpriteFlow" na AppBar.
  static const appBarTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w500,
    height: 1.24,
  );

  /// Títulos de card ("Ajuste automático", "Ajustar", "Alinhar").
  static const cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  /// Legendas e rótulos de slider.
  static const body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
  );

  /// Texto auxiliar ("100%", "Quadro 1 / 16").
  static const caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w400,
  );

  /// Rótulo de botão primário.
  static const buttonLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w500,
  );

  /// Rótulo de controles pequenos (abas, steppers, chips de formato).
  static const controlLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  /// Chips de contagem.
  static const chipLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
  );

  static TextTheme textTheme(Color onSurface, Color muted) => TextTheme(
        titleLarge: appBarTitle.copyWith(color: onSurface),
        titleMedium: cardTitle.copyWith(color: onSurface),
        bodyMedium: body.copyWith(color: muted),
        bodySmall: caption.copyWith(color: muted),
        labelLarge: buttonLabel.copyWith(color: onSurface),
        labelMedium: controlLabel.copyWith(color: onSurface),
        labelSmall: chipLabel.copyWith(color: onSurface),
      );
}
