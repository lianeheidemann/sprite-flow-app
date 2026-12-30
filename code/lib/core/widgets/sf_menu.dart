import 'package:flutter/material.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';

/// Uma opção de [showSfMenu]. Sem [onPressed], aparece desabilitada.
typedef SfMenuItem = ({IconData icon, String label, VoidCallback? onPressed});

/// Abre um menu logo abaixo do elemento de [context]. Um toque fora o fecha.
Future<void> showSfMenu(BuildContext context, List<SfMenuItem> items) async {
  final overlay =
      Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
  final box = context.findRenderObject()! as RenderBox;
  final anchor = Rect.fromPoints(
    box.localToGlobal(Offset.zero, ancestor: overlay),
    box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
  );
  final theme = Theme.of(context);
  final onPressed = await showMenu<VoidCallback>(
    context: context,
    position: RelativeRect.fromRect(
      anchor.bottomLeft + const Offset(0, AppDimens.gapXs) & Size.zero,
      Offset.zero & overlay.size,
    ),
    color: context.sf.surfaceInput,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimens.radiusControl),
      side: BorderSide(color: theme.colorScheme.outline),
    ),
    items: [
      for (final (:icon, :label, :onPressed) in items)
        PopupMenuItem(
          value: onPressed,
          enabled: onPressed != null,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.cardPadding,
          ),
          child: Opacity(
            opacity: onPressed == null ? 0.5 : 1,
            child: Row(
              spacing: AppDimens.gapSm,
              children: [
                Icon(icon, size: AppDimens.colorButtonIconSize),
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
  onPressed?.call();
}
