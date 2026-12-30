/// Quadros por segundo com a velocidade em 100%.
const playbackFps = 12;

/// Velocidade da animação, em porcentagem. O passo sempre dá um número inteiro
/// de quadros por segundo.
const minPlaybackSpeed = 25;
const maxPlaybackSpeed = 200;
const playbackSpeedStep = 25;

/// Anda pelos quadros conforme o tempo passa. A velocidade pode mudar no meio.
class PlaybackClock {
  PlaybackClock({required int start}) : _position = start.toDouble();

  double _position;

  /// Avança [elapsed] e devolve o quadro da vez. Sem [loop], para no último e
  /// `finished` vira `true`.
  ({int index, bool finished}) advance(
    Duration elapsed, {
    required int frameCount,
    required int speed,
    required bool loop,
  }) {
    _position +=
        elapsed.inMicroseconds /
        Duration.microsecondsPerSecond *
        playbackFps *
        speed /
        100;
    if (_position >= frameCount) {
      if (!loop) return (index: frameCount - 1, finished: true);
      _position %= frameCount;
    }
    return (index: _position.floor(), finished: false);
  }
}
