import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/grid/domain/slice_spec.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_controller.dart';
import 'package:spriteflow/features/import/import.dart';

/// "Ajustar", recolhível: margem, espaçamento e cada lado da grade.
class AdjustCard extends ConsumerStatefulWidget {
  const AdjustCard({super.key, required this.sheet, required this.spec});

  final SpriteSheet sheet;
  final SliceSpec spec;

  @override
  ConsumerState<AdjustCard> createState() => _AdjustCardState();
}

class _AdjustCardState extends ConsumerState<AdjustCard> {
  var _open = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final controller = ref.read(gridControllerProvider.notifier);
    final AdjustCard(:sheet, :spec) = widget;
    // Metade da folha: o maior valor que a detecção pode dar a uma borda.
    final halfWidth = sheet.width ~/ 2;
    final halfHeight = sheet.height ~/ 2;

    return SfCard(
      title: l10n.gridAdjust,
      trailing: IconButton(
        onPressed: () => setState(() => _open = !_open),
        icon: Icon(_open ? LucideIcons.chevronUp : LucideIcons.chevronDown),
        iconSize: AppDimens.collapseIconSize,
        color: context.sf.onSurfaceMuted,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(
          width: AppDimens.collapseButtonSize,
          height: AppDimens.collapseButtonSize,
        ),
      ),
      child: !_open
          ? const SizedBox.shrink()
          : Column(
              children: [
                for (final (label, value, max, onChanged) in [
                  (
                    l10n.gridMargin,
                    spec.margin,
                    math.min(halfWidth, halfHeight),
                    controller.setMargin,
                  ),
                  (
                    l10n.commonSpacing,
                    math.max(spec.spacingX, spec.spacingY),
                    spec.maxSpacingIn(sheet.width, sheet.height),
                    controller.setSpacing,
                  ),
                  (
                    l10n.commonRight,
                    spec.insetRight,
                    halfWidth,
                    controller.setInsetRight,
                  ),
                  (
                    l10n.commonLeft,
                    spec.insetLeft,
                    halfWidth,
                    controller.setInsetLeft,
                  ),
                  (
                    l10n.commonTop,
                    spec.insetTop,
                    halfHeight,
                    controller.setInsetTop,
                  ),
                  (
                    l10n.commonBottom,
                    spec.insetBottom,
                    halfHeight,
                    controller.setInsetBottom,
                  ),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppDimens.gapMd),
                    child: SfPixelSlider(
                      label: label,
                      value: value,
                      max: max,
                      onChanged: onChanged,
                    ),
                  ),
              ],
            ),
    );
  }
}
