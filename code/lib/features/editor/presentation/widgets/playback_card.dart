import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_stage.dart';
import 'package:spriteflow/features/editor/presentation/widgets/playback_controls.dart';
import 'package:spriteflow/features/editor/presentation/widgets/playback_options.dart';

/// A prévia da animação e os seus controles.
class PlaybackCard extends StatelessWidget {
  const PlaybackCard({
    super.key,
    required this.state,
    required this.index,
    required this.image,
    required this.playing,
    required this.stageHeight,
    required this.controller,
    required this.scope,
    required this.onPlayPause,
    required this.onSeek,
    this.onDrag,
  });

  /// Altura de tudo, menos a da área da imagem.
  static const chromeHeight =
      AppDimens.cardPadding +
      AppDimens.gapSm +
      AppDimens.scrubHeight +
      AppDimens.gapXs +
      AppDimens.playButtonHeight +
      AppDimens.pillTouchHeight +
      AppDimens.gapSm;

  final EditorState state;

  /// O quadro na tela: o da vez, durante a reprodução, ou o selecionado.
  final int index;
  final ui.Image? image;
  final bool playing;
  final double stageHeight;
  final EditorController controller;

  /// Mostra quais quadros a aba atual altera.
  final Widget scope;
  final VoidCallback onPlayPause;

  /// Para a reprodução e vai para um quadro.
  final ValueChanged<int> onSeek;

  /// Arrasto sobre a imagem, em pixels do quadro. `null` desliga.
  final ValueChanged<Offset>? onDrag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final count = state.frames.length;

    return SfCard(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.cardPadding,
        AppDimens.cardPadding,
        AppDimens.cardPadding,
        AppDimens.gapSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: stageHeight,
            child: FrameStage(
              frame: state.frames[index],
              image: image,
              dark: state.darkBackground,
              showBounds: state.showBounds,
              onDrag: onDrag,
            ),
          ),
          const SizedBox(height: AppDimens.gapSm),
          SizedBox(
            height: AppDimens.scrubHeight,
            child: SfScrubBar(
              index: index,
              count: count,
              label: l10n.editorFrameOf(index + 1, count),
              onChanged: onSeek,
            ),
          ),
          const SizedBox(height: AppDimens.gapXs),
          SizedBox(
            height: AppDimens.playButtonHeight,
            child: PlaybackControls(
              state: state,
              index: index,
              playing: playing,
              onPlayPause: onPlayPause,
              onSeek: onSeek,
            ),
          ),
          SizedBox(
            height: AppDimens.pillTouchHeight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Alinha o primeiro ícone, e não a área de toque, à legenda.
                Transform.translate(
                  offset: const Offset(
                    (AppDimens.toggleIconSize - AppDimens.toggleWidth) / 2,
                    0,
                  ),
                  child: PlaybackOptions(state: state, controller: controller),
                ),
                scope,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
