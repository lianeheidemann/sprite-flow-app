import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';

/// Legenda, botões de reprodução e opções da prévia, em uma linha só.
class PlaybackControls extends StatelessWidget {
  const PlaybackControls({
    super.key,
    required this.state,
    required this.index,
    required this.playing,
    required this.controller,
    required this.onPlayPause,
    required this.onSeek,
  });

  /// Botões de reprodução, ícones e as folgas entre eles.
  static const _buttonsWidth =
      2 * AppDimens.stepperButtonWidth +
      AppDimens.playButtonWidth +
      4 * AppDimens.toggleWidth +
      4 * AppDimens.gapXs;

  final EditorState state;
  final int index;
  final bool playing;
  final EditorController controller;
  final VoidCallback onPlayPause;
  final ValueChanged<int> onSeek;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Quando nem os botões cabem, a barra inteira encolhe.
      final width = math.max(
        constraints.maxWidth,
        _buttonsWidth + AppDimens.captionMinWidth,
      );
      return FittedBox(
        child: SizedBox(
          width: width,
          height: AppDimens.playButtonHeight,
          child: NavigationToolbar(
            middleSpacing: AppDimens.gapXs,
            // A legenda encolhe antes de empurrar os botões.
            leading: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width - _buttonsWidth),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: _caption(context),
              ),
            ),
            middle: _playback(context),
            trailing: _options(context),
          ),
        ),
      );
    },
  );

  Widget _caption(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    final count = state.frames.length;
    return Semantics(
      label: AppL10n.of(context).editorFrameOf(index + 1, count),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${index + 1} / $count', style: style),
          Text('${state.speed}%', style: style),
        ],
      ),
    );
  }

  Widget _playback(BuildContext context) {
    final l10n = AppL10n.of(context);
    final count = state.frames.length;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppDimens.gapXs,
      children: [
        SfIconButton(
          icon: LucideIcons.skipBack,
          width: AppDimens.stepperButtonWidth,
          tooltip: l10n.a11yPreviousFrame,
          onPressed: () => onSeek((index - 1) % count),
        ),
        SfIconButton(
          icon: playing ? LucideIcons.pause : LucideIcons.play,
          width: AppDimens.playButtonWidth,
          size: AppDimens.playButtonHeight,
          selected: true,
          tooltip: playing ? l10n.a11yPause : l10n.a11yPlay,
          onPressed: count > 1 ? onPlayPause : null,
        ),
        SfIconButton(
          icon: LucideIcons.skipForward,
          width: AppDimens.stepperButtonWidth,
          tooltip: l10n.a11yNextFrame,
          onPressed: () => onSeek((index + 1) % count),
        ),
      ],
    );
  }

  Widget _options(BuildContext context) {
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
          (
            LucideIcons.gauge,
            state.speed != 100,
            l10n.a11ySpeed(state.speed),
            controller.nextSpeed,
          ),
        ])
          SfIconToggle(
            icon: icon,
            value: value,
            tooltip: tooltip,
            onPressed: onPressed,
          ),
      ],
    );
  }
}
