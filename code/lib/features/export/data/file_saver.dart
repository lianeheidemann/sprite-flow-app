import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';

/// Um arquivo guardado. [folder] é a pasta escolhida pelo app; `null` quando
/// foi a pessoa que escolheu.
typedef SavedFile = ({String? folder});

/// Guarda um arquivo. Devolve `null` se a pessoa desistir.
typedef FileSaver = Future<SavedFile?> Function(
  String name,
  ExportFormat format,
  Uint8List bytes,
);

/// O outro lado está em `MediaSaver.kt`.
const _media = MethodChannel('spriteflow/media');

/// Guarda na galeria ou nos downloads. Onde isso não é possível, como antes do
/// Android 10, abre a página de arquivos do sistema.
Future<SavedFile?> saveFile(
  String name,
  ExportFormat format,
  Uint8List bytes,
) async {
  final folder = await _saveToMedia(name, format, bytes);
  if (folder != null) return (folder: folder);
  final path = await FilePicker.saveFile(
    fileName: name,
    bytes: bytes,
    mimeType: format.mimeType,
    type: FileType.custom,
    allowedExtensions: [format.extension],
  );
  return path == null ? null : (folder: null);
}

Future<String?> _saveToMedia(
  String name,
  ExportFormat format,
  Uint8List bytes,
) async {
  try {
    return await _media.invokeMethod<String>('save', {
      'name': name,
      'mimeType': format.mimeType,
      'bytes': bytes,
    });
  } on MissingPluginException {
    return null;
  }
}
