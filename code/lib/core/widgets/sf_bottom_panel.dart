import 'package:flutter/material.dart';

import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';

/// Painel preso ao rodapé. Tem a altura do conteúdo e, se faltar espaço, o
/// conteúdo rola por dentro.
///
/// A alça recolhe e abre, com um toque ou arrastando.
class SfBottomPanel extends StatelessWidget {
  const SfBottomPanel({
    super.key,
    required this.child,
    required this.open,
    required this.onToggle,
    required this.toggleTooltip,
    this.action,
  });

  final Widget child;
  final bool open;
  final VoidCallback onToggle;
  final String toggleTooltip;

  /// Botão no canto superior direito.
  final Widget? action;

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity > 0 && open || velocity < 0 && !open) onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.all(color: scheme.outline),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDimens.radiusCard),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: AppDimens.panelHandleArea,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Tooltip(
                  message: toggleTooltip,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onToggle,
                    onVerticalDragEnd: _onDragEnd,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        margin: const EdgeInsets.only(top: AppDimens.gapSm),
                        width: AppDimens.panelHandleWidth,
                        height: 2,
                        color: context.sf.panelHandle,
                      ),
                    ),
                  ),
                ),
                if (open && action != null)
                  Positioned(right: AppDimens.gapSm, child: action!),
              ],
            ),
          ),
          if (open)
            Flexible(
              child: SingleChildScrollView(
                // Cada aba começa do topo.
                key: ValueKey(child.runtimeType),
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.cardPadding,
                  0,
                  AppDimens.cardPadding,
                  AppDimens.cardPadding,
                ),
                child: SizedBox(width: double.infinity, child: child),
              ),
            ),
        ],
      ),
    );
  }
}
