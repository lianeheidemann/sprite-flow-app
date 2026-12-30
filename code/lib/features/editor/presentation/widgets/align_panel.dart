import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/domain/frame_alignment.dart';
import 'package:spriteflow/features/editor/presentation/editor_controller.dart';

/// Aba "Alinhar". Fica aceso o alinhamento em que os quadros já estão.
class AlignPanel extends StatelessWidget {
  const AlignPanel({super.key, required this.state, required this.controller});

  final EditorState state;
  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);

    Widget option(FrameAlignment alignment, IconData icon, String tooltip) =>
        SfIconToggle(
          icon: icon,
          size: AppDimens.alignButtonSize,
          iconSize: AppDimens.alignIconSize,
          value: isAligned(state.alignTargets, alignment),
          tooltip: tooltip,
          onPressed: () => controller.align(alignment),
        );

    return Column(
      spacing: AppDimens.gapSm,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppDimens.gapMd,
          children: [
            option(
              FrameAlignment.left,
              LucideIcons.alignStartVertical,
              l10n.a11yAlignLeft,
            ),
            option(
              FrameAlignment.centerX,
              LucideIcons.alignCenterVertical,
              l10n.a11yAlignCenterX,
            ),
            option(
              FrameAlignment.right,
              LucideIcons.alignEndVertical,
              l10n.a11yAlignRight,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppDimens.gapMd,
          children: [
            option(
              FrameAlignment.top,
              LucideIcons.alignStartHorizontal,
              l10n.a11yAlignTop,
            ),
            option(
              FrameAlignment.centerY,
              LucideIcons.alignCenterHorizontal,
              l10n.a11yAlignCenterY,
            ),
            option(
              FrameAlignment.bottom,
              LucideIcons.alignEndHorizontal,
              l10n.a11yAlignBottom,
            ),
          ],
        ),
      ],
    );
  }
}
