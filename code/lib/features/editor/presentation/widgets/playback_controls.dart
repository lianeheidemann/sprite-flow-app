import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';

/// Legenda à esquerda e botões de reprodução no centro.
class PlaybackControls extends StatelessWidget {
  const PlaybackControls({
    super.key,
    required this.state,
    required this.index,
    required this.playing,
    required this.onPlayPause,
    required this.onSeek,
  });

  final EditorState state;
  final int index;
  final bool playing;
  final VoidCallback onPlayPause;
  final ValueChanged<int> onSeek;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppDimens.gapXs,
    children: [
      // A legenda encolhe antes de empurrar os botões, que ficam no centro.
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: _caption(context),
        ),
      ),
      _playback(context),
      const Spacer(),
    ],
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
}
