import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/import/domain/eraser_stroke.dart';

/// A folha com os traços da borracha. Um dedo desenha; dois aproximam e movem.
class EraserView extends StatefulWidget {
  const EraserView({
    super.key,
    required this.image,
    required this.area,
    required this.strokes,
    required this.size,
    required this.color,
    required this.onStroke,
    this.onPick,
    this.enabled = true,
  });

  final ui.Image image;

  /// A parte da folha que aparece.
  final PixelRect area;
  final List<EraserStroke> strokes;

  /// O próximo traço.
  final int size;
  final int? color;
  final ValueChanged<EraserStroke> onStroke;

  /// Com o conta-gotas, o toque escolhe um ponto em vez de desenhar.
  final ValueChanged<PixelPoint>? onPick;
  final bool enabled;

  @override
  State<EraserView> createState() => _EraserViewState();
}

/// O traço em andamento.
typedef _Drawing = ({
  int pointer,
  Duration since,
  EraserStroke stroke,
  StrokeCoverage coverage,
});

class _EraserViewState extends State<EraserView> {
  /// Um segundo dedo neste tempo era o começo de um gesto de aproximar.
  static const _pinchDelay = Duration(milliseconds: 300);

  /// Tamanho máximo de um pixel da folha na tela.
  static const _maxPixel = 32.0;

  final _paths = Expando<Path>();
  final _pointers = <int, Offset>{};
  _Drawing? _drawing;

  /// Depois de dois dedos, só volta a desenhar quando todos saem.
  var _navigating = false;
  var _viewport = Size.zero;
  var _zoom = 1.0;

  /// O quanto o centro da folha está longe do centro da área visível.
  var _pan = Offset.zero;

  double get _fitScale => math.min(
    _viewport.width / widget.area.width,
    _viewport.height / widget.area.height,
  );

  double get _scale => _fitScale * _zoom;

  Offset get _origin =>
      _viewport.center(Offset.zero) +
      _pan -
      Offset(widget.area.width * _scale / 2, widget.area.height * _scale / 2);

  PixelPoint _pixelAt(Offset position) {
    final local = (position - _origin) / _scale;
    return (
      x: local.dx.floor() + widget.area.left,
      y: local.dy.floor() + widget.area.top,
    );
  }

  void _down(PointerDownEvent event) {
    if (!widget.enabled) return;
    _pointers[event.pointer] = event.localPosition;
    if (_pointers.length > 1) {
      final drawing = _drawing;
      if (drawing != null && event.timeStamp - drawing.since > _pinchDelay) {
        _finish();
      }
      setState(() => _drawing = null);
      _navigating = true;
      return;
    }
    final point = _pixelAt(event.localPosition);
    if (widget.onPick case final onPick?) {
      onPick(point);
      return;
    }
    final stroke = EraserStroke(
      points: [point],
      size: widget.size,
      color: widget.color,
    );
    setState(
      () => _drawing = (
        pointer: event.pointer,
        since: event.timeStamp,
        stroke: stroke,
        coverage: StrokeCoverage.of(stroke),
      ),
    );
  }

  void _move(PointerMoveEvent event) {
    final from = _pointers[event.pointer];
    if (from == null) return;
    if (_navigating) {
      if (_pointers.length > 1) _navigate(event.pointer, event.localPosition);
      _pointers[event.pointer] = event.localPosition;
      return;
    }
    _pointers[event.pointer] = event.localPosition;
    final drawing = _drawing;
    if (drawing == null || drawing.pointer != event.pointer) return;
    final point = _pixelAt(event.localPosition);
    if (point == drawing.stroke.points.last) return;
    setState(() {
      drawing.stroke.points.add(point);
      drawing.coverage.add(point);
    });
  }

  /// Um dos dois dedos foi para [to]: aproxima e move em volta deles.
  void _navigate(int pointer, Offset to) {
    final other = _pointers.entries
        .firstWhere((entry) => entry.key != pointer)
        .value;
    final from = _pointers[pointer]!;
    final before = (from - other).distance;
    final after = (to - other).distance;
    final (focus, moved) = ((from + other) / 2, (to + other) / 2);
    final local = (focus - _origin) / _scale;
    setState(() {
      if (before > 0) {
        _zoom = (_zoom * after / before).clamp(
          1.0,
          math.max(1.0, _maxPixel / _fitScale),
        );
      }
      // O ponto entre os dedos continua embaixo deles.
      _pan += moved - (_origin + local * _scale);
      final free = Offset(
        math.max(0, (widget.area.width * _scale - _viewport.width) / 2),
        math.max(0, (widget.area.height * _scale - _viewport.height) / 2),
      );
      _pan = Offset(
        _pan.dx.clamp(-free.dx, free.dx),
        _pan.dy.clamp(-free.dy, free.dy),
      );
    });
  }

