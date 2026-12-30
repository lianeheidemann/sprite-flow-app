import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:spriteflow/features/editor/domain/editor_frame.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_view.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';
import 'package:spriteflow/features/grid/domain/sprite_slicer.dart';

/// Todos os quadros, na mesma disposição da folha exportada.
class SheetView extends StatelessWidget {
  const SheetView({super.key, required this.frames, required this.images});

  final List<EditorFrame> frames;
  final Map<SpriteFrame, ui.Image> images;

  @override
  Widget build(BuildContext context) {
    final (:columns, :rows) = sheetLayout(frames.length);
    final canvas = canvasOf(frames);
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.min(
          constraints.maxWidth / (columns * canvas.width),
          constraints.maxHeight / (rows * canvas.height),
        );
        final width = canvas.width * scale;
        final height = canvas.height * scale;
        final left = (constraints.maxWidth - width * columns) / 2;
        final top = (constraints.maxHeight - height * rows) / 2;
        return Stack(
          children: [
            for (final (i, frame) in frames.indexed)
              Positioned(
                left: left + i % columns * width,
                top: top + i ~/ columns * height,
                width: width,
                height: height,
                child: FrameView(frame: frame, image: images[frame.source]),
              ),
          ],
        );
      },
    );
  }
}
