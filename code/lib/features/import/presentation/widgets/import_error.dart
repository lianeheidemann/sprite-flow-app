import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';

/// O arquivo escolhido não deu para abrir.
class ImportError extends StatelessWidget {
  const ImportError({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final message = switch (error) {
      SpriteSheetException(kind: SpriteSheetErrorKind.notAnImage) =>
        l10n.importErrorNotAnImage,
      SpriteSheetException(kind: SpriteSheetErrorKind.unreadable) =>
        l10n.importErrorUnreadable,
      _ => l10n.importErrorUnknown,
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.triangleAlert,
              size: AppDimens.largeIconSize,
              color: context.sf.onSurfaceMuted,
            ),
            const SizedBox(height: AppDimens.gapMd),
            Text(message, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppDimens.gapLg),
            SfPrimaryButton(label: l10n.commonRetry, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
