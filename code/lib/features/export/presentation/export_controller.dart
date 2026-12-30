import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/features/editor/domain/playback_clock.dart';
import 'package:spriteflow/features/editor/presentation/editor_controller.dart';
import 'package:spriteflow/features/export/data/animation_exporter.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';
import 'package:spriteflow/features/import/presentation/import_controller.dart';

/// As escolhas da tela de exportar. Recomeçam quando a folha muda.
class ExportController extends Notifier<ExportSettings> {
  @override
  ExportSettings build() {
    ref.watch(importControllerProvider);
    final number = 100000 + math.Random().nextInt(900000);
    return ExportSettings(fileName: 'SpriteFlow_$number');
  }

  void setFormat(ExportFormat format) => state = state.copyWith(format: format);

  void setScale(double scale) => state = state.copyWith(scale: scale);

  void setFileName(String name) => state = state.copyWith(fileName: name);
}

final exportControllerProvider =
    NotifierProvider<ExportController, ExportSettings>(ExportController.new);

/// O que será gerado: os quadros como estão no editor e as escolhas da tela.
/// O nome fica de fora, porque mudá-lo não muda o conteúdo do arquivo.
final exportJobProvider = Provider.autoDispose<ExportJob>((ref) {
  final editor = ref.watch(
    editorControllerProvider.select(
      (s) => (frames: s.frames, speed: s.speed, loop: s.loop),
    ),
  );
  final settings = ref.watch(
    exportControllerProvider.select((s) => (format: s.format, scale: s.scale)),
  );
  return (
    frames: editor.frames,
    format: settings.format,
    scale: math.min(
      settings.scale,
      maxScaleFor(canvasOf(editor.frames), math.max(1, editor.frames.length)),
    ),
    fps: playbackFps * editor.speed ~/ 100,
    loop: editor.loop,
  );
});

/// O nome com que o arquivo será salvo.
final exportFileNameProvider = Provider.autoDispose<String>((ref) {
  final settings = ref.watch(exportControllerProvider);
  final name = safeFileName(settings.fileName, fallback: 'SpriteFlow');
  return '$name.${settings.format.extension}';
});

/// Quem gera o arquivo. Os testes trocam por um dublê.
final animationExporterProvider =
    Provider<Future<Uint8List> Function(ExportJob)>((ref) => exportAnimation);

/// O arquivo pronto. Começa a ser gerado quando a pré-visualização abre.
final exportFileProvider = FutureProvider.autoDispose<Uint8List>(
  (ref) => ref.watch(animationExporterProvider)(ref.watch(exportJobProvider)),
  // Quem decide tentar de novo é a pessoa.
  retry: (_, _) => null,
);

/// Guarda um arquivo onde a pessoa escolher. Devolve `false` se ela desistir.
typedef FileSaver = Future<bool> Function(
  String name,
  ExportFormat format,
  Uint8List bytes,
);

final fileSaverProvider = Provider<FileSaver>(
  (ref) => (name, format, bytes) async {
    final saved = await FilePicker.saveFile(
      fileName: name,
      bytes: bytes,
      mimeType: format.mimeType,
      type: FileType.custom,
      allowedExtensions: [format.extension],
    );
    return saved != null;
  },
);
