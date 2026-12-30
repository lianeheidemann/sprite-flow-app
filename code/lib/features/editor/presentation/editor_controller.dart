import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/features/editor/domain/editor_frame.dart';
import 'package:spriteflow/features/editor/domain/frame_alignment.dart';
import 'package:spriteflow/features/editor/domain/playback_clock.dart';
import 'package:spriteflow/features/grid/domain/sprite_slicer.dart';
import 'package:spriteflow/features/grid/presentation/frames_controller.dart';

@immutable
class EditorState {
  const EditorState({
    required this.frames,
    this.selectedIndex = 0,
    this.alignAll = true,
    this.loop = true,
    this.speed = 100,
    this.darkBackground = false,
    this.showBounds = true,
  });

  final List<EditorFrame> frames;
  final int selectedIndex;

  /// Se "Alinhar" vale para todos os quadros ou só para o selecionado.
  /// "Mover" é sempre só o selecionado.
  final bool alignAll;

  final bool loop;

  /// Velocidade da prévia, em porcentagem.
  final int speed;

  final bool darkBackground;

  /// Mostra o contorno da área do quadro.
  final bool showBounds;

  EditorFrame get selected => frames[selectedIndex];

  /// Os quadros que "Alinhar" altera.
  List<EditorFrame> get alignTargets => alignAll ? frames : [selected];

  EditorState copyWith({
    List<EditorFrame>? frames,
    int? selectedIndex,
    bool? alignAll,
    bool? loop,
    int? speed,
    bool? darkBackground,
    bool? showBounds,
  }) => EditorState(
    frames: frames ?? this.frames,
    selectedIndex: selectedIndex ?? this.selectedIndex,
    alignAll: alignAll ?? this.alignAll,
    loop: loop ?? this.loop,
    speed: speed ?? this.speed,
    darkBackground: darkBackground ?? this.darkBackground,
    showBounds: showBounds ?? this.showBounds,
  );
}

/// As edições dos quadros. Recomeçam quando a folha é recortada de novo.
class EditorController extends Notifier<EditorState> {
  var _nextId = 0;

  @override
  EditorState build() {
    final sources = ref.watch(framesControllerProvider.select((f) => f.value));
    return EditorState(
      frames: [
        for (final source in sources ?? const <SpriteFrame>[])
          EditorFrame(id: _nextId++, source: source),
      ],
    );
  }

  void select(int index) {
    if (index < 0 || index >= state.frames.length) return;
    state = state.copyWith(selectedIndex: index);
  }

  /// Vai para o quadro anterior (−1) ou próximo (+1), dando a volta.
  void step(int delta) {
    final count = state.frames.length;
    if (count > 0) select((state.selectedIndex + delta) % count);
  }

  // Mover: só o quadro selecionado.

  void setPosition({int? x, int? y}) =>
      _editSelected((f) => f.movedTo(x: x, y: y));

  void setTrim({int? spacing, int? top, int? bottom, int? left, int? right}) =>
      _editSelected(
        (f) => f.trimmed(
          spacing: spacing,
          top: top,
          bottom: bottom,
          left: left,
          right: right,
        ),
      );

  void resetSelected() =>
      _editSelected((f) => EditorFrame(id: f.id, source: f.source));

  void _editSelected(EditorFrame Function(EditorFrame frame) change) {
    if (state.frames.isEmpty) return;
    state = state.copyWith(
      frames: [...state.frames]..[state.selectedIndex] = change(state.selected),
    );
  }

  // Alinhar

  void align(FrameAlignment alignment) {
    if (!state.alignAll) {
      _editSelected((f) => alignFrame(f, alignment));
      return;
    }
    state = state.copyWith(
      frames: [for (final f in state.frames) alignFrame(f, alignment)],
    );
  }

  void toggleAlignAll() => state = state.copyWith(alignAll: !state.alignAll);

  // Lista de quadros

  /// Duplica o selecionado e seleciona a cópia.
  void duplicateSelected() {
    if (state.frames.isEmpty) return;
    insert(state.selectedIndex + 1, state.selected.withId(_nextId++));
  }

  /// Tira o selecionado e o devolve, para poder desfazer. O último quadro não
  /// sai.
  ({int index, EditorFrame frame})? removeSelected() {
    if (state.frames.length < 2) return null;
    final index = state.selectedIndex;
    final frames = [...state.frames];
    final frame = frames.removeAt(index);
    state = state.copyWith(
      frames: frames,
      selectedIndex: index.clamp(0, frames.length - 1),
    );
    return (index: index, frame: frame);
  }

  void insert(int index, EditorFrame frame) {
    final at = index.clamp(0, state.frames.length);
    state = state.copyWith(
      frames: [...state.frames]..insert(at, frame),
      selectedIndex: at,
    );
  }

  /// Troca o selecionado de lugar com o vizinho, na ordem da animação.
  void moveSelected(int delta) {
    final from = state.selectedIndex;
    final to = from + delta;
    if (to < 0 || to >= state.frames.length) return;
    final frames = [...state.frames];
    frames.insert(to, frames.removeAt(from));
    state = state.copyWith(frames: frames, selectedIndex: to);
  }

  // Prévia

  void toggleLoop() => state = state.copyWith(loop: !state.loop);

  void nextSpeed() {
    final next = playbackSpeeds.indexOf(state.speed) + 1;
    state = state.copyWith(speed: playbackSpeeds[next % playbackSpeeds.length]);
  }

  void toggleDarkBackground() =>
      state = state.copyWith(darkBackground: !state.darkBackground);

  void toggleBounds() => state = state.copyWith(showBounds: !state.showBounds);
}

final editorControllerProvider =
    NotifierProvider<EditorController, EditorState>(EditorController.new);
