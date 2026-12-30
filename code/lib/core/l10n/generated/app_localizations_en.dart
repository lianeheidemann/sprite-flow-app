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
  String commonFileLabel(String name, int width, int height) {
    return '$name · $width × $height px';
  }

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonOk => 'OK';

  @override
  String get commonUndo => 'Undo';

  @override
  String commonPixels(int value) {
    return '$value px';
  }

  @override
  String commonFramesChip(int count, int width, int height) {
    return '$count frames · $width × $height px each';
  }

  @override
  String get commonSpacing => 'Spacing';

  @override
  String get commonRight => 'Right';

  @override
  String get commonLeft => 'Left';

  @override
  String get commonTop => 'Top';

  @override
  String get commonBottom => 'Bottom';

  @override
  String get commonNoSheet => 'Import a sprite sheet first';

  @override
  String get commonGoToImport => 'Go to import';

  @override
  String commonPercent(int value) {
    return '$value%';
  }

  @override
  String get a11ySettings => 'Settings';

  @override
  String get a11yLanguage => 'Language';

  @override
  String get a11yDownload => 'Download';

  @override
  String get a11yBack => 'Back to previous screen';

  @override
  String get a11yForward => 'Go to the next screen';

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

  @override
  String get importAddImage => 'Add image';

  @override
  String get importAddImageHint => 'PNG or JPG';

  @override
  String get importChooseAnother => 'Choose another file';

  @override
  String get importContinue => 'Continue';

  @override
  String get importErrorNotAnImage => 'Couldn\'t read that image';

  @override
  String get importErrorUnreadable => 'Couldn\'t open the file';

  @override
  String get importErrorUnknown => 'Something went wrong while importing';

  @override
  String get cropOpen => 'Crop image';

  @override
  String get cropApply => 'Crop';

  @override
  String get cropReset => 'Whole image';

  @override
  String cropSize(int width, int height) {
    return '$width × $height px';
  }

  @override
  String get cropFailed => 'Could not crop';

  @override
  String get eraserOpen => 'Erase parts of the image';

  @override
  String get eraserTransparent => 'Make transparent';

  @override
  String get eraserPaint => 'Paint with a color';

  @override
  String get eraserPick => 'Pick color from image';

  @override
  String get eraserSize => 'Size';

  @override
  String get eraserApply => 'Apply';

  @override
  String get eraserFailed => 'Could not erase';

  @override
  String get colorTitle => 'Brush color';

  @override
  String get colorCode => 'Color code';

  @override
  String get colorHue => 'Hue';

  @override
  String get colorSaturation => 'Saturation';

  @override
  String get colorBrightness => 'Brightness';

  @override
  String get colorCustom => 'Other color';

  @override
  String get gridAutoFit => 'Auto fit';

  @override
  String get gridColumns => 'Columns';

  @override
  String get gridRows => 'Rows';

  @override
  String get gridAdjust => 'Adjust';

  @override
  String get gridMargin => 'Margin';

  @override
  String get gridEditFrames => 'Edit frames';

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
  String get gridLinesWhite => 'White lines';

  @override
  String get gridLinesBlack => 'Black lines';

  @override
  String get gridLinesRed => 'Red lines';

  @override
  String get gridBackgroundStandard => 'Default background';

  @override
  String get gridBackgroundWhite => 'White background';

  @override
  String get gridBackgroundBlack => 'Black background';

  @override
  String get editorMove => 'Move';

  @override
  String get editorAlign => 'Align';

  @override
  String get editorSpeed => 'Speed';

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
  String get editorDuplicate => 'Duplicate';

  @override
  String get editorDelete => 'Delete';

  @override
  String get editorNoFrames => 'Set the grid first';

  @override
  String get editorGoToGrid => 'Go to grid';

  @override
  String get exportCanvas => 'Canvas';

  @override
  String get exportAnimation => 'Animation';

  @override
  String get exportFrames => 'Frames';

  @override
  String exportPixels(int width, int height) {
    return '$width × $height px';
  }

  @override
  String exportFps(int fps) {
    return '$fps FPS';
  }

  @override
  String exportFpsLoop(int fps) {
    return '$fps FPS · loop';
  }

  @override
  String exportFramesDuration(int count, String seconds) {
    return '$count · $seconds s';
  }

  @override
  String get exportFormat => 'Format';

  @override
  String get exportFormatGif => 'GIF';

  @override
  String get exportFormatApng => 'APNG';

  @override
  String get exportFormatSheet => 'Sprite sheet';

  @override
  String get exportFormatZip => 'PNG (ZIP)';

  @override
  String get exportFormatWebp => 'WebP';

  @override
  String get exportScale => 'Output scale';

  @override
  String get exportCustom => 'Custom';

  @override
  String get exportWidth => 'Width';

  @override
  String get exportPx => 'px';

  @override
  String exportFinalSize(int width, int height) {
    return 'Final size: $width × $height px';
  }

  @override
  String get exportFileName => 'File name';

  @override
  String get exportSave => 'Save';

  @override
  String get exportSaved => 'File saved';

  @override
  String exportSavedIn(String folder) {
    return 'Saved to $folder';
  }

  @override
  String get exportSaveFailed => 'Couldn\'t save the file';

  @override
  String get previewPreparing => 'Preparing…';

  @override
  String get previewApprove => 'Approve preview';

  @override
  String get previewFailed => 'Couldn\'t create the file';

  @override
  String get previewBack => 'Back';

  @override
  String get settingsInterfaceSize => 'Interface size';
}
