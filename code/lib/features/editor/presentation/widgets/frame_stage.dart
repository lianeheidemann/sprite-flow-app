import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/domain/editor_frame.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_view.dart';

/// A área da imagem. Com [onDrag], arrastar move o quadro.
class FrameStage extends StatelessWidget {
  const FrameStage({
    super.key,
    required this.frame,
    required this.image,
    required this.dark,
    required this.showBounds,
    this.onDrag,
  });

  final EditorFrame frame;
  final ui.Image? image;
  final bool dark;
  final bool showBounds;
  final ValueChanged<Offset>? onDrag;

  @override
  Widget build(BuildContext context) {
    final sf = context.sf;
    final onDrag = this.onDrag;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.radiusControl),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = FrameView.scaleFor(frame, constraints.biggest);
          return GestureDetector(
            onPanUpdate: onDrag == null
                ? null
                : (details) => onDrag(details.delta / scale),
            child: SfCheckerboard(
              dark: dark ? sf.stageDark : sf.checkerDark,
              light: dark ? sf.stageDark : sf.checkerLight,
              child: FrameView(
                frame: frame,
                image: image,
                boundsColor: showBounds
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }
}
