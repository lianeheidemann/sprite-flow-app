import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/domain/editor_frame.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_view.dart';
import 'package:spriteflow/features/grid/domain/sprite_slicer.dart';

/// As miniaturas, na ordem da animação, e as ações sobre a selecionada.
class FrameStrip extends StatefulWidget {
  const FrameStrip({
    super.key,
    required this.frames,
    required this.selectedIndex,
    required this.images,
    required this.onSelect,
    required this.onDelete,
    required this.onDuplicate,
    required this.onMove,
  });

  static const height =
      2 * AppDimens.cardPadding +
      AppDimens.frameTileHeight +
      AppDimens.gapSm +
      AppDimens.controlHeight;

  final List<EditorFrame> frames;
  final int selectedIndex;
  final Map<SpriteFrame, ui.Image> images;
  final ValueChanged<int> onSelect;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;

  /// −1 para trás, +1 para a frente.
  final ValueChanged<int> onMove;

  @override
  State<FrameStrip> createState() => _FrameStripState();
}

class _FrameStripState extends State<FrameStrip> {
  static const _step = AppDimens.frameTileWidth + AppDimens.gapSm;
  static const _duration = Duration(milliseconds: 200);

  final _scroll = ScrollController();

  @override
  void didUpdateWidget(FrameStrip old) {
    super.didUpdateWidget(old);
    if (old.selectedIndex != widget.selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showSelected());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _showSelected() {
    if (!mounted || !_scroll.hasClients) return;
    final position = _scroll.position;
    final start = widget.selectedIndex * _step;
    final end = start + AppDimens.frameTileWidth;
    if (start < position.pixels) {
      _scrollTo(start);
    } else if (end > position.pixels + position.viewportDimension) {
      _scrollTo(end - position.viewportDimension);
    }
  }

  void _scrollTo(double offset) => _scroll.animateTo(
    offset.clamp(0, _scroll.position.maxScrollExtent),
    duration: _duration,
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final frames = widget.frames;
    final selected = widget.selectedIndex;

    return SfCard(
      child: Column(
        children: [
          SizedBox(
            height: AppDimens.frameTileHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final overflows =
                    frames.length * _step - AppDimens.gapSm >
                    constraints.maxWidth;
                return Row(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        controller: _scroll,
                        scrollDirection: Axis.horizontal,
                        itemCount: frames.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppDimens.gapSm),
                        itemBuilder: (context, i) => _Tile(
                          key: ValueKey(frames[i].id),
                          number: i + 1,
                          frame: frames[i],
                          image: widget.images[frames[i].source],
                          selected: i == selected,
                          onTap: () => widget.onSelect(i),
                        ),
                      ),
                    ),
                    if (overflows)
                      ListenableBuilder(
                        listenable: _scroll,
                        builder: (context, _) {
                          final atEnd =
                              _scroll.hasClients &&
                              _scroll.position.hasContentDimensions &&
                              _scroll.offset >=
                                  _scroll.position.maxScrollExtent;
                          return SfIconToggle(
                            icon: LucideIcons.chevronRight,
                            value: !atEnd,
                            tooltip: l10n.a11yMoreFrames,
                            onPressed: atEnd
                                ? null
                                : () => _scrollTo(
                                    _scroll.offset +
                                        math.max(
                                          _step,
                                          _scroll.position.viewportDimension -
                                              _step,
                                        ),
                                  ),
                          );
                        },
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: AppDimens.gapSm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppDimens.gapSm,
            children: [
              SfIconButton(
                icon: LucideIcons.minus,
                width: AppDimens.stepperButtonWidth,
                tooltip: l10n.a11yDeleteFrame,
                onPressed: frames.length > 1 ? widget.onDelete : null,
              ),
              SfIconButton(
                icon: LucideIcons.circleChevronLeft,
                width: AppDimens.frameTileWidth,
                tooltip: l10n.a11yMoveFrameBack,
                onPressed: selected > 0 ? () => widget.onMove(-1) : null,
              ),
              SfIconButton(
                icon: LucideIcons.circleChevronRight,
                width: AppDimens.frameTileWidth,
                tooltip: l10n.a11yMoveFrameForward,
                onPressed: selected < frames.length - 1
                    ? () => widget.onMove(1)
                    : null,
              ),
              SfIconButton(
                icon: LucideIcons.plus,
                width: AppDimens.stepperButtonWidth,
                tooltip: l10n.a11yDuplicateFrame,
                onPressed: widget.onDuplicate,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.number,
    required this.frame,
    required this.image,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final EditorFrame frame;
  final ui.Image? image;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: AppL10n.of(context).editorFrame(number),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? context.sf.selected : context.sf.surfaceInput,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusControl),
          side: BorderSide(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: AppDimens.frameTileWidth,
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.gapXs),
              child: Column(
                children: [
                  Text(
                    '$number',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: selected ? theme.colorScheme.onSurface : null,
                    ),
                  ),
                  Expanded(
                    child: FrameView(frame: frame, image: image),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
