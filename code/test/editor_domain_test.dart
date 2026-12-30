import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/editor/domain/editor_frame.dart';
import 'package:spriteflow/features/editor/domain/frame_alignment.dart';
import 'package:spriteflow/features/editor/domain/playback_clock.dart';
import 'package:spriteflow/features/grid/data/image_sprite_slicer.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/domain/sprite_slicer.dart';

/// Quadro 20 x 10 com um sprite de 4 x 2 em (3, 5).
EditorFrame _frame() {
  final mask = Uint8List(20 * 10);
  for (var y = 5; y < 7; y++) {
    for (var x = 3; x < 7; x++) {
      mask[y * 20 + x] = 1;
    }
  }
  return EditorFrame(
    id: 1,
    source: SpriteFrame(
      index: 0,
      width: 20,
      height: 10,
      pngBytes: Uint8List(0),
      contentMask: mask,
    ),
  );
}

void main() {
  test('alinhar usa os pixels visíveis e mexe em um eixo só', () {
    final frame = _frame().movedTo(x: 2, y: 1);
    PixelRect to(FrameAlignment a) => alignFrame(frame, a).spriteBounds!;

    expect(to(FrameAlignment.left), (left: 0, top: 6, width: 4, height: 2));
    expect(to(FrameAlignment.centerX), (left: 8, top: 6, width: 4, height: 2));
    expect(to(FrameAlignment.right), (left: 16, top: 6, width: 4, height: 2));
    expect(to(FrameAlignment.top), (left: 5, top: 0, width: 4, height: 2));
    expect(to(FrameAlignment.centerY), (left: 5, top: 4, width: 4, height: 2));
    expect(to(FrameAlignment.bottom), (left: 5, top: 8, width: 4, height: 2));
  });

  test('sabe quando o quadro já está alinhado', () {
    final frame = _frame();
    for (final alignment in FrameAlignment.values) {
      expect(isAligned([frame], alignment), isFalse);
      expect(isAligned([alignFrame(frame, alignment)], alignment), isTrue);
    }
    expect(
      isAligned([
        alignFrame(frame, FrameAlignment.left),
        frame,
      ], FrameAlignment.left),
      isFalse,
    );
  });

  test('esconder um lado muda o sprite visível', () {
    final frame = _frame().trimmed(left: 5);
    expect(frame.visible, (left: 5, top: 0, width: 15, height: 10));
    expect(frame.spriteBounds, (left: 5, top: 5, width: 2, height: 2));

    // Tudo escondido: não há o que alinhar.
    final empty = frame.trimmed(left: 10);
    expect(empty.spriteBounds, isNull);
    expect(alignFrame(empty, FrameAlignment.left), same(empty));
  });

  test('os lados nunca escondem o quadro inteiro', () {
    final frame = _frame()
        .trimmed(spacing: 99)
        .trimmed(top: 99)
        .trimmed(bottom: 99)
        .trimmed(left: 99)
        .trimmed(right: 99);
    expect(frame.visible.width, greaterThan(0));
    expect(frame.visible.height, greaterThan(0));
    expect(_frame().trimmed(top: -3).top, 0);
  });

  test('a reprodução anda a 12 quadros por segundo e dá a volta', () {
    final clock = PlaybackClock(start: 0);
    ({int index, bool finished}) after(int ms, {int speed = 100}) =>
        clock.advance(
          Duration(milliseconds: ms),
          frameCount: 6,
          speed: speed,
          loop: true,
        );
    expect(after(250).index, 3);
    expect(after(300).index, 0);
    expect(after(300, speed: 50).index, 2);
  });

  test('sem repetir, a reprodução para no último quadro', () {
    final end = PlaybackClock(start: 0).advance(
      const Duration(seconds: 5),
      frameCount: 6,
      speed: 100,
      loop: false,
    );
    expect(end, (index: 5, finished: true));
  });

  test('o recorte sabe onde está o sprite, mesmo com fundo opaco', () async {
    for (final background in [
      img.ColorRgba8(0, 0, 0, 0),
      img.ColorRgba8(200, 200, 200, 255),
    ]) {
      final sheet = img.Image(width: 40, height: 10, numChannels: 4)
        ..clear(background);
      img.fillRect(
        sheet,
        x1: 23,
        y1: 4,
        x2: 26,
        y2: 5,
        color: img.ColorRgba8(255, 0, 0, 255),
      );
      final frames = await const ImageSpriteSlicer().slice(
        img.encodePng(sheet),
        const SliceSpec(columns: 2, rows: 1),
      );
      expect(EditorFrame(id: 0, source: frames[0]).spriteBounds, isNull);
      expect(EditorFrame(id: 1, source: frames[1]).spriteBounds, (
        left: 3,
        top: 4,
        width: 4,
        height: 2,
      ));
    }
  });
}
