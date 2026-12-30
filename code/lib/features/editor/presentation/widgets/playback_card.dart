import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/domain/editor_frame.dart';
import 'package:spriteflow/features/editor/presentation/editor_controller.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_view.dart';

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

  /// Botões de reprodução, ícones e as folgas entre eles.
  static const _controlsWidth =
      2 * AppDimens.stepperButtonWidth +
      AppDimens.playButtonWidth +
      4 * AppDimens.toggleWidth +
      4 * AppDimens.gapXs;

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
    final caption = Theme.of(context).textTheme.bodySmall;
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
            child: _Stage(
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Quando nem os botões cabem, a barra inteira encolhe.
                final width = math.max(
                  constraints.maxWidth,
                  _controlsWidth + AppDimens.captionMinWidth,
                );
                return FittedBox(
                  child: SizedBox(
                    width: width,
                    height: AppDimens.playButtonHeight,
                    child: NavigationToolbar(
                      middleSpacing: AppDimens.gapXs,
                      // A legenda encolhe antes de empurrar os botões.
                      leading: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: width - _controlsWidth,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Semantics(
                            label: l10n.editorFrameOf(index + 1, count),
                            excludeSemantics: true,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${index + 1} / $count', style: caption),
                                Text('${state.speed}%', style: caption),
                              ],
                            ),
                          ),
                        ),
                      ),
                      middle: Row(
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
                            icon: playing
                                ? LucideIcons.pause
                                : LucideIcons.play,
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
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SfIconToggle(
                            icon: LucideIcons.moon,
                            value: state.darkBackground,
                            tooltip: l10n.a11yDarkBackground,
                            onPressed: controller.toggleDarkBackground,
                          ),
                          SfIconToggle(
                            icon: LucideIcons.square,
                            value: state.showBounds,
                            tooltip: l10n.a11yFrameBounds,
                            onPressed: controller.toggleBounds,
                          ),
                          SfIconToggle(
                            icon: LucideIcons.repeat,
                            value: state.loop,
                            tooltip: l10n.a11yLoop,
                            onPressed: controller.toggleLoop,
                          ),
                          SfIconToggle(
                            icon: LucideIcons.gauge,
                            value: state.speed != 100,
                            tooltip: l10n.a11ySpeed(state.speed),
                            onPressed: controller.nextSpeed,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: AppDimens.pillTouchHeight,
            child: Align(alignment: Alignment.centerRight, child: scope),
          ),
        ],
      ),
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({
    required this.frame,
    required this.image,
    required this.dark,
    required this.showBounds,
    this.onDrag,
  });

  final EditorFrame frame;
  final ui.Image? image;
  final bool dark;
  final bool showBounds;
  final ValueChanged<Offset>? onDrag;

  @override
  Widget build(BuildContext context) {
    final sf = context.sf;
    final onDrag = this.onDrag;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.radiusControl),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = FrameView.scaleFor(frame, constraints.biggest);
          return GestureDetector(
            onPanUpdate: onDrag == null
                ? null
                : (details) => onDrag(details.delta / scale),
            child: SfCheckerboard(
              dark: dark ? sf.stageDark : sf.checkerDark,
              light: dark ? sf.stageDark : sf.checkerLight,
              child: FrameView(
                frame: frame,
                image: image,
                boundsColor: showBounds
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }
}
