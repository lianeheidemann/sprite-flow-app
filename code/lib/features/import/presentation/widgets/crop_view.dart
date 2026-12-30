import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/core/l10n/generated/app_localizations.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';
import 'package:spriteflow/core/theme/sf_colors.dart';
import 'package:spriteflow/core/widgets/widgets.dart';
import 'package:spriteflow/features/import/domain/crop_area.dart';
import 'package:spriteflow/features/import/domain/sprite_sheet.dart';

/// A imagem inteira com a área do recorte por cima. Arrastar uma borda ou um
/// canto muda o tamanho; arrastar o meio move a área.
class CropView extends StatefulWidget {
  const CropView({
    super.key,
    required this.sheet,
    required this.area,
    required this.onChanged,
  });

  final SpriteSheet sheet;
  final PixelRect area;

  /// `null` trava a área.
  final ValueChanged<PixelRect>? onChanged;

  @override
  State<CropView> createState() => _CropViewState();
}

typedef _Drag = ({
  PixelRect area,
  Offset from,
  CropGrip horizontal,
  CropGrip vertical,
});

class _CropViewState extends State<CropView> {
  _Drag? _drag;

  /// O que [position] segura no eixo que vai de [start] a [end].
  static CropGrip _gripAt(double position, double start, double end) {
    // Em uma área pequena, o meio continua livre para movê-la.
    final reach = math.min(AppDimens.cropHandleReach, (end - start) / 3);
    if (position <= start + reach) return CropGrip.start;
    if (position >= end - reach) return CropGrip.end;
    return CropGrip.move;
  }

  void _start(Offset position, double scale) {
    final area = widget.area;
    var horizontal = _gripAt(
      position.dx,
      area.left * scale,
      area.right * scale,
    );
    var vertical = _gripAt(position.dy, area.top * scale, area.bottom * scale);
    // Ao segurar uma borda, o outro eixo fica parado.
    if (horizontal != vertical) {
      if (horizontal == CropGrip.move) horizontal = CropGrip.none;
      if (vertical == CropGrip.move) vertical = CropGrip.none;
    }
    _drag = (
      area: area,
      from: position,
      horizontal: horizontal,
      vertical: vertical,
    );
  }

  void _update(Offset position, double scale) {
    final drag = _drag;
    if (drag == null) return;
    final moved = (position - drag.from) / scale;
    final sheet = widget.sheet;
    final area = dragCrop(
      drag.area,
      horizontal: drag.horizontal,
      vertical: drag.vertical,
      dx: moved.dx.round(),
      dy: moved.dy.round(),
      bounds: (width: sheet.width, height: sheet.height),
    );
    if (area != widget.area) widget.onChanged?.call(area);
  }

  @override
  Widget build(BuildContext context) {
    const reach = AppDimens.cropHandleReach;
    final sheet = widget.sheet;
    final sf = context.sf;
    final scheme = Theme.of(context).colorScheme;
    final enabled = widget.onChanged != null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.max(
          0.0,
          math.min(
            (constraints.maxWidth - 2 * reach) / sheet.width,
            (constraints.maxHeight - 2 * reach) / sheet.height,
          ),
        );
        if (scale == 0) return const SizedBox.shrink();
        const inset = Offset(reach, reach);
        return Center(
          child: Semantics(
            label: AppL10n.of(context).cropApply,
            // A folga em volta deixa segurar as bordas que encostam no fim da
            // imagem.
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              dragStartBehavior: DragStartBehavior.down,
              onPanStart: enabled
                  ? (d) => _start(d.localPosition - inset, scale)
                  : null,
              onPanUpdate: enabled
                  ? (d) => _update(d.localPosition - inset, scale)
                  : null,
              onPanEnd: enabled ? (_) => _drag = null : null,
              child: Padding(
                padding: const EdgeInsets.all(reach),
                child: SizedBox(
                  width: sheet.width * scale,
                  height: sheet.height * scale,
                  child: SfCheckerboard(
                    dark: sf.checkerDark,
                    light: sf.checkerLight,
                    child: CustomPaint(
                      foregroundPainter: _CropPainter(
                        area: widget.area,
                        scale: scale,
                        color: scheme.primary,
                        handleColor: scheme.onSurface,
                        shade: Theme.of(context).scaffoldBackgroundColor
                            .withValues(alpha: 0.75),
                      ),
                      child: Image.memory(
                        sheet.bytes,
                        fit: BoxFit.fill,
                        // Pixel art: interpolar borraria os quadros.
                        filterQuality: FilterQuality.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CropPainter extends CustomPainter {
  const _CropPainter({
    required this.area,
    required this.scale,
    required this.color,
    required this.handleColor,
    required this.shade,
  });

  final PixelRect area;
  final double scale;
  final Color color;
  final Color handleColor;

  /// Cobre o que fica de fora.
  final Color shade;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(
      area.left * scale,
      area.top * scale,
      area.right * scale,
      area.bottom * scale,
    );
    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addRect(rect),
        Paint()..color = shade,
      )
      ..drawRect(
        rect,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke,
      );
    final fill = Paint()..color = handleColor;
    final border = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    for (final corner in [
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ]) {
      canvas
        ..drawCircle(corner, AppDimens.cropHandleRadius, fill)
        ..drawCircle(corner, AppDimens.cropHandleRadius, border);
    }
  }

  @override
  bool shouldRepaint(_CropPainter old) =>
      old.area != area ||
      old.scale != scale ||
      old.color != color ||
      old.handleColor != handleColor ||
      old.shade != shade;
}
