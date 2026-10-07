import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../theme/sf_colors.dart';

/// Botão primário — fundo azul sólido, usado em "Continuar", "Editar frames",
/// "Salvar" e "Aprovar pré-visualização".
class SfPrimaryButton extends StatelessWidget {
  const SfPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.trailingIcon,
    this.height = AppDimens.buttonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _SfButtonSurface(
      height: height,
      color: scheme.primary,
      onPressed: onPressed,
      child: _SfButtonLabel(
        label: label,
        color: scheme.onPrimary,
        style: Theme.of(context).textTheme.labelLarge,
        trailingIcon: trailingIcon,
      ),
    );
  }
}

/// Botão secundário — azul escuro, usado em "Escolher outro arquivo" e "Voltar".
class SfSecondaryButton extends StatelessWidget {
  const SfSecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.trailingIcon,
    this.height = AppDimens.secondaryButtonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _SfButtonSurface(
      height: height,
      color: theme.colorScheme.secondary,
      onPressed: onPressed,
      child: _SfButtonLabel(
        label: label,
        color: theme.colorScheme.onSecondary,
        style: theme.textTheme.labelMedium,
        trailingIcon: trailingIcon,
      ),
    );
  }
}

/// Botão de ícone quadrado sobre [SfColors.surfaceInput] — steppers, controles
/// de reprodução e os `circle-plus`/`circle-minus` das bordas da grade.
class SfIconButton extends StatelessWidget {
  const SfIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = AppDimens.controlHeight,
    this.selected = false,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final bool selected;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final button = _SfButtonSurface(
      height: size,
      width: size,
      radius: AppDimens.radiusControl,
      color: selected ? context.sf.selected : context.sf.surfaceInput,
      onPressed: onPressed,
      child: Icon(icon, size: size * 0.55, color: theme.colorScheme.onSurface),
    );
    final tooltip = this.tooltip;
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

class _SfButtonLabel extends StatelessWidget {
  const _SfButtonLabel({
    required this.label,
    required this.color,
    required this.style,
    this.trailingIcon,
  });

  final String label;
  final Color color;
  final TextStyle? style;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final trailingIcon = this.trailingIcon;
    final text = Text(label, style: style?.copyWith(color: color));
    if (trailingIcon == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        text,
        const SizedBox(width: AppDimens.gapSm),
        Icon(trailingIcon, size: 16, color: color),
      ],
    );
  }
}

class _SfButtonSurface extends StatelessWidget {
  const _SfButtonSurface({
    required this.height,
    required this.color,
    required this.child,
    this.width,
    this.radius = AppDimens.radiusButton,
    this.onPressed,
  });

  final double height;
  final double? width;
  final double radius;
  final Color color;
  final Widget child;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return Material(
      color: onPressed == null ? color.withValues(alpha: 0.5) : color,
      borderRadius: shape,
      child: InkWell(
        onTap: onPressed,
        borderRadius: shape,
        child: SizedBox(
          height: height,
          width: width,
          child: Center(child: child),
        ),
      ),
    );
  }
}
