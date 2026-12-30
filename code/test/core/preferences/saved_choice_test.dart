import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spriteflow/core/preferences/saved_choice.dart';
import 'package:spriteflow/core/theme/interface_scale.dart';
import 'package:spriteflow/features/grid/presentation/controllers/grid_colors.dart';

enum _Fruit { apple, banana, grape }

final _fruitProvider = NotifierProvider<CyclingChoice<_Fruit>, _Fruit>(
  () => CyclingChoice('fruit', _Fruit.values),
);

Future<ProviderContainer> _open([Map<String, Object>? saved]) async {
  if (saved != null) SharedPreferences.setMockInitialValues(saved);
  final container = ProviderContainer(
    overrides: [
      preferencesProvider.overrideWithValue(
        await SharedPreferences.getInstance(),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('cada toque passa para a próxima, e a última volta à primeira', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final choice = container.read(_fruitProvider.notifier);
    final seen = [
      for (var i = 0; i < 4; i++)
        () {
          final now = container.read(_fruitProvider);
          choice.next();
          return now;
        }(),
    ];
    expect(seen, [_Fruit.apple, _Fruit.banana, _Fruit.grape, _Fruit.apple]);
  });

  test('a escolha continua ao abrir de novo', () async {
    final first = await _open({});
    first.read(_fruitProvider.notifier).set(_Fruit.grape);
    expect((await _open()).read(_fruitProvider), _Fruit.grape);
  });

  test('um valor guardado que não serve vira o padrão', () async {
    for (final saved in <Object>['melancia', 3, 1.5]) {
      final container = await _open({'fruit': saved});
      expect(container.read(_fruitProvider), _Fruit.apple, reason: '$saved');
    }
    final container = await _open({'interface_scale': 'grande'});
    expect(container.read(interfaceScaleProvider), 1);
  });

  // Mudar uma chave apagaria a escolha de quem atualiza o app.
  test('as preferências de versões anteriores continuam valendo', () async {
    final container = await _open({
      'interface_scale': 0.7,
      'grid_line_color': 'red',
      'grid_background': 'black',
    });
    expect(container.read(interfaceScaleProvider), 0.7);
    expect(container.read(gridLineColorProvider), GridLineColor.red);
    expect(container.read(gridBackgroundProvider), GridBackground.black);
  });
}
