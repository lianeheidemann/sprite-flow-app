import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/export/presentation/controllers/export_controller.dart';

/// O nome do arquivo, com a extensão do formato ao lado.
class FileNameCard extends ConsumerStatefulWidget {
  const FileNameCard({super.key});

  @override
  ConsumerState<FileNameCard> createState() => _FileNameCardState();
}

class _FileNameCardState extends ConsumerState<FileNameCard> {
  late final _name = TextEditingController(
    text: ref.read(exportControllerProvider).fileName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final format = ref.watch(exportControllerProvider.select((s) => s.format));
    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.exportFileName,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppDimens.gapSm),
          SfTextField(
            controller: _name,
            label: l10n.exportFileName,
            suffixText: '.${format.extension}',
            onChanged: ref.read(exportControllerProvider.notifier).setFileName,
          ),
        ],
      ),
    );
  }
}
