import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/grid/domain/grid_detector.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_controller.dart';
import 'package:spriteflow/features/import/import.dart';

/// "Ajuste automático", contadores e o chip com a contagem de quadros.
class GridCard extends ConsumerWidget {
  const GridCard({super.key, required this.sheet, required this.grid});

  final SpriteSheet sheet;
  final GridState grid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final controller = ref.read(gridControllerProvider.notifier);
    final spec = grid.spec;
    final frame = spec.frameSizeIn(sheet.width, sheet.height);
    final detection = grid.detection;
    final warning = switch (detection?.confidence) {
      null => l10n.gridDetectionFailed,
      DetectionConfidence.low when grid.autoFit => l10n.gridDetectionLow,
      _ => null,
    };

    return SfCard(
      title: l10n.gridAutoFit,
      trailing: SfToggle(
        value: grid.autoFit,
        // Sem detecção, não há grade automática para ligar.
        onChanged: detection == null ? null : controller.setAutoFit,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: AppDimens.gapSm,
            children: [
              _counter(l10n.gridColumns, spec.columns, controller.setColumns),
              _counter(l10n.gridRows, spec.rows, controller.setRows),
            ],
          ),
          const SizedBox(height: AppDimens.gapMd),
          SfCountChip(
            label: l10n.commonFramesChip(
              spec.frameCount,
              frame.width,
              frame.height,
            ),
          ),
          if (warning != null) ...[
            const SizedBox(height: AppDimens.gapSm),
            Text(warning, style: Theme.of(context).textTheme.bodySmall),
          ],
          // Só quando algum sprite passa da sua célula.
          if (grid.cutPadding(sheet.width, sheet.height) > 0) ...[
            const SizedBox(height: AppDimens.gapMd),
            _SpriteCutSwitch(
              value: grid.spriteCut,
              onChanged: controller.setSpriteCut,
            ),
          ],
        ],
      ),
    );
  }

  Widget _counter(String label, int value, ValueChanged<int> onChanged) =>
      Expanded(
        child: SfStepper(
          label: label,
          value: '$value',
          expandValue: true,
          onDecrement: () => onChanged(value - 1),
          onIncrement: () => onChanged(value + 1),
        ),
      );
}

class _SpriteCutSwitch extends StatelessWidget {
  const _SpriteCutSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  l10n.gridSpriteCut,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              SfHelpIcon(message: l10n.gridSpriteCutHint),
            ],
          ),
        ),
        MergeSemantics(
          child: Semantics(
            label: l10n.gridSpriteCut,
            child: SfToggle(value: value, onChanged: onChanged),
          ),
        ),
      ],
    );
  }
}
