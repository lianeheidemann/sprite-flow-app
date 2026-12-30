import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/features/editor/domain/playback_clock.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_view.dart';
import 'package:spriteflow/features/export/data/animation_exporter.dart';
import 'package:spriteflow/features/grid/domain/sprite_slicer.dart';

/// A animação tocando como no arquivo. Sem repetição, para no último quadro, e
/// um toque recomeça.
class AnimationPlayer extends StatefulWidget {
  const AnimationPlayer({super.key, required this.job, required this.images});

  final ExportJob job;
  final Map<SpriteFrame, ui.Image> images;

  @override
  State<AnimationPlayer> createState() => _AnimationPlayerState();
}

class _AnimationPlayerState extends State<AnimationPlayer>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  var _clock = PlaybackClock(start: 0);
  var _lastTick = Duration.zero;
  var _index = 0;

  @override
  void initState() {
    super.initState();
    if (widget.job.frames.length > 1) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final now = _clock.advance(
      elapsed - _lastTick,
      frameCount: widget.job.frames.length,
      speed: widget.job.fps * 100 ~/ playbackFps,
      loop: widget.job.loop,
    );
    _lastTick = elapsed;
    if (now.finished) _ticker.stop();
    if (now.index != _index) setState(() => _index = now.index);
  }

  void _replay() {
    if (_ticker.isActive || widget.job.frames.length < 2) return;
    _clock = PlaybackClock(start: 0);
    _lastTick = Duration.zero;
    setState(() => _index = 0);
    _ticker.start();
  }

  @override
  Widget build(BuildContext context) {
    final frames = widget.job.frames;
    final frame = frames[_index.clamp(0, frames.length - 1)];
    return Semantics(
      label: AppL10n.of(context).a11yPlay,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _replay,
        child: FrameView(frame: frame, image: widget.images[frame.source]),
      ),
    );
  }
}
