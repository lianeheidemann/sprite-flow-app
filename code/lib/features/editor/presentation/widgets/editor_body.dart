import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_controller.dart';
import 'package:spriteflow/features/editor/presentation/controllers/editor_playback.dart';
import 'package:spriteflow/features/editor/presentation/controllers/frame_images.dart';
import 'package:spriteflow/features/editor/presentation/widgets/align_panel.dart';
import 'package:spriteflow/features/editor/presentation/widgets/frame_strip.dart';
import 'package:spriteflow/features/editor/presentation/widgets/move_panel.dart';
import 'package:spriteflow/features/editor/presentation/widgets/playback_card.dart';

enum _Tab { move, align }

/// O editor com quadros: em cima, a prévia e as miniaturas; embaixo, o painel
/// da aba e as abas. As duas áreas nunca se sobrepõem.
class EditorBody extends ConsumerStatefulWidget {
  const EditorBody({super.key});

  @override
  ConsumerState<EditorBody> createState() => _EditorBodyState();
}

class _EditorBodyState extends ConsumerState<EditorBody>
    with SingleTickerProviderStateMixin {
  /// Altura da área superior sem a imagem, das folgas e da barra de abas.
  static const _fixedHeight =
      AppDimens.gapSm +
      PlaybackCard.chromeHeight +
      AppDimens.gapMd +
      FrameStrip.height +
      AppDimens.gapSm +
      AppDimens.tabBarHeight;

  late final _playback = EditorPlayback(
    vsync: this,
    readState: () => ref.read(editorControllerProvider),
    select: (index) => _controller.select(index),
  );

  var _tab = _Tab.move;
  var _panelOpen = true;

  /// Fração de pixel que sobrou do último arrasto.
  var _dragRest = Offset.zero;

  EditorController get _controller =>
      ref.read(editorControllerProvider.notifier);

  @override
  void dispose() {
    _playback.dispose();
    super.dispose();
  }

  /// Uma edição para a reprodução antes, para valer no quadro que está na tela.
  void _edit(VoidCallback change) {
    _playback.pause();
    change();
  }

  void _seek(int index) => _edit(() => _controller.select(index));

  void _drag(Offset delta) => _edit(() {
    final frame = ref.read(editorControllerProvider).selected;
    final total = _dragRest + delta;
    final dx = total.dx.truncate();
    final dy = total.dy.truncate();
    _dragRest = total - Offset(dx.toDouble(), dy.toDouble());
    if (dx != 0 || dy != 0) {
      _controller.setPosition(x: frame.x + dx, y: frame.y + dy);
    }
  });

  void _delete() => _edit(() {
    final controller = _controller;
    final removed = controller.removeSelected();
    if (removed == null) return;
    final l10n = AppL10n.of(context);
    showSfMessage(
      context,
      l10n.editorFrameDeleted,
      action: (
        label: l10n.commonUndo,
        onPressed: () => controller.insert(removed.index, removed.frame),
      ),
    );
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // A altura da imagem só depende da tela, nunca da aba.
        final stage =
            (constraints.maxHeight - _fixedHeight - AppDimens.panelMinHeight)
                .clamp(AppDimens.stageMinHeight, AppDimens.stageHeight);
        final needed = _fixedHeight + stage + AppDimens.panelMinHeight;
        final content = _content(context, stage);
        if (needed <= constraints.maxHeight) return content;
        // Tela baixa demais (celular deitado): a tela toda rola.
        return SingleChildScrollView(
          child: SizedBox(height: needed, child: content),
        );
      },
    );
  }

  Widget _content(BuildContext context, double stageHeight) {
    final state = ref.watch(editorControllerProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.gutter,
            AppDimens.gapSm,
            AppDimens.gutter,
            AppDimens.gapSm,
          ),
          child: _upperArea(context, state, stageHeight),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
              child: _panel(context, state),
            ),
          ),
        ),
        _tabBar(context),
      ],
    );
  }

  Widget _upperArea(
    BuildContext context,
    EditorState state,
    double stageHeight,
  ) {
    final images = ref.watch(frameImagesProvider).value ?? const {};
    return Column(
      children: [
        ValueListenableBuilder(
          valueListenable: _playback,
          builder: (context, playhead, _) {
            final index = math.min(
              playhead ?? state.selectedIndex,
              state.frames.length - 1,
            );
            return PlaybackCard(
              state: state,
              index: index,
              image: images[state.frames[index].source],
              playing: playhead != null,
              stageHeight: stageHeight,
              controller: _controller,
              scope: _scope(context, state),
              onPlayPause: _playback.toggle,
              onSeek: _seek,
              onDrag: _tab == _Tab.move ? _drag : null,
            );
          },
        ),
        const SizedBox(height: AppDimens.gapMd),
        FrameStrip(
          frames: state.frames,
          selectedIndex: state.selectedIndex,
          images: images,
          onSelect: _seek,
          onDelete: _delete,
          onDuplicate: () => _edit(_controller.duplicateSelected),
          onMove: (delta) => _edit(() => _controller.moveSelected(delta)),
        ),
      ],
    );
  }

  Widget _panel(BuildContext context, EditorState state) {
    final l10n = AppL10n.of(context);
    final edited = state.selected.isEdited;
    return SfBottomPanel(
      open: _panelOpen,
      onToggle: () => setState(() => _panelOpen = !_panelOpen),
      toggleTooltip: _panelOpen ? l10n.a11yHidePanel : l10n.a11yShowPanel,
      action: _tab == _Tab.move
          ? SfIconToggle(
              icon: LucideIcons.rotateCcw,
              value: edited,
              tooltip: l10n.a11yResetFrame,
              onPressed: edited ? _controller.resetSelected : null,
            )
          : null,
      child: switch (_tab) {
        _Tab.move => MovePanel(frame: state.selected, controller: _controller),
        _Tab.align => AlignPanel(state: state, controller: _controller),
      },
    );
  }

  Widget _tabBar(BuildContext context) {
    final l10n = AppL10n.of(context);
    return ColoredBox(
      color: Theme.of(context).colorScheme.outlineVariant,
      child: SizedBox(
        height: AppDimens.tabBarHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
          child: SfSegmentedTabs(
            labels: [l10n.editorMove, l10n.editorAlign],
            selectedIndex: _tab.index,
            onChanged: (i) => setState(() {
              _tab = _Tab.values[i];
              _panelOpen = true;
            }),
          ),
        ),
      ),
    );
  }

  /// "Mover" é sempre o quadro selecionado; "Alinhar" pode ser todos.
  Widget _scope(BuildContext context, EditorState state) {
    final l10n = AppL10n.of(context);
    final frame = l10n.editorFrame(state.selectedIndex + 1);
    if (_tab == _Tab.move) return SfPill(label: frame);
    return SfPill(
      label: state.alignAll ? l10n.editorAll : frame,
      selected: state.alignAll,
      tooltip: l10n.a11yAlignScope,
      onPressed: _controller.toggleAlignAll,
    );
  }
}
