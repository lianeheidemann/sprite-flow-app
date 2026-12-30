import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';
import 'package:spriteflow/features/editor/presentation/widgets/speed_button.dart';

/// Fundo escuro, contorno, repetição e velocidade da prévia.
class PlaybackOptions extends StatelessWidget {
  const PlaybackOptions({
    super.key,
    required this.state,
    required this.controller,
  });

  final EditorState state;
  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (icon, value, tooltip, onPressed) in [
          (
            LucideIcons.moon,
            state.darkBackground,
            l10n.a11yDarkBackground,
            controller.toggleDarkBackground,
          ),
          (
            LucideIcons.square,
            state.showBounds,
            l10n.a11yFrameBounds,
            controller.toggleBounds,
          ),
          (
            LucideIcons.repeat,
            state.loop,
            l10n.a11yLoop,
            controller.toggleLoop,
          ),
        ])
          SfIconToggle(
            icon: icon,
            value: value,
            tooltip: tooltip,
            onPressed: onPressed,
          ),
        SpeedButton(speed: state.speed, onChanged: controller.setSpeed),
      ],
    );
  }
}
