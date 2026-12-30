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
  String get a11yDownload => 'Download';

  @override
  String get a11yThemeToLight => 'Switch to light theme';

  @override
  String get a11yThemeToDark => 'Switch to dark theme';

  @override
  String get a11yBack => 'Back to previous screen';

  @override
  String get a11yForward => 'Go to the next screen';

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

  @override
  String get gridAutoFit => 'Auto fit';

  @override
  String get gridColumns => 'Columns';

  @override
  String get gridRows => 'Rows';

  @override
  String gridFramesChip(int count, int width, int height) {
    return '$count frames · $width × $height px each';
  }

  @override
  String get gridAdjust => 'Adjust';

  @override
  String get gridMargin => 'Margin';

  @override
  String get gridSpacing => 'Spacing';

  @override
  String get gridRight => 'Right';

  @override
  String get gridLeft => 'Left';

  @override
  String get gridTop => 'Top';

  @override
  String get gridBottom => 'Bottom';

  @override
  String get gridEditFrames => 'Edit frames';

  @override
  String get gridNoSheet => 'Import a sprite sheet first';

  @override
  String get gridGoToImport => 'Go to import';

  @override
  String get gridDetecting => 'Looking for the grid...';

  @override
  String get gridDetectionFailed =>
      'The grid could not be detected. Adjust columns and rows by hand.';

  @override
  String get gridDetectionLow =>
      'Uncertain detection: check the grid in the preview and adjust if needed.';

  @override
  String get gridSpriteCut => 'Clean cut per sprite';

  @override
  String get gridSpriteCutHint =>
      'Each frame keeps its whole sprite, without pieces of its neighbors.';

  @override
  String a11yGridIncrease(String side) {
    return 'Increase $side';
  }

  @override
  String a11yGridDecrease(String side) {
    return 'Decrease $side';
  }
}
