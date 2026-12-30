import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_colors.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';

/// Abre a paleta do pincel. Escolher uma cor já vale: [onChanged] a recebe em
/// `0xRRGGBB`. O código digitado vale no OK.
///
/// Devolve `true` se a pessoa quer pegar a cor da imagem.
Future<bool> showColorSheet(
  BuildContext context, {
  required int initial,
  required ValueChanged<int> onChanged,
}) async {
  final scheme = Theme.of(context).colorScheme;
  final pick = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: scheme.surface,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppDimens.radiusCard),
      ),
      side: BorderSide(color: scheme.outline),
    ),
    builder: (_) => _ColorSheet(initial: initial, onChanged: onChanged),
  );
  return pick ?? false;
}

class _ColorSheet extends StatefulWidget {
  const _ColorSheet({required this.initial, required this.onChanged});

  final int initial;
  final ValueChanged<int> onChanged;

  @override
  State<_ColorSheet> createState() => _ColorSheetState();
}

class _ColorSheetState extends State<_ColorSheet> {
  static const _codeLength = 6;
  static const _perRow = 6;

  /// O círculo que abre a área de cor.
  static final _wheel = SweepGradient(colors: SfHueBar.hues);

  /// A cor mostrada: a em uso ou a que está sendo digitada.
  late HSVColor _color = _fromRgb(widget.initial);
  late final _code = TextEditingController(text: _codeOf(widget.initial));

  /// A área de cor aberta, para uma cor fora da paleta.
  late bool _custom = !AppColors.brushPalette.contains(_rgb);

  int get _rgb => _color.toColor().toARGB32() & 0xFFFFFF;

  bool get _complete => _code.text.length == _codeLength;

  static HSVColor _fromRgb(int rgb) =>
      HSVColor.fromColor(Color(0xFF000000 | rgb));

  static String _codeOf(int rgb) =>
      rgb.toRadixString(16).padLeft(_codeLength, '0').toUpperCase();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _choose(HSVColor color, {required bool custom}) {
    setState(() {
      _color = color;
      _custom = custom;
      _code.text = _codeOf(_rgb);
    });
    widget.onChanged(_rgb);
  }

  void _type(String code) => setState(() {
    if (!_complete) return;
    _color = _fromRgb(int.parse(code, radix: 16));
    if (!AppColors.brushPalette.contains(_rgb)) _custom = true;
  });

  void _confirm() {
    if (!_complete) return;
    widget.onChanged(_rgb);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final theme = Theme.of(context);
    final swatches = [
      for (final rgb in AppColors.brushPalette)
        SfSwatch(
          color: Color(0xFF000000 | rgb),
          selected: !_custom && rgb == _rgb,
          tooltip: '#${_codeOf(rgb)}',
          onPressed: () => _choose(_fromRgb(rgb), custom: false),
        ),
      SfSwatch(
        gradient: _custom ? null : _wheel,
        color: _color.toColor(),
        selected: _custom,
        tooltip: l10n.colorCustom,
        onPressed: () => setState(() => _custom = true),
      ),
      SfSwatch(
        icon: LucideIcons.pipette,
        tooltip: l10n.eraserPick,
        onPressed: () => Navigator.pop(context, true),
      ),
    ];
    return Padding(
      // Acima do teclado e, sem ele, dos botões do Android.
      padding: EdgeInsets.only(
        bottom:
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.gutter,
          AppDimens.gapSm,
          AppDimens.gutter,
          AppDimens.gapLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimens.gapMd,
          children: [
            Center(
              child: Container(
                width: AppDimens.panelHandleWidth,
                height: 2,
                color: context.sf.panelHandle,
              ),
            ),
            Text(l10n.colorTitle, style: theme.textTheme.titleMedium),
            for (var i = 0; i < swatches.length; i += _perRow)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: swatches.sublist(i, i + _perRow),
              ),
            Row(
              spacing: AppDimens.gapSm,
              children: [
                Container(
                  width: AppDimens.buttonHeight,
                  height: AppDimens.buttonHeight,
                  decoration: BoxDecoration(
                    color: _color.toColor(),
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.colorScheme.outline),
                  ),
                ),
                Expanded(
                  child: SfTextField(
                    controller: _code,
                    label: l10n.colorCode,
                    prefixText: '#',
                    dense: true,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
                      LengthLimitingTextInputFormatter(_codeLength),
                    ],
                    onChanged: _type,
                    onSubmitted: _confirm,
                  ),
                ),
                SizedBox(
                  width: AppDimens.numberFieldWidth,
                  child: SfPrimaryButton(
                    label: l10n.commonOk,
                    onPressed: _complete ? _confirm : null,
                  ),
                ),
              ],
            ),
            if (_custom) ...[
              SfColorArea(
                color: _color,
                label: l10n.colorShade,
                onChanged: (color) => _choose(color, custom: true),
              ),
              SfHueBar(
                color: _color,
                label: l10n.colorHue,
                onChanged: (color) => _choose(color, custom: true),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
