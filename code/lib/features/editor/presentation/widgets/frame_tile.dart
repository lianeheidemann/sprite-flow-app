import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/features/editor/domain/editor_frame.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_view.dart';

/// Miniatura numerada de um quadro.
class FrameTile extends StatelessWidget {
  const FrameTile({
    super.key,
    required this.number,
    required this.frame,
    required this.image,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final int number;
  final EditorFrame frame;
  final ui.Image? image;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: AppL10n.of(context).editorFrame(number),
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Material(
        color: selected ? context.sf.selected : context.sf.surfaceInput,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusControl),
          side: BorderSide(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: SizedBox(
            width: AppDimens.frameTileWidth,
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.gapXs),
              child: Column(
                children: [
                  Text(
                    '$number',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: selected ? theme.colorScheme.onSurface : null,
                    ),
                  ),
                  Expanded(
                    child: FrameView(frame: frame, image: image),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
