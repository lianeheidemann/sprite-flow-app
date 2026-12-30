import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/domain/frame_alignment.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';

/// Aba "Alinhar". Fica aceso o alinhamento em que os quadros já estão.
class AlignPanel extends StatelessWidget {
  const AlignPanel({super.key, required this.state, required this.controller});

  final EditorState state;
  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);

    // Uma linha para cada eixo.
    final rows = [
      [
        (
          FrameAlignment.left,
          LucideIcons.alignStartVertical,
          l10n.a11yAlignLeft,
        ),
        (
          FrameAlignment.centerX,
          LucideIcons.alignCenterVertical,
          l10n.a11yAlignCenterX,
        ),
        (
          FrameAlignment.right,
          LucideIcons.alignEndVertical,
          l10n.a11yAlignRight,
        ),
      ],
      [
        (
          FrameAlignment.top,
          LucideIcons.alignStartHorizontal,
          l10n.a11yAlignTop,
        ),
        (
          FrameAlignment.centerY,
          LucideIcons.alignCenterHorizontal,
          l10n.a11yAlignCenterY,
        ),
        (
          FrameAlignment.bottom,
          LucideIcons.alignEndHorizontal,
          l10n.a11yAlignBottom,
        ),
      ],
    ];

    return Column(
      spacing: AppDimens.gapSm,
      children: [
        for (final row in rows)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppDimens.gapMd,
            children: [
              for (final (alignment, icon, tooltip) in row)
                SfIconToggle(
                  icon: icon,
                  size: AppDimens.alignButtonSize,
                  iconSize: AppDimens.alignIconSize,
                  value: isAligned(state.alignTargets, alignment),
                  tooltip: tooltip,
                  onPressed: () => controller.align(alignment),
                ),
            ],
          ),
      ],
    );
  }
}
