import 'package:flutter/material.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';

/// Pergunta o nome do arquivo, sem a extensão. Devolve `null` se a pessoa
/// desistir.
Future<String?> askFileName(
  BuildContext context, {
  required String initial,
  required String extension,
}) => showDialog<String>(
  context: context,
  builder: (_) => _FileNameDialog(initial: initial, extension: extension),
);

class _FileNameDialog extends StatefulWidget {
  const _FileNameDialog({required this.initial, required this.extension});

  final String initial;
  final String extension;

  @override
  State<_FileNameDialog> createState() => _FileNameDialogState();
}

class _FileNameDialogState extends State<_FileNameDialog> {
  /// Já selecionado, para digitar por cima.
  late final _name = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.initial,
      selection: TextSelection(
        baseOffset: 0,
        extentOffset: widget.initial.length,
      ),
    ),
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _name.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    return SfDialog(
      title: l10n.exportFileName,
      actions: [
        SfSecondaryButton(
          label: l10n.commonCancel,
          height: AppDimens.buttonHeight,
          onPressed: () => Navigator.pop(context),
        ),
        SfPrimaryButton(label: l10n.exportSave, onPressed: _save),
      ],
      child: SfTextField(
        controller: _name,
        label: l10n.exportFileName,
        suffixText: '.${widget.extension}',
        autofocus: true,
        onSubmitted: _save,
      ),
    );
  }
}
