import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/interface_scale.dart';
import 'package:spriteflow/core/widgets/widgets.dart';

/// ETAPA 6 — preferências do app.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SfScaffold(
      actions: [SfAppBarAction.language],
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AppDimens.gutter,
          vertical: AppDimens.gapSm,
        ),
        child: SfCard(child: _InterfaceSize()),
      ),
    );
  }
}

/// Campo e barra do tamanho da interface.
class _InterfaceSize extends ConsumerStatefulWidget {
  const _InterfaceSize();

  @override
  ConsumerState<_InterfaceSize> createState() => _InterfaceSizeState();
}

class _InterfaceSizeState extends ConsumerState<_InterfaceSize> {
  late final _percent = TextEditingController(
    text: _format(ref.read(interfaceScaleProvider)),
  );

  /// Valor durante o arrasto. O app só muda ao soltar; antes disso, a barra
  /// sairia de baixo do dedo.
  double? _dragging;

  static String _format(double scale) => '${(scale * 100).round()}';

  void _apply(double scale) {
    ref.read(interfaceScaleProvider.notifier).set(scale);
    setState(() => _dragging = null);
    _percent.text = _format(ref.read(interfaceScaleProvider));
  }

  @override
  void dispose() {
    _percent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final scale = ref.watch(interfaceScaleProvider);
    return SfSliderRow(
      label: l10n.settingsInterfaceSize,
      trailing: SizedBox(
        width: AppDimens.percentFieldWidth,
        child: SfTextField(
          controller: _percent,
          label: l10n.settingsInterfaceSize,
          suffixText: '%',
          dense: true,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          onDone: () =>
              _apply((int.tryParse(_percent.text) ?? scale * 100) / 100),
        ),
      ),
      ticks: true,
      value: _dragging ?? scale,
      min: InterfaceScaleController.min,
      max: InterfaceScaleController.max,
      divisions: InterfaceScaleController.divisions,
      onChanged: (value) {
        setState(() => _dragging = value);
        _percent.text = _format(value);
      },
      onChangeEnd: _apply,
    );
  }
}
