import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';
import 'package:spriteflow/features/editor/presentation/controllers/frame_ticker.dart';

/// A reprodução no editor. O valor é o quadro da vez, ou `null` quando está
/// parada.
class EditorPlayback extends ValueNotifier<int?> {
  EditorPlayback({
    required TickerProvider vsync,
    required this.readState,
    required this.select,
  }) : super(null) {
    _ticker = FrameTicker(
      vsync: vsync,
      settings: () {
        final state = readState();
        return (
          frameCount: state.frames.length,
          speed: state.speed,
          loop: state.loop,
        );
      },
      onFrame: (index) => value = index,
      onFinished: pause,
    );
  }

  final EditorState Function() readState;
  final ValueChanged<int> select;

  late final FrameTicker _ticker;

  bool get isPlaying => value != null;

  void toggle() => isPlaying ? pause() : play();

  void play() {
    final state = readState();
    // Sem repetição, dar play no fim recomeça.
    final atEnd = !state.loop && state.selectedIndex == state.frames.length - 1;
    _ticker.start(atEnd ? 0 : state.selectedIndex);
  }

  /// Para e seleciona o quadro que está na tela: o que se vê é o que se edita.
  void pause() {
    final index = value;
    if (index == null) return;
    _ticker.stop();
    value = null;
    select(math.min(index, readState().frames.length - 1));
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
