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

  @override
  String get importAddImage => 'Add image';

  @override
  String get importAddImageHint => 'Sprite sheet PNG';

  @override
  String importSheetLabel(String name, int width, int height) {
    return '$name · $width × $height px';
  }

  @override
  String get importChooseAnother => 'Choose another file';

  @override
  String get importContinue => 'Continue';

  @override
  String get importErrorNotAnImage => 'Couldn\'t read that PNG';

  @override
  String get importErrorUnreadable => 'Couldn\'t open the file';

  @override
  String get importErrorUnknown => 'Something went wrong while importing';

  @override
  String get importRetry => 'Try again';
}
