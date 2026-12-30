import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/domain/editor_frame.dart';
import 'package:spriteflow/features/editor/presentation/editor_controller.dart';

/// Aba "Mover": posição e bordas do quadro selecionado, e só dele.
class MovePanel extends StatelessWidget {
  const MovePanel({super.key, required this.frame, required this.controller});

  final EditorFrame frame;
  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final halfWidth = frame.width ~/ 2;
    final halfHeight = frame.height ~/ 2;

    return Column(
      spacing: AppDimens.gapSm,
      children: [
        Row(
          spacing: AppDimens.gapMd,
          children: [
            Expanded(
              child: SfStepper(
                label: l10n.editorPositionX,
                value: '${frame.x} px',
                expandValue: true,
                onDecrement: () => controller.setPosition(x: frame.x - 1),
                onIncrement: () => controller.setPosition(x: frame.x + 1),
              ),
            ),
            Expanded(
              child: SfStepper(
                label: l10n.editorPositionY,
                value: '${frame.y} px',
                expandValue: true,
                onDecrement: () => controller.setPosition(y: frame.y - 1),
                onIncrement: () => controller.setPosition(y: frame.y + 1),
              ),
            ),
          ],
        ),
        _slider(
          l10n.commonSpacing,
          frame.spacing,
          math.min(halfWidth, halfHeight),
          (v) => controller.setTrim(spacing: v),
        ),
        _slider(
          l10n.commonTop,
          frame.top,
          halfHeight,
          (v) => controller.setTrim(top: v),
        ),
        _slider(
          l10n.commonBottom,
          frame.bottom,
          halfHeight,
          (v) => controller.setTrim(bottom: v),
        ),
        _slider(
          l10n.commonRight,
          frame.right,
          halfWidth,
          (v) => controller.setTrim(right: v),
        ),
        _slider(
          l10n.commonLeft,
          frame.left,
          halfWidth,
          (v) => controller.setTrim(left: v),
        ),
      ],
    );
  }

  Widget _slider(
    String label,
    int value,
    int max,
    ValueChanged<int> onChanged,
  ) => SfSliderRow(
    label: label,
    value: value.toDouble(),
    max: math.max(1, max).toDouble(),
    onChanged: (v) => onChanged(v.round()),
    onDecrement: () => onChanged(value - 1),
    onIncrement: () => onChanged(math.min(value + 1, max)),
  );
}
