/// O que as outras partes do app podem usar da etapa do editor.
library;

export 'package:spriteflow/features/editor/editor_domain.dart';
export 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart'
    show editorControllerProvider;
export 'package:spriteflow/features/editor/presentation/controllers/frame_images.dart'
    show frameImagesProvider;
export 'package:spriteflow/features/editor/presentation/controllers/frame_ticker.dart';
export 'package:spriteflow/features/editor/presentation/editor_page.dart';
export 'package:spriteflow/features/editor/presentation/widgets/frame_view.dart';
export 'package:spriteflow/features/editor/presentation/widgets/no_frames.dart';
