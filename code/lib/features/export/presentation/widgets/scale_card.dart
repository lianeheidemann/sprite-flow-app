import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';
import 'package:spriteflow/features/export/presentation/controllers/export_controller.dart';

/// A escala da saída, na barra ou por uma largura digitada.
class ScaleCard extends ConsumerStatefulWidget {
  const ScaleCard({super.key});

  @override
  ConsumerState<ScaleCard> createState() => _ScaleCardState();
}

class _ScaleCardState extends ConsumerState<ScaleCard> {
  static const _step = 0.25;
  static const _maxScale = 3.0;

  final _width = TextEditingController();
  var _custom = false;

  @override
  void dispose() {
    _width.dispose();
    super.dispose();
  }

  void _setWidth(String text, PixelSize canvas, double limit) {
    final width = int.tryParse(text);
    if (width == null || width < 1) return;
    ref
        .read(exportControllerProvider.notifier)
        .setScale(math.min(width / canvas.width, limit));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final job = ref.watch(exportJobProvider);
    final canvas = canvasOf(job.frames);
    final limit = maxScaleFor(canvas, job.frames.length);
    final size = outputSize(canvas, job.scale);
    // O fim do trilho é o último passo que cabe na memória.
    final max = (limit / _step).floorToDouble() * _step;
    final sliderMax = max.clamp(_step, _maxScale);
    final divisions = ((sliderMax - _step) / _step).round();

    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SfSliderRow(
            label: l10n.exportScale,
            valueLabel: l10n.commonPercent((job.scale * 100).round()),
            value: job.scale,
            min: _step,
            max: sliderMax,
            divisions: divisions > 0 ? divisions : null,
            onChanged: (scale) {
              ref.read(exportControllerProvider.notifier).setScale(scale);
              _width.text = '${outputSize(canvas, scale).width}';
            },
          ),
          const SizedBox(height: AppDimens.gapSm),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: AppDimens.gapSm,
              runSpacing: AppDimens.gapSm,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppDimens.gapSm,
                  children: [
                    SfChoiceChip(
                      label: l10n.exportCustom,
                      selected: _custom,
                      onPressed: () => setState(() {
                        _custom = !_custom;
                        _width.text = '${size.width}';
                      }),
                    ),
                    if (_custom)
                      SizedBox(
                        width: AppDimens.numberFieldWidth,
                        child: SfTextField(
                          controller: _width,
                          label: l10n.exportWidth,
                          suffixText: l10n.exportPx,
                          dense: true,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                          onChanged: (text) => _setWidth(text, canvas, limit),
                          // Um valor vazio ou grande demais volta para o que vale.
                          onDone: () => _width.text =
                              '${outputSize(canvas, ref.read(exportJobProvider).scale).width}',
                        ),
                      ),
                  ],
                ),
                Text(
                  l10n.exportFinalSize(size.width, size.height),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
