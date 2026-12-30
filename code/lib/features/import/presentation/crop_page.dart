import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/presentation/controllers/import_controller.dart';
import 'package:spriteflow/features/import/presentation/widgets/crop_view.dart';

/// Recorta a folha importada, antes de dividir em quadros.
///
/// Parte sempre da imagem original: abrir de novo mostra o recorte atual, que
/// dá para aumentar ou desfazer.
class CropPage extends ConsumerWidget {
  const CropPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final sheet = ref.watch(importControllerProvider).value;
    return SfScaffold(
      actions: const [],
      body: sheet == null
          ? SfEmptyState(
              message: l10n.commonNoSheet,
              action: l10n.commonGoToImport,
              onPressed: () => context.goToRoute(AppRoute.import),
            )
          : _CropBody(sheet: sheet),
    );
  }
}

class _CropBody extends ConsumerStatefulWidget {
  const _CropBody({required this.sheet});

  final SpriteSheet sheet;

  @override
  ConsumerState<_CropBody> createState() => _CropBodyState();
}

class _CropBodyState extends ConsumerState<_CropBody> {
  late final _original = widget.sheet.original;
  late PixelRect _area = widget.sheet.cropArea;
  var _busy = false;

  Future<void> _crop() async {
    final l10n = AppL10n.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(importControllerProvider.notifier).crop(_area);
      if (mounted) context.goBack();
    } on Object {
      if (!mounted) return;
      setState(() => _busy = false);
      showSfMessage(context, l10n.cropFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final whole = _original.fullArea;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.gutter,
        AppDimens.gapSm,
        AppDimens.gutter,
        AppDimens.gapMd,
      ),
      child: Column(
        spacing: AppDimens.gapMd,
        children: [
          Expanded(
            child: SfCard(
              expand: true,
              child: Column(
                spacing: AppDimens.gapSm,
                children: [
                  Expanded(
                    child: CropView(
                      sheet: _original,
                      area: _area,
                      onChanged: _busy
                          ? null
                          : (area) => setState(() => _area = area),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.cropSize(_area.width, _area.height),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      SfIconButton(
                        icon: LucideIcons.rotateCcw,
                        size: AppDimens.colorButtonSize,
                        tooltip: l10n.cropReset,
                        onPressed: _busy || _area == whole
                            ? null
                            : () => setState(() => _area = whole),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SfPrimaryButton(
            label: l10n.cropApply,
            onPressed: _busy ? null : _crop,
          ),
        ],
      ),
    );
  }
}
