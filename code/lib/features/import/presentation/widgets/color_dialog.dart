import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';

/// Pergunta uma cor, em `0xRRGGBB`. Devolve `null` se a pessoa desistir.
Future<int?> askColor(BuildContext context, {required int initial}) =>
    showDialog<int>(
      context: context,
      builder: (_) => _ColorDialog(initial: initial),
    );

class _ColorDialog extends StatefulWidget {
  const _ColorDialog({required this.initial});

  final int initial;

  @override
  State<_ColorDialog> createState() => _ColorDialogState();
}

class _ColorDialogState extends State<_ColorDialog> {
  late HSVColor _color = _fromRgb(widget.initial);
  late final _code = TextEditingController(text: _codeOf(_color));

  static const _codeLength = 6;

  static HSVColor _fromRgb(int rgb) =>
      HSVColor.fromColor(Color(0xFF000000 | rgb));

  static int _toRgb(HSVColor color) => color.toColor().toARGB32() & 0xFFFFFF;

  static String _codeOf(HSVColor color) =>
      _toRgb(color).toRadixString(16).padLeft(_codeLength, '0').toUpperCase();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _slide(HSVColor color) => setState(() {
    _color = color;
    _code.text = _codeOf(color);
  });

  void _type(String code) {
    if (code.length != _codeLength) return;
    setState(() => _color = _fromRgb(int.parse(code, radix: 16)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    String percent(double value) => l10n.commonPercent((value * 100).round());
    return SfDialog(
      title: l10n.colorTitle,
      actions: [
        SfSecondaryButton(
          label: l10n.commonCancel,
          height: AppDimens.buttonHeight,
          onPressed: () => Navigator.pop(context),
        ),
        SfPrimaryButton(
          label: l10n.colorUse,
          onPressed: () => Navigator.pop(context, _toRgb(_color)),
        ),
      ],
      child: Column(
        spacing: AppDimens.gapMd,
        children: [
          Row(
            spacing: AppDimens.gapSm,
            children: [
              Expanded(
                child: Container(
                  height: AppDimens.buttonHeight,
                  decoration: BoxDecoration(
                    color: _color.toColor(),
                    borderRadius: BorderRadius.circular(
                      AppDimens.radiusControl,
                    ),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: AppDimens.numberFieldWidth,
                child: SfTextField(
                  controller: _code,
                  label: l10n.colorCode,
                  dense: true,
                  textAlign: TextAlign.center,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
                    LengthLimitingTextInputFormatter(_codeLength),
                  ],
                  onChanged: _type,
                ),
              ),
            ],
          ),
          SfSliderRow(
            label: l10n.colorHue,
            valueLabel: '${_color.hue.round()}°',
            value: _color.hue,
            max: 360,
            onChanged: (v) => _slide(_color.withHue(v)),
          ),
          SfSliderRow(
            label: l10n.colorSaturation,
            valueLabel: percent(_color.saturation),
            value: _color.saturation,
            onChanged: (v) => _slide(_color.withSaturation(v)),
          ),
          SfSliderRow(
            label: l10n.colorBrightness,
            valueLabel: percent(_color.value),
            value: _color.value,
            onChanged: (v) => _slide(_color.withValue(v)),
          ),
        ],
      ),
    );
  }
}
