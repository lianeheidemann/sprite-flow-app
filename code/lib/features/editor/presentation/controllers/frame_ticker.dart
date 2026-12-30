import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:spriteflow/features/editor/domain/playback_clock.dart';

/// Como a animação toca neste momento.
typedef PlaybackSettings = ({int frameCount, int speed, bool loop});

/// Toca a animação na tela: a cada atualização, diz qual é o quadro da vez.
///
/// Sem repetição, para sozinho no último quadro e chama [onFinished].
class FrameTicker {
  FrameTicker({
    required TickerProvider vsync,
    required this.settings,
    required this.onFrame,
    this.onFinished,
  }) {
    _ticker = vsync.createTicker(_onTick);
  }

  /// Lido a cada atualização, porque pode mudar durante a reprodução.
  final PlaybackSettings Function() settings;
  final ValueChanged<int> onFrame;
  final VoidCallback? onFinished;

  late final Ticker _ticker;
  var _clock = PlaybackClock(start: 0);
  var _lastTick = Duration.zero;

  bool get isPlaying => _ticker.isActive;

  /// Começa do quadro [index].
  void start(int index) {
    _ticker.stop();
    _clock = PlaybackClock(start: index);
    _lastTick = Duration.zero;
    onFrame(index);
    _ticker.start();
  }

  void stop() => _ticker.stop();

  void dispose() => _ticker.dispose();

  void _onTick(Duration elapsed) {
    final (:frameCount, :speed, :loop) = settings();
    final now = _clock.advance(
      elapsed - _lastTick,
      frameCount: frameCount,
      speed: speed,
      loop: loop,
    );
    _lastTick = elapsed;
    if (now.finished) stop();
    onFrame(now.index);
    if (now.finished) onFinished?.call();
  }
}
