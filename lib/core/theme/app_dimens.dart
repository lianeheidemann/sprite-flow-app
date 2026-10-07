/// Espaçamentos, raios e alturas medidos na árvore de nós do Figma
/// (viewport de referência: 425 px de largura).
abstract final class AppDimens {
  // Espaçamento
  static const gutter = 14.0;
  static const gapXs = 4.0;
  static const gapSm = 8.0;
  static const gapMd = 14.0;
  static const gapLg = 22.0;

  /// Padding interno dos cards.
  static const cardPadding = 14.0;

  // Raios (medidos nos renders, ±1 px)
  static const radiusCard = 12.0;
  static const radiusButton = 10.0;
  static const radiusControl = 8.0;
  static const radiusChip = 6.0;

  // Alturas
  static const appBarHeight = 68.0;
  static const buttonHeight = 34.0;
  static const secondaryButtonHeight = 30.0;
  static const controlHeight = 23.0;
  static const tabHeight = 29.0;
  static const chipHeight = 17.0;

  // Tamanhos fixos
  static const appBarIconSize = 20.5;

  /// Caixa de toque de cada ação da AppBar. Igual ao passo entre os ícones no
  /// Figma (279, 312, 347, 381 -> 34 px).
  static const appBarActionSize = 34.0;
  static const logoWidth = 36.0;
  static const logoHeight = 34.0;

  /// Largura do stepper central (o campo que mostra o valor).
  static const stepperValueWidth = 92.0;

  /// Largura dos botões − e + do stepper.
  static const stepperButtonWidth = 38.0;

  /// Opacidade da marca d'água do logo na tela de importação.
  static const watermarkOpacity = 0.07;
}
