import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Onde as preferências ficam guardadas. O `main` coloca o valor real; sem ele,
/// como nos testes, a escolha vale só enquanto o app está aberto.
final preferencesProvider = Provider<SharedPreferences?>((_) => null);

/// Uma escolha da pessoa, que continua a mesma ao abrir o app de novo.
///
/// Não mude a [key] de uma escolha já publicada: quem atualizasse o app
/// perderia o que tinha escolhido.
abstract class SavedChoice<T> extends Notifier<T> {
  /// O nome da escolha nas preferências.
  String get key;

  /// O valor guardado, ou o padrão quando [saved] não serve: na primeira vez
  /// ele é `null`.
  T decode(Object? saved);

  /// Como [value] é guardado: um `double` ou um `String`.
  Object encode(T value);

  @override
  T build() => decode(ref.watch(preferencesProvider)?.get(key));

  void set(T value) {
    state = value;
    final preferences = ref.read(preferencesProvider);
    // Se não der para guardar, a escolha ainda vale até o app fechar.
    switch (encode(value)) {
      case final double number:
        preferences?.setDouble(key, number).ignore();
      case final Object other:
        preferences?.setString(key, '$other').ignore();
    }
  }
}

/// Uma escolha entre poucas opções, que passa para a próxima a cada toque. A
/// primeira é a padrão.
class CyclingChoice<T extends Enum> extends SavedChoice<T> {
  CyclingChoice(this.key, this._options);

  @override
  final String key;
  final List<T> _options;

  @override
  T decode(Object? saved) => _options.asNameMap()[saved] ?? _options.first;

  @override
  Object encode(T value) => value.name;

  /// Depois da última, volta à primeira.
  void next() => set(_options[(state.index + 1) % _options.length]);
}
