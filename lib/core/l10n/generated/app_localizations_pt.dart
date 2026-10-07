// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppL10nPt extends AppL10n {
  AppL10nPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'SpriteFlow';

  @override
  String get navImport => 'Importar';

  @override
  String get navGrid => 'Grade';

  @override
  String get navEditor => 'Editor';

  @override
  String get navExport => 'Exportar';

  @override
  String get navSettings => 'Configurações';

  @override
  String get a11ySettings => 'Configurações';

  @override
  String get a11yLanguage => 'Idioma';

  @override
  String get a11yShare => 'Compartilhar';

  @override
  String get a11yDownload => 'Baixar';

  @override
  String get a11yThemeToLight => 'Mudar para o tema claro';

  @override
  String get a11yThemeToDark => 'Mudar para o tema escuro';

  @override
  String get placeholderHeadline => 'Em construção';

  @override
  String placeholderBody(int stage) {
    return 'Esta tela chega na ETAPA $stage.';
  }
}
