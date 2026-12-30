import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:spriteflow/app/app.dart';
import 'package:spriteflow/core/preferences/saved_choice.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lidas antes de abrir, para a interface não mudar de tamanho à vista.
  SharedPreferences? preferences;
  try {
    preferences = await SharedPreferences.getInstance();
  } on Object {
    // Sem elas, o app abre com os valores padrão.
  }
  runApp(
    ProviderScope(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
      child: const SpriteFlowApp(),
    ),
  );
}
