import 'package:flutter/material.dart';

/// Cores do SpriteFlow que não cabem no [ColorScheme] do Material.
///
/// Ficam no tema (e não em constantes globais) para que a troca escuro/claro
/// seja só uma questão de registrar outra instância desta extensão.
@immutable
class SfColors extends ThemeExtension<SfColors> {
  const SfColors({
    required this.surfaceInput,
    required this.surfaceField,
    required this.selected,
    required this.accentChip,
    required this.toggleOn,
    required this.onSurfaceMuted,
    required this.sliderTrack,
    required this.sliderActive,
    required this.scrubTrack,
    required this.scrubThumb,
    required this.checkerDark,
    required this.checkerLight,
    required this.stageDark,
    required this.panelHandle,
  });

  final Color surfaceInput;
  final Color surfaceField;
  final Color selected;
  final Color accentChip;
  final Color toggleOn;
  final Color onSurfaceMuted;
  final Color sliderTrack;
  final Color sliderActive;
  final Color scrubTrack;
  final Color scrubThumb;
  final Color checkerDark;
  final Color checkerLight;

  /// Fundo escuro opcional da prévia, no lugar do xadrez.
  final Color stageDark;

  /// Alça do painel inferior.
  final Color panelHandle;

  @override
  SfColors copyWith({
    Color? surfaceInput,
    Color? surfaceField,
    Color? selected,
    Color? accentChip,
    Color? toggleOn,
    Color? onSurfaceMuted,
    Color? sliderTrack,
    Color? sliderActive,
    Color? scrubTrack,
    Color? scrubThumb,
    Color? checkerDark,
    Color? checkerLight,
    Color? stageDark,
    Color? panelHandle,
  }) {
    return SfColors(
      surfaceInput: surfaceInput ?? this.surfaceInput,
      surfaceField: surfaceField ?? this.surfaceField,
      selected: selected ?? this.selected,
      accentChip: accentChip ?? this.accentChip,
      toggleOn: toggleOn ?? this.toggleOn,
      onSurfaceMuted: onSurfaceMuted ?? this.onSurfaceMuted,
      sliderTrack: sliderTrack ?? this.sliderTrack,
      sliderActive: sliderActive ?? this.sliderActive,
      scrubTrack: scrubTrack ?? this.scrubTrack,
      scrubThumb: scrubThumb ?? this.scrubThumb,
      checkerDark: checkerDark ?? this.checkerDark,
      checkerLight: checkerLight ?? this.checkerLight,
      stageDark: stageDark ?? this.stageDark,
      panelHandle: panelHandle ?? this.panelHandle,
    );
  }

  @override
  SfColors lerp(ThemeExtension<SfColors>? other, double t) {
    if (other is! SfColors) return this;
    return SfColors(
      surfaceInput: Color.lerp(surfaceInput, other.surfaceInput, t)!,
      surfaceField: Color.lerp(surfaceField, other.surfaceField, t)!,
      selected: Color.lerp(selected, other.selected, t)!,
      accentChip: Color.lerp(accentChip, other.accentChip, t)!,
      toggleOn: Color.lerp(toggleOn, other.toggleOn, t)!,
      onSurfaceMuted: Color.lerp(onSurfaceMuted, other.onSurfaceMuted, t)!,
      sliderTrack: Color.lerp(sliderTrack, other.sliderTrack, t)!,
      sliderActive: Color.lerp(sliderActive, other.sliderActive, t)!,
      scrubTrack: Color.lerp(scrubTrack, other.scrubTrack, t)!,
      scrubThumb: Color.lerp(scrubThumb, other.scrubThumb, t)!,
      checkerDark: Color.lerp(checkerDark, other.checkerDark, t)!,
      checkerLight: Color.lerp(checkerLight, other.checkerLight, t)!,
      stageDark: Color.lerp(stageDark, other.stageDark, t)!,
      panelHandle: Color.lerp(panelHandle, other.panelHandle, t)!,
    );
  }
}

extension SfColorsX on BuildContext {
  /// Atalho para as cores próprias do SpriteFlow.
  SfColors get sf => Theme.of(this).extension<SfColors>()!;
}
