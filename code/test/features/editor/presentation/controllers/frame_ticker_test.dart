import 'package:flutter_test/flutter_test.dart';
import 'package:spriteflow/features/editor/presentation/controllers/frame_ticker.dart';

void main() {
  /// Quadros que passaram pela tela, e quantas vezes a animação acabou.
  (FrameTicker, List<int>, int Function()) build(
    WidgetTester tester, {
    required bool loop,
  }) {
    final shown = <int>[];
    var finished = 0;
    final ticker = FrameTicker(
      vsync: tester,
      settings: () => (frameCount: 3, speed: 100, loop: loop),
      onFrame: (index) {
        if (shown.isEmpty || shown.last != index) shown.add(index);
      },
      onFinished: () => finished++,
    );
    addTearDown(ticker.dispose);
    return (ticker, shown, () => finished);
  }

  Future<void> run(WidgetTester tester, int milliseconds) async {
    for (var i = 0; i < milliseconds; i += 10) {
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  testWidgets('com repetição, dá a volta e não acaba', (tester) async {
    final (ticker, shown, finished) = build(tester, loop: true);
    ticker.start(1);
    // 12 quadros por segundo: um a cada 83 ms.
    await run(tester, 300);
    expect(shown, [1, 2, 0, 1]);
    expect(ticker.isPlaying, isTrue);
    expect(finished(), 0);
    ticker.stop();
  });

  testWidgets('sem repetição, para no último e avisa uma vez', (tester) async {
    final (ticker, shown, finished) = build(tester, loop: false);
    ticker.start(0);
    await run(tester, 500);
    expect(shown, [0, 1, 2]);
    expect(ticker.isPlaying, isFalse);
    expect(finished(), 1);

    // Dá para tocar de novo.
    ticker.start(0);
    await run(tester, 500);
    expect(shown, [0, 1, 2, 0, 1, 2]);
    expect(finished(), 2);
  });
}
