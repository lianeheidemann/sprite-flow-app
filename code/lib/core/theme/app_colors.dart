import 'package:flutter/widgets.dart';

/// Tokens de cor crus do Figma (tema escuro).
///
/// Fonte: SpriteFlow — UI Editável. `#0A1220`, `#E9F1FF`, `#263552` e `#21406B`
/// vieram do dump de estilos do nó `42:492`; os demais foram amostrados dos
/// renders das telas `42:485`, `42:486`, `2:265` e `42:181`.
abstract final class AppColors {
  // Superfícies
  static const background = Color(0xFF0A1220);
  static const surface = Color(0xFF111B30);

  /// Fundo de steppers, tiles de quadro e chips não selecionados.
  static const surfaceInput = Color(0xFF0F1930);

  /// Fundo de campos de texto.
  static const surfaceField = Color(0xFF0E1830);

  // Linhas
  static const outline = Color(0xFF21406B);
  static const divider = Color(0xFF263552);

  // Ação
  static const primary = Color(0xFF4188F7);
  static const onPrimary = Color(0xFFFFFFFF);
  static const secondary = Color(0xFF214F97);

  /// Estado selecionado de chips, tiles e abas.
  static const selected = Color(0xFF173F7A);

  /// Ferramenta em uso que mostra uma opção própria, como o pincel.
  static const toolSelected = Color(0xFF0A4AB0);

  /// Chips de destaque ("N quadros · L × A px cada", "Todos").
  static const accentChip = Color(0xFF2A538F);

  /// Trilho do switch ligado.
  static const toggleOn = Color(0xFF4C91FF);

  // Texto
  static const onSurface = Color(0xFFE9F1FF);
  static const onSurfaceMuted = Color(0xFF758298);

  // Sliders de ajuste
  static const sliderTrack = Color(0xFF4C4757);
  static const sliderActive = Color(0xFFFFFFFF);

  // Barra de reprodução do editor
  static const scrubTrack = Color(0xFF303747);
  static const scrubThumb = Color(0xFF777777);

  // Fundo xadrez do editor
  static const checkerDark = Color(0xFF454545);
  static const checkerLight = Color(0xFF555555);

  // Linhas e fundo da grade, à escolha de quem usa
  static const gridWhite = onSurface;
  static const gridBackgroundWhite = Color(0xFFFFFFFF);
  static const gridBlack = Color(0xFF000000);
  static const gridRed = Color(0xFFFF3B3B);

  /// Cores prontas do pincel, em `0xRRGGBB`.
  static const brushPalette = [
    0xFFFFFF,
    0x000000,
    0xF0F2F8,
    0x6076A5,
    0x40243A,
    0xE57373,
    0x58C98C,
    0xFFD54F,
    0x64B5F6,
    0xE6A15C,
  ];

  /// Alça do painel inferior.
  static const panelHandle = Color(0xFF5B6986);
}
