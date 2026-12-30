import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/editor/editor_domain.dart';

/// Os formatos de saída, na ordem em que aparecem na tela.
enum ExportFormat {
  gif('gif', 'image/gif'),
  apng('png', 'image/png'),
  spriteSheet('png', 'image/png'),
  pngZip('zip', 'application/zip'),
  webp('webp', 'image/webp');

  const ExportFormat(this.extension, this.mimeType);

  final String extension;
  final String mimeType;

  /// Se o arquivo é uma animação. Os outros guardam os quadros parados.
  bool get isAnimated => switch (this) {
    gif || apng || webp => true,
    spriteSheet || pngZip => false,
  };
}

/// O que a pessoa escolhe na tela de exportar.
@immutable
class ExportSettings {
  const ExportSettings({
    required this.fileName,
    this.format = ExportFormat.gif,
    this.scale = 1,
  });

  /// Sem a extensão, que vem do formato.
  final String fileName;
  final ExportFormat format;

  /// 1 mantém o tamanho dos quadros.
  final double scale;

  ExportSettings copyWith({
    String? fileName,
    ExportFormat? format,
    double? scale,
  }) => ExportSettings(
    fileName: fileName ?? this.fileName,
    format: format ?? this.format,
    scale: scale ?? this.scale,
  );
}

/// A área da animação: cabe o maior quadro.
PixelSize canvasOf(List<EditorFrame> frames) => (
  width: frames.fold(1, (max, f) => math.max(max, f.width)),
  height: frames.fold(1, (max, f) => math.max(max, f.height)),
);

/// Colunas e linhas da folha exportada: o mais perto possível de um quadrado.
({int columns, int rows}) sheetLayout(int frameCount) {
  final columns = math.sqrt(math.max(1, frameCount)).ceil();
  return (columns: columns, rows: (frameCount / columns).ceil());
}

/// O tamanho da folha com [frameCount] quadros de tamanho [frame].
PixelSize sheetSize(PixelSize frame, int frameCount) {
  final (:columns, :rows) = sheetLayout(frameCount);
  return (width: frame.width * columns, height: frame.height * rows);
}

const _maxSide = 8192;

/// Soma dos pixels de todos os quadros. Acima disso, faltaria memória em
/// celulares simples.
const _maxPixels = 64 * 1024 * 1024;

/// A maior escala que dá para gerar com segurança.
double maxScaleFor(PixelSize canvas, int frameCount) => math.min(
  _maxSide / math.max(canvas.width, canvas.height),
  math.sqrt(_maxPixels / (canvas.width * canvas.height * frameCount)),
);

/// O tamanho de cada quadro na saída.
PixelSize outputSize(PixelSize canvas, double scale) => (
  width: math.max(1, (canvas.width * scale).round()),
  height: math.max(1, (canvas.height * scale).round()),
);

/// [name] sem o que os sistemas de arquivos não aceitam. Vazio vira
/// [fallback].
String safeFileName(String name, {required String fallback}) {
  final safe = name
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '_')
      .replaceAll(RegExp(r'^[. ]+|[. ]+$'), '');
  return safe.isEmpty ? fallback : safe;
}
