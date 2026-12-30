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

  /// Da borda da tela ao logo, e do logo ao nome.
  static const appBarStart = 18.0;
  static const logoGap = 6.0;

  /// Ícone de destaque, no meio de uma tela vazia ou de um aviso.
  static const largeIconSize = 32.0;

  /// Seta que recolhe um card.
  static const collapseIconSize = 20.0;
  static const collapseButtonSize = 28.0;

  /// Largura do stepper central (o campo que mostra o valor).
  static const stepperValueWidth = 92.0;
  static const stepperValueMinWidth = 40.0;

  /// Largura dos botões − e + do stepper.
  static const stepperButtonWidth = 38.0;

  /// Botões − e + redondos, nas pontas do controle deslizante.
  static const roundStepSize = 21.0;

  /// Janela no meio da tela.
  static const dialogMaxWidth = 360.0;

  // Importar
  static const importPreviewHeight = 220.0;
  static const importActionsGutter = 24.0;
  static const importContinueHeight = 51.0;

  /// Recorte: raio de cada canto e a distância em que o dedo pega uma borda.
  static const cropHandleRadius = 6.0;
  static const cropHandleReach = 20.0;

  // Grade
  /// Folhas altas param aqui; as largas usam só a altura de que precisam.
  static const gridPreviewMaxHeight = 220.0;

  // Editor
  /// Altura da área da imagem. Em telas baixas, diminui até [stageMinHeight].
  static const stageHeight = 165.0;
  static const stageMinHeight = 72.0;
  static const scrubHeight = 16.0;
  static const playButtonWidth = 42.0;
  static const playButtonHeight = 28.0;

  /// Área de toque da pílula "Todos", que tem [chipHeight] de altura.
  static const pillTouchHeight = 28.0;
  static const pillMinWidth = 84.0;
  static const frameTileWidth = 52.0;
  static const frameTileHeight = 66.0;
  static const tabBarHeight = 42.0;
  static const panelHandleArea = 28.0;
  static const panelHandleWidth = 52.0;

  /// O painel inferior nunca tem menos que isso disponível.
  static const panelMinHeight = 150.0;

  /// Ícones que ligam e desligam: área de toque e desenho.
  static const toggleWidth = 22.0;
  static const toggleHeight = 28.0;
  static const toggleIconSize = 15.0;

  /// Barra que o ícone da velocidade abre.
  static const speedSliderWidth = 200.0;

  /// Área de toque da interrogação de ajuda.
  static const helpButtonSize = 32.0;
  static const alignButtonSize = 40.0;
  static const alignIconSize = 22.0;

  /// Botão que troca de cor a cada toque.
  static const colorButtonSize = 34.0;
  static const colorButtonIconSize = 18.0;

  /// O mesmo botão dentro de uma ferramenta: área de toque e a cor.
  static const compactColorWidth = 40.0;
  static const compactColorChipWidth = 28.0;
  static const compactColorChipHeight = 22.0;
  static const compactColorIconSize = 14.0;

  /// Ferramenta em uso que mostra uma opção própria.
  static const toolWidth = 64.0;
  static const toolMinWidth = 44.0;
  static const toolHeight = 40.0;
  static const toolIconSize = 23.0;
  static const toolBorder = 2.0;
  static const radiusTool = 14.0;

  /// Círculo da paleta de cores.
  static const swatchSize = 38.0;
  static const swatchSelectedBorder = 3.0;

  /// Área que escolhe qualquer cor, e a faixa de matizes abaixo dela.
  static const colorAreaHeight = 140.0;
  static const colorCursorSize = 18.0;
  static const hueBarHeight = 10.0;
  static const hueThumbSize = 24.0;

  // Exportar
  static const exportThumbSize = 64.0;
  static const previewHeight = 230.0;

  /// Campo de texto só para números.
  static const numberFieldWidth = 92.0;
  static const percentFieldWidth = 72.0;

  /// Opacidade da marca d'água do logo na tela de importação.
  static const watermarkOpacity = 0.07;
}
