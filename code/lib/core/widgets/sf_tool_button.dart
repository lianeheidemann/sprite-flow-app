import 'package:flutter/material.dart';
import 'package:spriteflow/core/theme/app_colors.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/sf_buttons.dart';

/// Ferramenta com uma opção própria, como o pincel e a cor dele. Em uso, cresce
/// e mostra [option] saindo de trás dela; fora de uso, é um botão comum.
/// Em telas estreitas, a ferramenta em uso perde largura, para caber.
class SfToolButton extends StatelessWidget {
  const SfToolButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onPressed,
    required this.option,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onPressed;

  /// A opção da ferramenta, em geral um `SfColorButton` compacto.
  final Widget option;

  @override
  Widget build(BuildContext context) {
    if (!selected) {
      return SfIconButton(
        icon: icon,
        size: AppDimens.colorButtonSize,
        tooltip: tooltip,
        onPressed: onPressed,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => _tool(
        context,
        (constraints.maxWidth - AppDimens.compactColorWidth).clamp(
          AppDimens.toolMinWidth,
          AppDimens.toolWidth,
        ),
      ),
    );
  }

  Widget _tool(BuildContext context, double width) {
    final scheme = Theme.of(context).colorScheme;
    final shape = BorderRadius.circular(AppDimens.radiusTool);
    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        Container(
          height: AppDimens.colorButtonSize,
          // A metade da esquerda fica escondida atrás da ferramenta.
          margin: EdgeInsets.only(left: width / 2),
          padding: EdgeInsets.only(left: width / 2),
          decoration: BoxDecoration(
            color: context.sf.surfaceInput,
            borderRadius: shape,
            border: Border.all(color: scheme.secondary),
          ),
          child: option,
        ),
        Tooltip(
          message: tooltip,
          child: Semantics(
            button: true,
            selected: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: shape,
                boxShadow: [
                  BoxShadow(
                    color: scheme.primary.withValues(alpha: 0.5),
                    blurRadius: AppDimens.gapSm,
                  ),
                ],
              ),
              child: Material(
                color: AppColors.toolSelected,
                shape: RoundedRectangleBorder(
                  borderRadius: shape,
                  side: BorderSide(
                    color: scheme.primary,
                    width: AppDimens.toolBorder,
                  ),
                ),
                child: InkWell(
                  onTap: onPressed,
                  borderRadius: shape,
                  child: SizedBox(
                    width: width,
                    height: AppDimens.toolHeight,
                    child: Icon(
                      icon,
                      size: AppDimens.toolIconSize,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
