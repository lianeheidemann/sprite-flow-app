import 'package:flutter/material.dart';

import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';

/// Abas em pílula — "Sheet / Player" na pré-visualização e
/// "Mover / Alinhar / Canvas / Cor / Fundo" no editor.
class SfSegmentedTabs extends StatelessWidget {
  const SfSegmentedTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.expand = true,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  /// Quando verdadeiro as abas dividem a largura disponível; quando falso cada
  /// uma ocupa só o espaço do rótulo.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final tabs = <Widget>[
      for (var i = 0; i < labels.length; i++)
        _Tab(
          label: labels[i],
          selected: i == selectedIndex,
          onPressed: () => onChanged(i),
        ),
    ];

    if (!expand) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppDimens.gapSm,
        children: tabs,
      );
    }

    return Row(
      spacing: AppDimens.gapSm,
      children: [for (final tab in tabs) Expanded(child: tab)],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shape = BorderRadius.circular(AppDimens.radiusControl);
    return Material(
      color: selected ? context.sf.selected : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: shape,
        side: selected
            ? BorderSide(color: theme.colorScheme.primary)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: shape,
        child: SizedBox(
          height: AppDimens.tabHeight,
          child: Center(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: selected
                    ? theme.colorScheme.onSurface
                    : context.sf.onSurfaceMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
