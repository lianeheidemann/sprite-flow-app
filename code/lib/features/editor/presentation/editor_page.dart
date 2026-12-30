import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/widgets.dart';
import '../../import/presentation/import_controller.dart';
import '../domain/playback_clock.dart';
import 'editor_controller.dart';
import 'frame_images.dart';
import 'widgets/align_panel.dart';
import 'widgets/frame_strip.dart';
import 'widgets/move_panel.dart';
import 'widgets/playback_card.dart';

/// ETAPA 3 — editar os quadros.
class EditorPage extends ConsumerWidget {
  const EditorPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasFrames = ref.watch(
      editorControllerProvider.select((s) => s.frames.isNotEmpty),
    );
    return SfScaffold(
      actions: const [SfAppBarAction.settings, SfAppBarAction.download],
      showForward: hasFrames,
      onForward: () => context.goNamed(AppRoute.export.routeName),
      bottomDivider: !hasFrames,
      body: hasFrames ? const _Editor() : const _NoFrames(),
    );
  }
}

class _NoFrames extends ConsumerWidget {
  const _NoFrames();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppL10n.of(context);
    final hasSheet = ref.watch(importControllerProvider).value != null;
    return hasSheet
        ? SfEmptyState(
            message: l10n.editorNoFrames,
            action: l10n.editorGoToGrid,
            onPressed: () => context.goNamed(AppRoute.grid.routeName),
          )
        : SfEmptyState(
            message: l10n.gridNoSheet,
            action: l10n.gridGoToImport,
            onPressed: () => context.goNamed(AppRoute.import.routeName),
          );
  }
}

enum _Tab { move, align }

class _Editor extends ConsumerStatefulWidget {
  const _Editor();

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor>
    with SingleTickerProviderStateMixin {
  /// Altura da área superior sem a imagem, das folgas e da barra de abas.
  static const _fixedHeight =
      AppDimens.gapSm +
      PlaybackCard.chromeHeight +
      AppDimens.gapMd +
      FrameStrip.height +
      AppDimens.gapSm +
      AppDimens.tabBarHeight;

  late final Ticker _ticker = createTicker(_onTick);

  /// O quadro da vez durante a reprodução; `null` quando está parada.
  final _playhead = ValueNotifier<int?>(null);
  var _clock = PlaybackClock(start: 0);
  var _lastTick = Duration.zero;

  var _tab = _Tab.move;
  var _panelOpen = true;

  /// Fração de pixel que sobrou do último arrasto.
  var _dragRest = Offset.zero;

  EditorController get _controller =>
      ref.read(editorControllerProvider.notifier);

  @override
  void dispose() {
    _ticker.dispose();
    _playhead.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final state = ref.read(editorControllerProvider);
    final now = _clock.advance(
      elapsed - _lastTick,
      frameCount: state.frames.length,
      speed: state.speed,
      loop: state.loop,
    );
    _lastTick = elapsed;
    _playhead.value = now.index;
    if (now.finished) _pause();
  }

  void _play() {
    final state = ref.read(editorControllerProvider);
    // Sem repetição, dar play no fim recomeça.
    final atEnd = !state.loop && state.selectedIndex == state.frames.length - 1;
    final start = atEnd ? 0 : state.selectedIndex;
    _clock = PlaybackClock(start: start);
    _lastTick = Duration.zero;
    _playhead.value = start;
    _ticker.start();
  }

  /// Para e seleciona o quadro que está na tela: o que se vê é o que se edita.
  void _pause() {
    final index = _playhead.value;
    if (index == null) return;
    _ticker.stop();
    _playhead.value = null;
    _controller.select(
      math.min(index, ref.read(editorControllerProvider).frames.length - 1),
    );
  }

  void _seek(int index) {
    _pause();
    _controller.select(index);
  }

  void _drag(Offset delta) {
    _pause();
    final frame = ref.read(editorControllerProvider).selected;
    final total = _dragRest + delta;
    final dx = total.dx.truncate();
    final dy = total.dy.truncate();
    _dragRest = total - Offset(dx.toDouble(), dy.toDouble());
    if (dx != 0 || dy != 0) {
      _controller.setPosition(x: frame.x + dx, y: frame.y + dy);
    }
  }

  void _delete() {
    _pause();
    final removed = _controller.removeSelected();
    if (removed == null) return;
    final l10n = AppL10n.of(context);
    final controller = _controller;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.editorFrameDeleted),
          persist: false,
          action: SnackBarAction(
            label: l10n.editorUndo,
            onPressed: () => controller.insert(removed.index, removed.frame),
          ),
        ),
      );
  }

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
    final images = ref.watch(frameImagesProvider).value ?? const {};
    final l10n = AppL10n.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.gutter,
            AppDimens.gapSm,
            AppDimens.gutter,
            AppDimens.gapSm,
          ),
          child: Column(
            children: [
              ValueListenableBuilder(
                valueListenable: _playhead,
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
                    scope: _scope(l10n, state),
                    onPlayPause: playhead == null ? _play : _pause,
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
                onDuplicate: () {
                  _pause();
                  _controller.duplicateSelected();
                },
                onMove: (delta) {
                  _pause();
                  _controller.moveSelected(delta);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
              child: SfBottomPanel(
                open: _panelOpen,
                onToggle: () => setState(() => _panelOpen = !_panelOpen),
                toggleTooltip: _panelOpen
                    ? l10n.a11yHidePanel
                    : l10n.a11yShowPanel,
                action: _tab == _Tab.move
                    ? SfIconToggle(
                        icon: LucideIcons.rotateCcw,
                        value: state.selected.isEdited,
                        tooltip: l10n.a11yResetFrame,
                        onPressed: state.selected.isEdited
                            ? _controller.resetSelected
                            : null,
                      )
                    : null,
                child: switch (_tab) {
                  _Tab.move => MovePanel(
                    frame: state.selected,
                    controller: _controller,
                  ),
                  _Tab.align => AlignPanel(
                    state: state,
                    controller: _controller,
                  ),
                },
              ),
            ),
          ),
        ),
        ColoredBox(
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
        ),
      ],
    );
  }

  /// "Mover" é sempre o quadro selecionado; "Alinhar" pode ser todos.
  Widget _scope(AppL10n l10n, EditorState state) {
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
