import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../theme/sf_colors.dart';

/// Campo de texto — usado no nome do arquivo da exportação, com o sufixo da
/// extensão alinhado à direita.
class SfTextField extends StatelessWidget {
  const SfTextField({
    super.key,
    this.controller,
    this.hintText,
    this.suffixText,
    this.onChanged,
  });

  final TextEditingController? controller;
  final String? hintText;
  final String? suffixText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sf = context.sf;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimens.radiusControl),
      borderSide: BorderSide(color: theme.colorScheme.outline),
    );

    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: theme.textTheme.labelMedium,
      cursorColor: theme.colorScheme.primary,
      decoration: InputDecoration(
        filled: true,
        fillColor: sf.surfaceField,
        hintText: hintText,
        hintStyle: theme.textTheme.labelMedium?.copyWith(
          color: sf.onSurfaceMuted,
        ),
        suffixText: suffixText,
        suffixStyle: theme.textTheme.labelMedium?.copyWith(
          color: sf.onSurfaceMuted,
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.gapMd,
          vertical: AppDimens.gapMd,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: theme.colorScheme.primary),
        ),
      ),
    );
  }
}
