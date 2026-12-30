import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spriteflow/core/l10n/generated/app_localizations.dart';

/// Idioma padrão do app.
///
/// Fixo em pt-BR de propósito: [AppL10n.supportedLocales] é gerado em ordem
/// alfabética a partir dos ARB, então o primeiro item não é o padrão desejado.
const defaultLocale = Locale('pt');

/// Idioma ativo.
///
/// Adicionar um idioma é adicionar um ARB em `lib/core/l10n`; nada aqui muda.
/// A escolha vale só enquanto o app está aberto.
class LocaleController extends Notifier<Locale> {
  @override
  Locale build() => defaultLocale;

  void set(Locale locale) => state = locale;

  /// Avança para o próximo idioma — comportamento do ícone de globo.
  void next() {
    final locales = AppL10n.supportedLocales;
    final i = locales.indexOf(state);
    state = locales[(i + 1) % locales.length];
  }
}

final localeControllerProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);
