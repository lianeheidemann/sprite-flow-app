import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Onde as preferências ficam guardadas. O `main` coloca o valor real; sem ele,
/// como nos testes, a escolha vale só enquanto o app está aberto.
final preferencesProvider = Provider<SharedPreferences?>((_) => null);

/// Tamanho de toda a interface: 1 é o tamanho normal.
class InterfaceScaleController extends Notifier<double> {
  static const min = 0.5;
  static const max = 1.2;

  /// De 5 em 5%.
  static const divisions = 14;
  static const _key = 'interface_scale';

  /// O passo mais próximo, dentro dos limites.
  static double normalize(double scale) =>
      (scale.clamp(min, max) * 20).round() / 20;

  @override
  double build() {
    final saved = ref.watch(preferencesProvider)?.get(_key);
    return saved is double ? normalize(saved) : 1;
  }

  void set(double scale) {
    state = normalize(scale);
    // Se não der para guardar, a escolha ainda vale até o app fechar.
    ref.read(preferencesProvider)?.setDouble(_key, state).ignore();
  }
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
