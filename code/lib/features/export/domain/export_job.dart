import 'package:spriteflow/features/editor/editor_domain.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';

/// Tudo o que é preciso para gerar o arquivo.
typedef ExportJob = ({
  List<EditorFrame> frames,
  ExportFormat format,
  double scale,
  int fps,
  bool loop,
});
