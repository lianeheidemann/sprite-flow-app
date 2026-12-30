import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';
import 'package:spriteflow/features/export/presentation/controllers/export_controller.dart';
import 'package:spriteflow/features/export/presentation/widgets/file_name_dialog.dart';

/// Quando o arquivo fica pronto, pergunta o nome e salva. Se não deu para gerar, oferece
/// tentar de novo.
class ApproveButton extends ConsumerStatefulWidget {
  const ApproveButton({super.key});

  @override
  ConsumerState<ApproveButton> createState() => _ApproveButtonState();
}

class _ApproveButtonState extends ConsumerState<ApproveButton> {
  var _saving = false;

  Future<void> _save(Uint8List bytes) async {
    final l10n = AppL10n.of(context);
    final controller = ref.read(exportControllerProvider.notifier);
    final ExportSettings(:fileName, :format) = ref.read(
      exportControllerProvider,
    );
    final name = await askFileName(
      context,
      initial: fileName,
      extension: format.extension,
    );
    if (name == null || !mounted) return;
    controller.setFileName(name);
    setState(() => _saving = true);
    String? message;
    try {
      final saved = await ref.read(fileSaverProvider)(
        ref.read(exportFileNameProvider),
        format,
        bytes,
      );
      if (saved != null) {
        message = switch (saved.folder) {
          final folder? => l10n.exportSavedIn(folder),
          null => l10n.exportSaved,
        };
      }
    } on Object {
      message = l10n.exportSaveFailed;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (message != null) showSfMessage(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final file = ref.watch(exportFileProvider);
    if (file.isLoading) return SfPrimaryButton(label: l10n.previewPreparing);
    if (file.value case final bytes?) {
      return SfPrimaryButton(
        label: l10n.previewApprove,
        onPressed: _saving ? null : () => _save(bytes),
      );
    }
    return Column(
      spacing: AppDimens.gapMd,
      children: [
        Text(
          l10n.previewFailed,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SfPrimaryButton(
          label: l10n.commonRetry,
          onPressed: () => ref.invalidate(exportFileProvider),
        ),
      ],
    );
  }
}
