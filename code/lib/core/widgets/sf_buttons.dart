import 'package:flutter/material.dart';

import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';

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

/// Botão de ícone sobre [SfColors.surfaceInput] — steppers, controles
/// de reprodução e os `circle-plus`/`circle-minus` das bordas da grade.
class SfIconButton extends StatelessWidget {
  const SfIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = AppDimens.controlHeight,
    this.width,
    this.selected = false,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  /// Altura; a largura também, se [width] não vier.
  final double size;
  final double? width;
  final bool selected;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final button = _SfButtonSurface(
      height: size,
      width: width ?? size,
      radius: AppDimens.radiusControl,
      color: selected ? context.sf.selected : context.sf.surfaceInput,
      borderColor: selected
          ? theme.colorScheme.primary
          : theme.colorScheme.outline,
      onPressed: onPressed,
      child: Icon(
        icon,
        size: size * 0.55,
        color: theme.colorScheme.onSurface.withValues(
          alpha: onPressed == null ? 0.5 : 1,
        ),
      ),
    );
    final tooltip = this.tooltip;
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

/// Ícone solto que liga e desliga: claro quando ligado, apagado quando não.
class SfIconToggle extends StatelessWidget {
  const SfIconToggle({
    super.key,
    required this.icon,
    required this.value,
    required this.tooltip,
    required this.onPressed,
    this.size,
    this.iconSize = AppDimens.toggleIconSize,
  });

  final IconData icon;
  final bool value;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Lado da área de toque. `null` usa a medida dos controles da prévia.
  final double? size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final color = value
        ? Theme.of(context).colorScheme.onSurface
        : context.sf.onSurfaceMuted;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        toggled: value,
        child: InkResponse(
          onTap: onPressed,
          radius: (size ?? AppDimens.toggleHeight) / 2,
          child: SizedBox(
            width: size ?? AppDimens.toggleWidth,
            height: size ?? AppDimens.toggleHeight,
            child: Icon(
              icon,
              size: iconSize,
              color: color.withValues(alpha: onPressed == null ? 0.5 : 1),
            ),
          ),
        ),
      ),
    );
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
    this.borderColor,
    this.onPressed,
  });

  final double height;
  final double? width;
  final double radius;

  /// `null` não desenha a borda.
  final Color? borderColor;
  final Color color;
  final Widget child;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final borderColor = this.borderColor;
    return Material(
      color: onPressed == null ? color.withValues(alpha: 0.5) : color,
      shape: RoundedRectangleBorder(
        borderRadius: shape,
        side: borderColor == null
            ? BorderSide.none
            : BorderSide(color: borderColor),
      ),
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