  void _up(PointerEvent event, {required bool keep}) {
    _pointers.remove(event.pointer);
    if (_drawing?.pointer == event.pointer) {
      if (keep) _finish();
      setState(() => _drawing = null);
    }
    if (_pointers.isEmpty) _navigating = false;
  }

  void _finish() {
    if (_drawing case final drawing?) {
      _paths[drawing.stroke] = pathOfCoverage(drawing.coverage);
      widget.onStroke(drawing.stroke);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _viewport = constraints.biggest;
      if (_viewport.isEmpty) return const SizedBox.shrink();
      final sf = context.sf;
      final (origin, scale) = (_origin, _scale);
      final sheet = origin & (_sizeOf(widget.area) * scale);
      final drawing = _drawing;
      return Semantics(
        label: AppL10n.of(context).eraserOpen,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: (event) => _up(event, keep: true),
          onPointerCancel: (event) => _up(event, keep: false),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.radiusControl),
            child: Stack(
              children: [
                Positioned.fromRect(
                  rect: sheet.intersect(Offset.zero & _viewport),
                  child: SfCheckerboard(
                    dark: sf.checkerDark,
                    light: sf.checkerLight,
                    child: const SizedBox.expand(),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: EraserPainter(
                      image: widget.image,
                      area: widget.area,
                      origin: origin,
                      scale: scale,
                      strokes: [
                        for (final stroke in widget.strokes)
                          (
                            path: _paths[stroke] ??= pathOfCoverage(
                              StrokeCoverage.of(stroke),
                            ),
                            color: stroke.color,
                          ),
                        if (drawing != null)
                          (
                            path: pathOfCoverage(drawing.coverage),
                            color: drawing.stroke.color,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  static Size _sizeOf(PixelRect area) =>
      Size(area.width.toDouble(), area.height.toDouble());
}

/// Os pixels de [coverage], prontos para pintar.
@visibleForTesting
Path pathOfCoverage(StrokeCoverage coverage) {
  final path = Path();
  coverage.rows.forEach((y, spans) {
    for (final span in spans) {
      path.addRect(
        Rect.fromLTRB(
          span.start.toDouble(),
          y.toDouble(),
          span.end.toDouble(),
          y + 1.0,
        ),
      );
    }
  });
  return path;
}

/// A folha com os traços por cima, no lugar e no tamanho da tela.
@visibleForTesting
class EraserPainter extends CustomPainter {
  const EraserPainter({
    required this.image,
    required this.area,
    required this.origin,
    required this.scale,
    required this.strokes,
  });

  final ui.Image image;
  final PixelRect area;
  final Offset origin;
  final double scale;
  final List<({Path path, int? color})> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final sheet = Rect.fromLTWH(
      area.left.toDouble(),
      area.top.toDouble(),
      area.width.toDouble(),
      area.height.toDouble(),
    );
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(origin.dx, origin.dy)
      ..scale(scale)
      ..translate(-sheet.left, -sheet.top)
      ..clipRect(sheet)
      // Em uma camada, para apagar a folha sem apagar o xadrez atrás dela.
      ..saveLayer(sheet, Paint())
      ..drawImageRect(
        image,
        sheet,
        sheet,
        // Pixel art: interpolar borraria os quadros.
        Paint()..filterQuality = FilterQuality.none,
      );
    for (final (:path, :color) in strokes) {
      canvas.drawPath(
        path,
        Paint()
          ..isAntiAlias = false
          ..blendMode = color == null ? BlendMode.clear : BlendMode.src
          ..color = Color(0xFF000000 | (color ?? 0)),
      );
    }
    canvas.restore();
  }

  // Um traço em andamento muda a cada movimento.
  @override
  bool shouldRepaint(EraserPainter old) => true;
}
