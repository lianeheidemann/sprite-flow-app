import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';
import 'package:spriteflow/features/export/presentation/controllers/export_controller.dart';

/// Os formatos, lado a lado.
class FormatCard extends ConsumerWidget {
  const FormatCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final selected = ref.watch(
      exportControllerProvider.select((s) => s.format),
    );
    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.exportFormat,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppDimens.gapSm),
          Wrap(
            spacing: AppDimens.gapSm,
            runSpacing: AppDimens.gapSm,
            children: [
              for (final format in ExportFormat.values)
                SfChoiceChip(
                  label: switch (format) {
                    ExportFormat.gif => l10n.exportFormatGif,
                    ExportFormat.apng => l10n.exportFormatApng,
                    ExportFormat.spriteSheet => l10n.exportFormatSheet,
                    ExportFormat.pngZip => l10n.exportFormatZip,
                    ExportFormat.webp => l10n.exportFormatWebp,
                  },
                  selected: format == selected,
                  leadingIcon: format == selected ? LucideIcons.check : null,
                  onPressed: () => ref
                      .read(exportControllerProvider.notifier)
                      .setFormat(format),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
