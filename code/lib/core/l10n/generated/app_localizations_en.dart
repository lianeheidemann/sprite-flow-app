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

  @override
  String get editorMove => 'Move';

  @override
  String get editorAlign => 'Align';

  @override
  String get editorPositionX => 'Position X';

  @override
  String get editorPositionY => 'Position Y';

  @override
  String editorFrame(int number) {
    return 'Frame $number';
  }

  @override
  String editorFrameOf(int number, int count) {
    return 'Frame $number of $count';
  }

  @override
  String get editorAll => 'All';

  @override
  String get editorFrameDeleted => 'Frame deleted';

  @override
  String get editorUndo => 'Undo';

  @override
  String get editorNoFrames => 'Set the grid first';

  @override
  String get editorGoToGrid => 'Go to grid';

  @override
  String get a11yPlay => 'Play';

  @override
  String get a11yPause => 'Pause';

  @override
  String get a11yPreviousFrame => 'Previous frame';

  @override
  String get a11yNextFrame => 'Next frame';

  @override
  String get a11yDarkBackground => 'Dark background';

  @override
  String get a11yFrameBounds => 'Frame outline';

  @override
  String get a11yLoop => 'Loop';

  @override
  String a11ySpeed(int percent) {
    return 'Speed: $percent%';
  }

  @override
  String get a11yMoreFrames => 'See more frames';

  @override
  String get a11yDeleteFrame => 'Delete frame';

  @override
  String get a11yDuplicateFrame => 'Duplicate frame';

  @override
  String get a11yMoveFrameBack => 'Move back';

  @override
  String get a11yMoveFrameForward => 'Move forward';

  @override
  String get a11yResetFrame => 'Reset frame';

  @override
  String get a11yHidePanel => 'Hide panel';

  @override
  String get a11yShowPanel => 'Show panel';

  @override
  String get a11yAlignScope => 'Align all or just one';

  @override
  String get a11yAlignLeft => 'Align left';

  @override
  String get a11yAlignCenterX => 'Center horizontally';

  @override
  String get a11yAlignRight => 'Align right';

  @override
  String get a11yAlignTop => 'Align top';

  @override
  String get a11yAlignCenterY => 'Center vertically';

  @override
  String get a11yAlignBottom => 'Align bottom';
}
