import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/domain/editor_frame.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';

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
            _position(
              l10n.editorPositionX,
              frame.x,
              (x) => controller.setPosition(x: x),
            ),
            _position(
              l10n.editorPositionY,
              frame.y,
              (y) => controller.setPosition(y: y),
            ),
          ],
        ),
        for (final (label, value, max, onChanged) in [
          (
            l10n.commonSpacing,
            frame.spacing,
            math.min(halfWidth, halfHeight),
            (int v) => controller.setTrim(spacing: v),
          ),
          (
            l10n.commonTop,
            frame.top,
            halfHeight,
            (int v) => controller.setTrim(top: v),
          ),
          (
            l10n.commonBottom,
            frame.bottom,
            halfHeight,
            (int v) => controller.setTrim(bottom: v),
          ),
          (
            l10n.commonRight,
            frame.right,
            halfWidth,
            (int v) => controller.setTrim(right: v),
          ),
          (
            l10n.commonLeft,
            frame.left,
            halfWidth,
            (int v) => controller.setTrim(left: v),
          ),
        ])
          SfPixelSlider(
            label: label,
            value: value,
            max: max,
            onChanged: onChanged,
            steppers: true,
          ),
      ],
    );
  }

  Widget _position(String label, int value, ValueChanged<int> onChanged) =>
      Expanded(
        child: SfStepper(
          label: label,
          value: '$value px',
          expandValue: true,
          onDecrement: () => onChanged(value - 1),
          onIncrement: () => onChanged(value + 1),
        ),
      );
}
