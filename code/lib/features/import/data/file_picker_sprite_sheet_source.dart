import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet_source.dart';

/// Seletor nativo de arquivos, filtrado em PNG e JPG.
///
/// Usa `file_picker` em vez de `image_picker` porque o fluxo de galeria pode
/// recomprimir a imagem e descartar o canal alfa — fatal para uma sprite sheet.
class FilePickerSpriteSheetSource implements SpriteSheetSource {
  const FilePickerSpriteSheetSource();

  @override
  Future<SpriteSheet?> pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg'],
    );
    if (file == null) return null; // usuário cancelou

    final Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } on Object catch (e) {
      throw SpriteSheetException(SpriteSheetErrorKind.leituraFalhou, e);
    }

    final (width, height) = await decodeImageSize(bytes);
    return SpriteSheet(
      name: file.name,
      bytes: bytes,
      width: width,
      height: height,
      path: file.path,
    );
  }
}

/// Lê largura e altura da imagem, já na orientação em que ela aparece.
///
/// O decode roda no codec do engine, fora da thread da UI, e a imagem é
/// descartada logo em seguida — aqui só interessam as dimensões.
Future<(int, int)> decodeImageSize(Uint8List bytes) async {
  final ui.Codec codec;
  try {
    codec = await ui.instantiateImageCodec(bytes);
  } on Object catch (e) {
    throw SpriteSheetException(SpriteSheetErrorKind.naoEhImagem, e);
  }
  try {
    final frame = await codec.getNextFrame();
    try {
      return (frame.image.width, frame.image.height);
    } finally {
      frame.image.dispose();
    }
  } finally {
    codec.dispose();
  }
}
