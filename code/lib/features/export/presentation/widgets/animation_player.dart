import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/features/editor/editor.dart';
import 'package:spriteflow/features/export/domain/export_job.dart';
import 'package:spriteflow/features/grid/grid.dart';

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
  late final _ticker = FrameTicker(
    vsync: this,
    settings: () => (
      frameCount: widget.job.frames.length,
      speed: widget.job.fps * 100 ~/ playbackFps,
      loop: widget.job.loop,
    ),
    onFrame: (index) {
      if (index != _index) setState(() => _index = index);
    },
  );
  var _index = 0;

  @override
  void initState() {
    super.initState();
    _play();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _play() {
    if (_ticker.isPlaying || widget.job.frames.length < 2) return;
    _ticker.start(0);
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
        onTap: _play,
        child: FrameView(frame: frame, image: widget.images[frame.source]),
      ),
    );
  }
}
