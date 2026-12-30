import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spriteflow/core/preferences/saved_choice.dart';

/// Tamanho de toda a interface: 1 é o tamanho normal.
class InterfaceScaleController extends SavedChoice<double> {
  static const min = 0.5;
  static const max = 1.2;

  /// De 5 em 5%.
  static const divisions = 14;

  /// O passo mais próximo, dentro dos limites.
  static double normalize(double scale) =>
      (scale.clamp(min, max) * 20).round() / 20;

  @override
  String get key => 'interface_scale';

  @override
  double decode(Object? saved) => saved is double ? normalize(saved) : 1;

  @override
  Object encode(double value) => value;

  @override
  void set(double value) => super.set(normalize(value));
}

final interfaceScaleProvider =
    NotifierProvider<InterfaceScaleController, double>(
      InterfaceScaleController.new,
    );

/// Monta [child] como se a tela tivesse outro tamanho e o amplia até ocupar a
/// tela real. Textos, ícones, botões e espaços mudam juntos.
class InterfaceScale extends StatelessWidget {
  const InterfaceScale({super.key, required this.scale, required this.child});

  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        size: media.size / scale,
        devicePixelRatio: media.devicePixelRatio * scale,
        padding: media.padding / scale,
        viewPadding: media.viewPadding / scale,
        viewInsets: media.viewInsets / scale,
        systemGestureInsets: media.systemGestureInsets / scale,
      ),
      child: LayoutBuilder(
        builder: (_, constraints) => FittedBox(
          fit: BoxFit.fill,
          child: SizedBox.fromSize(
            size: constraints.biggest / scale,
            child: child,
          ),
        ),
      ),
    );
  }
}
