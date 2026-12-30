import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:spriteflow/features/editor/domain/editor_frame.dart';
import 'package:spriteflow/features/export/data/animation_exporter.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';
import 'package:spriteflow/features/grid/domain/sprite_slicer.dart';

const _colors = [(255, 0, 0), (0, 255, 0), (0, 0, 255)];

/// Quadros de 20 × 12, transparentes, com um quadrado de 4 px em (2, 3), cada
/// um de uma cor.
List<EditorFrame> _frames() => [
  for (final (i, (r, g, b)) in _colors.indexed)
    EditorFrame(
      id: i,
      source: SpriteFrame(
        index: i,
        width: 20,
        height: 12,
        pngBytes: img.encodePng(
          img.fillRect(
            img.Image(width: 20, height: 12, numChannels: 4),
            x1: 2,
            y1: 3,
            x2: 5,
            y2: 6,
            color: img.ColorRgba8(r, g, b, 255),
          ),
        ),
      ),
    ),
];

Future<Uint8List> _export(
  ExportFormat format, {
  List<EditorFrame>? frames,
  double scale = 1,
  int fps = 12,
  bool loop = true,
}) => exportAnimation((
  frames: frames ?? _frames(),
  format: format,
  scale: scale,
  fps: fps,
  loop: loop,
));

(int, int, int, int) _at(img.Image image, int x, int y) {
  final p = image.getPixel(x, y);
  return (p.r.toInt(), p.g.toInt(), p.b.toInt(), p.a.toInt());
}

/// Cada quadro com a sua cor no quadrado e transparente fora dele. Se um
/// quadro ficasse por baixo do seguinte, o fundo não seria transparente.
void _expectFrames(List<img.Image> frames) {
  expect(frames, hasLength(3));
  for (final (i, frame) in frames.indexed) {
    final (r, g, b) = _colors[i];
    expect((frame.width, frame.height), (20, 12));
    expect(_at(frame, 3, 4), (r, g, b, 255), reason: 'quadro $i');
    expect(_at(frame, 10, 8).$4, 0, reason: 'fundo do quadro $i');
  }
}

void main() {
  for (final (format, decode) in <(ExportFormat, img.Decoder)>[
    (ExportFormat.gif, img.GifDecoder()),
    (ExportFormat.apng, img.PngDecoder()),
    (ExportFormat.webp, img.WebPDecoder()),
  ]) {
    test('${format.name}: quadros, duração e repetição', () async {
      final animation = decode.decode(await _export(format))!;
      _expectFrames(animation.frames);
      expect(animation.loopCount, 0);
      // 3 quadros a 12 por segundo.
      final total = animation.frames.fold(0, (t, f) => t + f.frameDuration);
      expect(total, 250);
    });
  }

  test('sem repetição, o GIF não leva o bloco que manda repetir', () async {
    final gif = await _export(ExportFormat.gif, loop: false);
    expect(String.fromCharCodes(gif), isNot(contains('NETSCAPE')));
    _expectFrames(img.decodeGif(gif)!.frames);

    expect(
      img.decodeWebP(await _export(ExportFormat.webp, loop: false))!.loopCount,
      1,
    );
  });

  test('a folha traz os quadros em ordem, por linhas', () async {
    final sheet = img.decodePng(await _export(ExportFormat.spriteSheet))!;
    expect((sheet.width, sheet.height), (40, 24));
    expect(_at(sheet, 3, 4), (255, 0, 0, 255));
    expect(_at(sheet, 23, 4), (0, 255, 0, 255));
    expect(_at(sheet, 3, 16), (0, 0, 255, 255));
    expect(_at(sheet, 23, 16).$4, 0);
  });

  test('o ZIP traz um PNG por quadro, numerados', () async {
    final zip = ZipDecoder().decodeBytes(await _export(ExportFormat.pngZip));
    expect(
      [for (final f in zip.files) f.name],
      ['frame_01.png', 'frame_02.png', 'frame_03.png'],
    );
    _expectFrames([for (final f in zip.files) img.decodePng(f.readBytes()!)!]);
  });

  test('os ajustes do editor valem no arquivo', () async {
    final frames = _frames();
    // Esconde 1 px da esquerda do quadrado e o move 15 para a direita: sobram
    // as colunas 18 e 19.
    frames[0] = frames[0].trimmed(left: 3).movedTo(x: 15, y: 2);
    final sheet = img.decodePng(
      await _export(ExportFormat.spriteSheet, frames: frames),
    )!;
    expect(_at(sheet, 17, 6).$4, 0);
    expect(_at(sheet, 18, 5), (255, 0, 0, 255));
    expect(_at(sheet, 19, 8), (255, 0, 0, 255));
    // O que sai da área não invade o quadro vizinho.
    expect(_at(sheet, 20, 6).$4, 0);
  });

  test('ampliar mantém a borda nítida; reduzir não escurece a cor', () async {
    final big = img.decodePng(
      await _export(ExportFormat.spriteSheet, scale: 3),
    )!;
    expect((big.width, big.height), (120, 72));
    expect(_at(big, 6, 9), (255, 0, 0, 255));
    expect(_at(big, 5, 9).$4, 0);

    final small = img.decodePng(
      await _export(ExportFormat.spriteSheet, scale: 0.5),
    )!;
    expect((small.width, small.height), (20, 12));
    // Metade da área é do quadrado: meia opacidade, a mesma cor.
    expect(_at(small, 1, 1), (255, 0, 0, 128));
  });

  test('um GIF com mais de 256 cores continua parecido', () async {
    final image = img.Image(width: 64, height: 64, numChannels: 4);
    for (final p in image) {
      p.setRgba(p.x * 4, p.y * 4, 128, p.x < 8 ? 0 : 255);
    }
    final frame = EditorFrame(
      id: 0,
      source: SpriteFrame(
        index: 0,
        width: 64,
        height: 64,
        pngBytes: img.encodePng(image),
      ),
    );
    final gif = img.decodeGif(
      await _export(ExportFormat.gif, frames: [frame]),
    )!;
    expect(_at(gif, 2, 30).$4, 0);
    for (final (x, y) in [(10, 5), (30, 30), (60, 60), (20, 50)]) {
      final (r, g, b, a) = _at(gif, x, y);
      expect(a, 255);
      expect(r, closeTo(x * 4, 24));
      expect(g, closeTo(y * 4, 24));
      expect(b, closeTo(128, 24));
    }
  });

  test('a escala para no que cabe na memória', () {
    const small = (width: 159, height: 258);
    expect(maxScaleFor(small, 16), greaterThan(3));
    const huge = (width: 4096, height: 4096);
    final scale = maxScaleFor(huge, 16);
    final out = outputSize(huge, scale);
    expect(out.width * out.height * 16, lessThanOrEqualTo(64 * 1024 * 1024));
  });

  test('o nome do arquivo perde o que o sistema não aceita', () {
    expect(safeFileName('a/b:c?', fallback: 'x'), 'a_b_c_');
    expect(safeFileName('  .. ', fallback: 'x'), 'x');
    expect(safeFileName('Borboleta azul ç', fallback: 'x'), 'Borboleta azul ç');
  });
}
