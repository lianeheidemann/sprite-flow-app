import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:spriteflow/core/theme/app_dimens.dart';

/// Retângulo que escolhe a saturação, da esquerda para a direita, e o brilho,
/// de baixo para cima. A matiz não muda, nem em cinza, branco ou preto.
class SfColorArea extends StatelessWidget {
  const SfColorArea({
    super.key,
    required this.color,
    required this.label,
    required this.onChanged,
  });

  final HSVColor color;

  /// Nome para leitores de tela.
  final String label;
  final ValueChanged<HSVColor> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: SizedBox(
      height: AppDimens.colorAreaHeight,
      child: _DragSurface(
        onChanged: (at) =>
            onChanged(color.withSaturation(at.dx).withValue(1 - at.dy)),
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: _rounded(
                LinearGradient(
                  colors: [
                    const HSVColor.fromAHSV(1, 0, 0, 1).toColor(),
                    _pure(color.hue),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: _rounded(
                LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const HSVColor.fromAHSV(0, 0, 0, 0).toColor(),
                    const HSVColor.fromAHSV(1, 0, 0, 0).toColor(),
                  ],
                ),
              ),
            ),
            _Thumb(
              at: Offset(color.saturation, 1 - color.value),
              size: AppDimens.colorCursorSize,
              color: color.toColor(),
            ),
          ],
        ),
      ),
    ),
  );

  static BoxDecoration _rounded(Gradient gradient) => BoxDecoration(
    gradient: gradient,
    borderRadius: BorderRadius.circular(AppDimens.radiusControl),
  );
}

/// Faixa com todas as matizes. A saturação e o brilho não mudam.
class SfHueBar extends StatelessWidget {
  const SfHueBar({
    super.key,
    required this.color,
    required this.label,
    required this.onChanged,
  });

  /// Todas as matizes, de volta à primeira.
  static final List<Color> hues = [
    for (var hue = 0; hue <= _maxHue; hue += 60) _pure(hue.toDouble()),
  ];
  static const _maxHue = 360;

  final HSVColor color;

  /// Nome para leitores de tela.
  final String label;
  final ValueChanged<HSVColor> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    value: '${color.hue.round()}°',
    child: SizedBox(
      height: AppDimens.hueThumbSize,
      child: _DragSurface(
        // O botão inteiro cabe na largura, também nas pontas.
        inset: AppDimens.hueThumbSize / 2,
        onChanged: (at) => onChanged(color.withHue(at.dx * _maxHue)),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              height: AppDimens.hueBarHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: hues),
                borderRadius: BorderRadius.circular(AppDimens.radiusControl),
              ),
            ),
            _Thumb(
              at: Offset(color.hue / _maxHue, 0.5),
              size: AppDimens.hueThumbSize,
              color: _pure(color.hue),
            ),
          ],
        ),
      ),
    ),
  );
}

Color _pure(double hue) => HSVColor.fromAHSV(1, hue, 1, 1).toColor();

/// Segue o dedo desde o toque e devolve a posição, de 0 a 1. Fica com o gesto:
/// arrastar aqui não rola nem fecha o que está em volta.
class _DragSurface extends StatelessWidget {
  const _DragSurface({
    required this.onChanged,
    required this.child,
    this.inset = 0,
  });

  final ValueChanged<Offset> onChanged;
  final Widget child;

  /// Folga nos dois lados, que conta como a ponta.
  final double inset;

  void _follow(BuildContext context, Offset position) {
    final size = context.size!;
    onChanged(
      Offset(
        ((position.dx - inset) / (size.width - 2 * inset)).clamp(0, 1),
        (position.dy / size.height).clamp(0, 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    gestures: {
      EagerGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
            EagerGestureRecognizer.new,
            (_) {},
          ),
    },
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) => _follow(context, event.localPosition),
      onPointerMove: (event) => _follow(context, event.localPosition),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: inset),
        child: child,
      ),
    ),
  );
}

/// Anel claro em volta de [color], com o centro em [at].
class _Thumb extends StatelessWidget {
  const _Thumb({required this.at, required this.size, required this.color});

  /// De 0 a 1, nos dois sentidos.
  final Offset at;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Positioned.fill(
      child: CustomSingleChildLayout(
        delegate: _CenterAt(at),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(
              color: scheme.onPrimary,
              width: AppDimens.swatchSelectedBorder,
            ),
          ),
        ),
      ),
    );
  }
}

class _CenterAt extends SingleChildLayoutDelegate {
  const _CenterAt(this.at);

  final Offset at;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      const BoxConstraints();

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      Offset(size.width * at.dx, size.height * at.dy) -
      childSize.center(Offset.zero);

  @override
  bool shouldRelayout(_CenterAt old) => old.at != at;
}
