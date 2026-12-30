import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/navigation/app_route.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/import/domain/eraser_stroke.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';
import 'package:spriteflow/features/import/presentation/controllers/eraser_image.dart';
import 'package:spriteflow/features/import/presentation/controllers/import_controller.dart';
import 'package:spriteflow/features/import/presentation/widgets/color_sheet.dart';
import 'package:spriteflow/features/import/presentation/widgets/eraser_view.dart';

/// Apaga partes da folha importada, ou pinta por cima delas.
///
/// Os traços ficam guardados à parte da imagem: abrir de novo ainda deixa
/// desfazer cada um.
class EraserPage extends ConsumerWidget {
  const EraserPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final sheet = ref.watch(importControllerProvider).value;
    final image = ref.watch(eraserImageProvider);
    return SfScaffold(
      actions: const [],
      body: switch ((sheet, image)) {
        (null, _) => SfEmptyState(
          message: l10n.commonNoSheet,
          action: l10n.commonGoToImport,
          onPressed: () => context.goToRoute(AppRoute.import),
        ),
        (
          final SpriteSheet sheet,
          AsyncValue(value: final EraserImage image?),
        ) =>
          _EraserBody(sheet: sheet, image: image),
        (_, AsyncValue(hasError: true)) => SfEmptyState(
          message: l10n.importErrorNotAnImage,
          action: l10n.commonRetry,
          onPressed: () => ref.invalidate(eraserImageProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _EraserBody extends ConsumerStatefulWidget {
  const _EraserBody({required this.sheet, required this.image});

  final SpriteSheet sheet;
  final EraserImage image;

  @override
  ConsumerState<_EraserBody> createState() => _EraserBodyState();
}

class _EraserBodyState extends ConsumerState<_EraserBody> {
  static const _white = 0xFFFFFF;
  static const _smallestMax = 16;

  late final _longest = math.max(widget.sheet.width, widget.sheet.height);
  late final int _maxSize = math.max(_smallestMax, _longest ~/ 4);

  late final List<EraserStroke> _strokes = [...widget.sheet.strokes];

  /// Os traços desfeitos, do último ao primeiro a refazer.
  final _undone = <EraserStroke>[];
  late int _size = math.max(1, _longest ~/ 40);

  /// A cor do pincel. Começa na do canto da folha, que costuma ser o fundo.
  late int _color = widget.image.colorAt((x: 0, y: 0)) ?? _white;
  var _painting = false;
  var _picking = false;
  var _busy = false;

  void _setPainting(bool painting) => setState(() {
    _painting = painting;
    _picking = false;
  });

  /// Um traço novo muda o caminho: os desfeitos não voltam mais.
  void _draw(EraserStroke stroke) => setState(() {
    _strokes.add(stroke);
    _undone.clear();
  });

  void _undo() => setState(() => _undone.add(_strokes.removeLast()));

  void _redo() => setState(() => _strokes.add(_undone.removeLast()));

  Future<void> _chooseColor() async {
    setState(() => _picking = false);
    final pick = await showColorSheet(
      context,
      initial: _color,
      onChanged: (color) => setState(() => _color = color),
    );
    if (pick && mounted) setState(() => _picking = true);
  }

  /// A cor que aparece em [point], já com os traços. Um ponto transparente não
  /// tem cor: espera outro toque.
  void _pick(PixelPoint point) {
    final last = _strokes.reversed
        .where((stroke) => StrokeCoverage.of(stroke).contains(point))
        .firstOrNull;
    final color = last == null ? widget.image.colorAt(point) : last.color;
    if (color == null) return;
    setState(() {
      _color = color;
      _picking = false;
    });
  }

  Future<void> _apply() async {
    final l10n = AppL10n.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(importControllerProvider.notifier).erase(_strokes);
      if (mounted) context.goBack();
    } on Object {
      if (!mounted) return;
      setState(() => _busy = false);
      showSfMessage(context, l10n.eraserFailed);
    }
  }

  void _resize(num size) =>
      setState(() => _size = size.round().clamp(1, _maxSize));

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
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
                spacing: AppDimens.gapMd,
                children: [
                  Expanded(
                    child: EraserView(
                      image: widget.image.image,
                      area: widget.sheet.cropArea,
                      strokes: _strokes,
                      size: _size,
                      color: _painting ? _color : null,
                      onStroke: _draw,
                      onPick: _picking ? _pick : null,
                      enabled: !_busy,
                    ),
                  ),
                  // A altura não muda quando o pincel cresce.
                  SizedBox(
                    height: AppDimens.toolHeight,
                    child: Row(
                      spacing: AppDimens.gapSm,
                      children: [
                        SfIconButton(
                          icon: LucideIcons.eraser,
                          size: AppDimens.colorButtonSize,
                          selected: !_painting,
                          tooltip: l10n.eraserTransparent,
                          onPressed: () => _setPainting(false),
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: SfToolButton(
                              icon: LucideIcons.paintbrush,
                              selected: _painting,
                              tooltip: l10n.eraserPaint,
                              onPressed: () => _setPainting(true),
                              option: SfColorButton(
                                compact: true,
                                // Com o conta-gotas, o próximo toque pega a cor.
                                icon: _picking
                                    ? LucideIcons.pipette
                                    : LucideIcons.palette,
                                background: Color(0xFF000000 | _color),
                                tooltip: l10n.colorTitle,
                                onPressed: _chooseColor,
                              ),
                            ),
                          ),
                        ),

                        Row(
                          spacing: AppDimens.gapXs,
                          children: [
                            SfIconButton(
                              icon: LucideIcons.undo2,
                              size: AppDimens.colorButtonSize,
                              tooltip: l10n.commonUndo,
                              onPressed: _busy || _strokes.isEmpty
                                  ? null
                                  : _undo,
                            ),
                            SfIconButton(
                              icon: LucideIcons.redo2,
                              size: AppDimens.colorButtonSize,
                              tooltip: l10n.commonRedo,
                              onPressed: _busy || _undone.isEmpty
                                  ? null
                                  : _redo,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SfSliderRow(
                    label: l10n.eraserSize,
                    valueLabel: l10n.commonPixels(_size),
                    value: _size.toDouble(),
                    min: 1,
                    max: _maxSize.toDouble(),
                    onChanged: _resize,
                    onDecrement: () => _resize(_size - 1),
                    onIncrement: () => _resize(_size + 1),
                  ),
                ],
              ),
            ),
          ),
          SfPrimaryButton(
            label: l10n.eraserApply,
            onPressed: _busy ? null : _apply,
          ),
        ],
      ),
    );
  }
}
