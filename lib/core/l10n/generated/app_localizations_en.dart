// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SpriteFlow';

  @override
  String get navImport => 'Import';

  @override
  String get navGrid => 'Grid';

  @override
  String get navEditor => 'Editor';

  @override
  String get navExport => 'Export';

  @override
  String get navSettings => 'Settings';

  @override
  String get a11ySettings => 'Settings';

  @override
  String get a11yLanguage => 'Language';

  @override
  String get a11yShare => 'Share';

  @override
  String get a11yDownload => 'Download';

  @override
  String get a11yThemeToLight => 'Switch to light theme';

  @override
  String get a11yThemeToDark => 'Switch to dark theme';

  @override
  String get placeholderHeadline => 'Under construction';

  @override
  String placeholderBody(int stage) {
    return 'This screen arrives in STAGE $stage.';
  }
}
