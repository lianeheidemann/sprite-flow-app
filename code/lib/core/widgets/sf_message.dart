import 'package:flutter/material.dart';

/// Aviso curto no pé da tela, no lugar do anterior. [action] acrescenta um
/// botão, como "Desfazer".
void showSfMessage(
  BuildContext context,
  String message, {
  ({String label, VoidCallback onPressed})? action,
}) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        // Some sozinho mesmo com o botão.
        persist: false,
        action: action == null
            ? null
            : SnackBarAction(label: action.label, onPressed: action.onPressed),
      ),
    );
}
