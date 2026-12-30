import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';

/// Campo de texto — usado no nome do arquivo da exportação, com o sufixo da
/// extensão alinhado à direita.
class SfTextField extends StatelessWidget {
  const SfTextField({
    super.key,
    this.controller,
    this.hintText,
    this.prefixText,
    this.suffixText,
    this.onChanged,
    this.onDone,
    this.label,
    this.keyboardType,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.dense = false,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final String? hintText;

  /// Parte fixa antes do texto, sempre visível.
  final String? prefixText;
  final String? suffixText;
  final ValueChanged<String>? onChanged;

  /// Quando a pessoa termina: confirma no teclado ou toca fora do campo.
  final VoidCallback? onDone;

  /// Nome do campo para leitores de tela.
  final String? label;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;

  /// Com a altura de um botão, para ficar ao lado de um.
  final bool dense;

  /// Abre o teclado assim que o campo aparece.
  final bool autofocus;

  /// Quando a pessoa confirma no teclado.
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sf = context.sf;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimens.radiusControl),
      borderSide: BorderSide(color: theme.colorScheme.outline),
    );

    final onDone = this.onDone;
    final field = TextField(
      controller: controller,
      onChanged: onChanged,
      autofocus: autofocus,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textAlign: textAlign,
      style: theme.textTheme.labelMedium,
      cursorColor: theme.colorScheme.primary,
      decoration: InputDecoration(
        filled: true,
        fillColor: sf.surfaceField,
        hintText: hintText,
        hintStyle: theme.textTheme.labelMedium?.copyWith(
          color: sf.onSurfaceMuted,
        ),
        prefixIcon: prefixText == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: AppDimens.gapSm),
                child: Text(
                  prefixText!,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: sf.onSurfaceMuted,
                  ),
                ),
              ),
        prefixIconConstraints: const BoxConstraints(),
        suffixText: suffixText,
        suffixStyle: theme.textTheme.labelMedium?.copyWith(
          color: sf.onSurfaceMuted,
        ),
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: prefixText != null
              ? AppDimens.gapXs
              : dense
              ? AppDimens.gapSm
              : AppDimens.gapMd,
          vertical: dense ? AppDimens.gapSm : AppDimens.gapMd,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: theme.colorScheme.primary),
        ),
      ),
    );
    return Semantics(
      label: label,
      child: onDone == null
          ? field
          : Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onFocusChange: (focused) {
                if (!focused) onDone();
              },
              child: field,
            ),
    );
  }
}
