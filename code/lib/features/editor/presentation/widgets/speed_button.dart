import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/domain/playback_clock.dart';

/// Ícone da velocidade: um toque abre a barra, e um toque fora a fecha. A
/// animação continua tocando, para a pessoa ver o efeito.
class SpeedButton extends StatelessWidget {
  const SpeedButton({super.key, required this.speed, required this.onChanged});

  /// Em porcentagem.
  final int speed;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    return MenuAnchor(
      alignmentOffset: const Offset(0, AppDimens.gapXs),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(context.sf.surfaceInput),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.all(AppDimens.cardPadding),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusControl),
            side: BorderSide(color: Theme.of(context).colorScheme.outline),
          ),
        ),
      ),
      menuChildren: [
        SizedBox(
          width: AppDimens.speedSliderWidth,
          child: SfSliderRow(
            label: l10n.editorSpeed,
            valueLabel: l10n.commonPercent(speed),
            value: speed.toDouble(),
            min: minPlaybackSpeed.toDouble(),
            max: maxPlaybackSpeed.toDouble(),
            divisions:
                (maxPlaybackSpeed - minPlaybackSpeed) ~/ playbackSpeedStep,
            onChanged: (value) => onChanged(value.round()),
          ),
        ),
      ],
      builder: (_, menu, _) => SfIconToggle(
        icon: LucideIcons.gauge,
        value: speed != 100,
        tooltip: l10n.a11ySpeed(speed),
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}
