import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// Nome do app, exibido na AppBar
  ///
  /// In pt, this message translates to:
  /// **'SpriteFlow'**
  String get appTitle;

  /// Legenda do preview: nome do arquivo e dimensões
  ///
  /// In pt, this message translates to:
  /// **'{name} · {width} × {height} px'**
  String commonFileLabel(String name, int width, int height);

  /// No description provided for @commonCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get commonRetry;

  /// No description provided for @commonOk.
  ///
  /// In pt, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonUndo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get commonUndo;

  /// No description provided for @commonPixels.
  ///
  /// In pt, this message translates to:
  /// **'{value} px'**
  String commonPixels(int value);

  /// Chip com a contagem de quadros e o tamanho de cada um
  ///
  /// In pt, this message translates to:
  /// **'{count} quadros · {width} × {height} px cada'**
  String commonFramesChip(int count, int width, int height);

  /// No description provided for @commonSpacing.
  ///
  /// In pt, this message translates to:
  /// **'Espaçamento'**
  String get commonSpacing;

  /// No description provided for @commonRight.
  ///
  /// In pt, this message translates to:
  /// **'Direita'**
  String get commonRight;

  /// No description provided for @commonLeft.
  ///
  /// In pt, this message translates to:
  /// **'Esquerda'**
  String get commonLeft;

  /// No description provided for @commonTop.
  ///
  /// In pt, this message translates to:
  /// **'Superior'**
  String get commonTop;

  /// No description provided for @commonBottom.
  ///
  /// In pt, this message translates to:
  /// **'Inferior'**
  String get commonBottom;

  /// No description provided for @commonNoSheet.
  ///
  /// In pt, this message translates to:
  /// **'Importe uma sprite sheet primeiro'**
  String get commonNoSheet;

  /// No description provided for @commonGoToImport.
  ///
  /// In pt, this message translates to:
  /// **'Ir para a importação'**
  String get commonGoToImport;

  /// No description provided for @commonPercent.
  ///
  /// In pt, this message translates to:
  /// **'{value}%'**
  String commonPercent(int value);

  /// No description provided for @a11ySettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get a11ySettings;

  /// No description provided for @a11yLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get a11yLanguage;

  /// No description provided for @a11yDownload.
  ///
  /// In pt, this message translates to:
  /// **'Baixar'**
  String get a11yDownload;

  /// No description provided for @a11yBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para a tela anterior'**
  String get a11yBack;

  /// No description provided for @a11yForward.
  ///
  /// In pt, this message translates to:
  /// **'Ir para a próxima tela'**
  String get a11yForward;

  /// No description provided for @a11yPlay.
  ///
  /// In pt, this message translates to:
  /// **'Reproduzir'**
  String get a11yPlay;

  /// No description provided for @a11yPause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get a11yPause;

  /// No description provided for @a11yPreviousFrame.
  ///
  /// In pt, this message translates to:
  /// **'Quadro anterior'**
  String get a11yPreviousFrame;

  /// No description provided for @a11yNextFrame.
  ///
  /// In pt, this message translates to:
  /// **'Próximo quadro'**
  String get a11yNextFrame;

  /// No description provided for @a11yDarkBackground.
  ///
  /// In pt, this message translates to:
  /// **'Fundo escuro'**
  String get a11yDarkBackground;

  /// No description provided for @a11yFrameBounds.
  ///
  /// In pt, this message translates to:
  /// **'Contorno do quadro'**
  String get a11yFrameBounds;

  /// No description provided for @a11yLoop.
  ///
  /// In pt, this message translates to:
  /// **'Repetir'**
  String get a11yLoop;

  /// No description provided for @a11ySpeed.
  ///
  /// In pt, this message translates to:
  /// **'Velocidade: {percent}%'**
  String a11ySpeed(int percent);

  /// No description provided for @a11yMoreFrames.
  ///
  /// In pt, this message translates to:
  /// **'Ver mais quadros'**
  String get a11yMoreFrames;

  /// No description provided for @a11yDeleteFrame.
  ///
  /// In pt, this message translates to:
  /// **'Excluir quadro'**
  String get a11yDeleteFrame;

  /// No description provided for @a11yDuplicateFrame.
  ///
  /// In pt, this message translates to:
  /// **'Duplicar quadro'**
  String get a11yDuplicateFrame;

  /// No description provided for @a11yMoveFrameBack.
  ///
  /// In pt, this message translates to:
  /// **'Mover para trás'**
  String get a11yMoveFrameBack;

  /// No description provided for @a11yMoveFrameForward.
  ///
  /// In pt, this message translates to:
  /// **'Mover para a frente'**
  String get a11yMoveFrameForward;

  /// No description provided for @a11yResetFrame.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer ajustes do quadro'**
  String get a11yResetFrame;

  /// No description provided for @a11yHidePanel.
  ///
  /// In pt, this message translates to:
  /// **'Recolher painel'**
  String get a11yHidePanel;

  /// No description provided for @a11yShowPanel.
  ///
  /// In pt, this message translates to:
  /// **'Abrir painel'**
  String get a11yShowPanel;

  /// No description provided for @a11yAlignScope.
  ///
  /// In pt, this message translates to:
  /// **'Alinhar todos ou só um'**
  String get a11yAlignScope;

  /// No description provided for @a11yAlignLeft.
  ///
  /// In pt, this message translates to:
  /// **'Alinhar à esquerda'**
  String get a11yAlignLeft;

  /// No description provided for @a11yAlignCenterX.
  ///
  /// In pt, this message translates to:
  /// **'Centralizar na horizontal'**
  String get a11yAlignCenterX;

  /// No description provided for @a11yAlignRight.
  ///
  /// In pt, this message translates to:
  /// **'Alinhar à direita'**
  String get a11yAlignRight;

  /// No description provided for @a11yAlignTop.
  ///
  /// In pt, this message translates to:
  /// **'Alinhar ao topo'**
  String get a11yAlignTop;

  /// No description provided for @a11yAlignCenterY.
  ///
  /// In pt, this message translates to:
  /// **'Centralizar na vertical'**
  String get a11yAlignCenterY;

  /// No description provided for @a11yAlignBottom.
  ///
  /// In pt, this message translates to:
  /// **'Alinhar à base'**
  String get a11yAlignBottom;

  /// Alvo da tela vazia de importação
  ///
  /// In pt, this message translates to:
  /// **'Adicionar imagem'**
  String get importAddImage;

  /// No description provided for @importAddImageHint.
  ///
  /// In pt, this message translates to:
  /// **'PNG ou JPG'**
  String get importAddImageHint;

  /// No description provided for @importChooseAnother.
  ///
  /// In pt, this message translates to:
  /// **'Escolher outro arquivo'**
  String get importChooseAnother;

  /// No description provided for @importContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get importContinue;

  /// No description provided for @importErrorNotAnImage.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível ler essa imagem'**
  String get importErrorNotAnImage;

  /// No description provided for @importErrorUnreadable.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o arquivo'**
  String get importErrorUnreadable;

  /// No description provided for @importErrorUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Algo deu errado na importação'**
  String get importErrorUnknown;

  /// No description provided for @cropOpen.
  ///
  /// In pt, this message translates to:
  /// **'Recortar imagem'**
  String get cropOpen;

  /// No description provided for @cropApply.
  ///
  /// In pt, this message translates to:
  /// **'Recortar'**
  String get cropApply;

  /// No description provided for @cropReset.
  ///
  /// In pt, this message translates to:
  /// **'Imagem inteira'**
  String get cropReset;

  /// No description provided for @cropSize.
  ///
  /// In pt, this message translates to:
  /// **'{width} × {height} px'**
  String cropSize(int width, int height);

  /// No description provided for @cropFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível recortar'**
  String get cropFailed;

  /// No description provided for @eraserOpen.
  ///
  /// In pt, this message translates to:
  /// **'Apagar partes da imagem'**
  String get eraserOpen;

  /// No description provided for @eraserTransparent.
  ///
  /// In pt, this message translates to:
  /// **'Deixar transparente'**
  String get eraserTransparent;

  /// No description provided for @eraserPaint.
  ///
  /// In pt, this message translates to:
  /// **'Pintar com uma cor'**
  String get eraserPaint;

  /// No description provided for @eraserPick.
  ///
  /// In pt, this message translates to:
  /// **'Pegar cor da imagem'**
  String get eraserPick;

  /// No description provided for @eraserSize.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho'**
  String get eraserSize;

  /// No description provided for @eraserApply.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar'**
  String get eraserApply;

  /// No description provided for @eraserFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível apagar'**
  String get eraserFailed;

  /// No description provided for @colorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cor do pincel'**
  String get colorTitle;

  /// No description provided for @colorCode.
  ///
  /// In pt, this message translates to:
  /// **'Código da cor'**
  String get colorCode;

  /// No description provided for @colorHue.
  ///
  /// In pt, this message translates to:
  /// **'Matiz'**
  String get colorHue;

  /// No description provided for @colorSaturation.
  ///
  /// In pt, this message translates to:
  /// **'Saturação'**
  String get colorSaturation;

  /// No description provided for @colorBrightness.
  ///
  /// In pt, this message translates to:
  /// **'Brilho'**
  String get colorBrightness;

  /// No description provided for @colorCustom.
  ///
  /// In pt, this message translates to:
  /// **'Outra cor'**
  String get colorCustom;

  /// Toggle que deriva colunas e linhas da imagem
  ///
  /// In pt, this message translates to:
  /// **'Ajuste automático'**
  String get gridAutoFit;

  /// No description provided for @gridColumns.
  ///
  /// In pt, this message translates to:
  /// **'Colunas'**
  String get gridColumns;

  /// No description provided for @gridRows.
  ///
  /// In pt, this message translates to:
  /// **'Linhas'**
  String get gridRows;

  /// No description provided for @gridAdjust.
  ///
  /// In pt, this message translates to:
  /// **'Ajustar'**
  String get gridAdjust;

  /// No description provided for @gridMargin.
  ///
  /// In pt, this message translates to:
  /// **'Margem'**
  String get gridMargin;

  /// No description provided for @gridEditFrames.
  ///
  /// In pt, this message translates to:
  /// **'Editar frames'**
  String get gridEditFrames;

  /// No description provided for @gridDetecting.
  ///
  /// In pt, this message translates to:
  /// **'Procurando a grade...'**
  String get gridDetecting;

  /// No description provided for @gridDetectionFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível detectar a grade. Ajuste colunas e linhas à mão.'**
  String get gridDetectionFailed;

  /// No description provided for @gridDetectionLow.
  ///
  /// In pt, this message translates to:
  /// **'Detecção incerta: confira a grade na prévia e ajuste se precisar.'**
  String get gridDetectionLow;

  /// No description provided for @gridSpriteCut.
  ///
  /// In pt, this message translates to:
  /// **'Recorte por sprite'**
  String get gridSpriteCut;

  /// No description provided for @gridSpriteCutHint.
  ///
  /// In pt, this message translates to:
  /// **'Cada quadro fica com o seu sprite inteiro, sem pedaços dos vizinhos.'**
  String get gridSpriteCutHint;

  /// No description provided for @gridLinesWhite.
  ///
  /// In pt, this message translates to:
  /// **'Linhas brancas'**
  String get gridLinesWhite;

  /// No description provided for @gridLinesBlack.
  ///
  /// In pt, this message translates to:
  /// **'Linhas pretas'**
  String get gridLinesBlack;

  /// No description provided for @gridLinesRed.
  ///
  /// In pt, this message translates to:
  /// **'Linhas vermelhas'**
  String get gridLinesRed;

  /// No description provided for @gridBackgroundStandard.
  ///
  /// In pt, this message translates to:
  /// **'Fundo padrão'**
  String get gridBackgroundStandard;

  /// No description provided for @gridBackgroundWhite.
  ///
  /// In pt, this message translates to:
  /// **'Fundo branco'**
  String get gridBackgroundWhite;

  /// No description provided for @gridBackgroundBlack.
  ///
  /// In pt, this message translates to:
  /// **'Fundo preto'**
  String get gridBackgroundBlack;

  /// No description provided for @editorMove.
  ///
  /// In pt, this message translates to:
  /// **'Mover'**
  String get editorMove;

  /// No description provided for @editorAlign.
  ///
  /// In pt, this message translates to:
  /// **'Alinhar'**
  String get editorAlign;

  /// No description provided for @editorSpeed.
  ///
  /// In pt, this message translates to:
  /// **'Velocidade'**
  String get editorSpeed;

  /// No description provided for @editorPositionX.
  ///
  /// In pt, this message translates to:
  /// **'Posição X'**
  String get editorPositionX;

  /// No description provided for @editorPositionY.
  ///
  /// In pt, this message translates to:
  /// **'Posição Y'**
  String get editorPositionY;

  /// No description provided for @editorFrame.
  ///
  /// In pt, this message translates to:
  /// **'Quadro {number}'**
  String editorFrame(int number);

  /// No description provided for @editorFrameOf.
  ///
  /// In pt, this message translates to:
  /// **'Quadro {number} de {count}'**
  String editorFrameOf(int number, int count);

  /// No description provided for @editorAll.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get editorAll;

  /// No description provided for @editorFrameDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Quadro excluído'**
  String get editorFrameDeleted;

  /// No description provided for @editorDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'Duplicar'**
  String get editorDuplicate;

  /// No description provided for @editorDelete.
  ///
  /// In pt, this message translates to:
  /// **'Deletar'**
  String get editorDelete;

  /// No description provided for @editorNoFrames.
  ///
  /// In pt, this message translates to:
  /// **'Defina a grade primeiro'**
  String get editorNoFrames;

  /// No description provided for @editorGoToGrid.
  ///
  /// In pt, this message translates to:
  /// **'Ir para a grade'**
  String get editorGoToGrid;

  /// No description provided for @exportCanvas.
  ///
  /// In pt, this message translates to:
  /// **'Canvas'**
  String get exportCanvas;

  /// No description provided for @exportAnimation.
  ///
  /// In pt, this message translates to:
  /// **'Animação'**
  String get exportAnimation;

  /// No description provided for @exportFrames.
  ///
  /// In pt, this message translates to:
  /// **'Quadros'**
  String get exportFrames;

  /// No description provided for @exportPixels.
  ///
  /// In pt, this message translates to:
  /// **'{width} × {height} px'**
  String exportPixels(int width, int height);

  /// No description provided for @exportFps.
  ///
  /// In pt, this message translates to:
  /// **'{fps} FPS'**
  String exportFps(int fps);

  /// No description provided for @exportFpsLoop.
  ///
  /// In pt, this message translates to:
  /// **'{fps} FPS · loop'**
  String exportFpsLoop(int fps);

  /// No description provided for @exportFramesDuration.
  ///
  /// In pt, this message translates to:
  /// **'{count} · {seconds} s'**
  String exportFramesDuration(int count, String seconds);

  /// No description provided for @exportFormat.
  ///
  /// In pt, this message translates to:
  /// **'Formato'**
  String get exportFormat;

  /// No description provided for @exportFormatGif.
  ///
  /// In pt, this message translates to:
  /// **'GIF'**
  String get exportFormatGif;

  /// No description provided for @exportFormatApng.
  ///
  /// In pt, this message translates to:
  /// **'APNG'**
  String get exportFormatApng;

  /// No description provided for @exportFormatSheet.
  ///
  /// In pt, this message translates to:
  /// **'Sprite sheet'**
  String get exportFormatSheet;

  /// No description provided for @exportFormatZip.
  ///
  /// In pt, this message translates to:
  /// **'PNG (ZIP)'**
  String get exportFormatZip;

  /// No description provided for @exportFormatWebp.
  ///
  /// In pt, this message translates to:
  /// **'WebP'**
  String get exportFormatWebp;

  /// No description provided for @exportScale.
  ///
  /// In pt, this message translates to:
  /// **'Escala de saída'**
  String get exportScale;

  /// No description provided for @exportCustom.
  ///
  /// In pt, this message translates to:
  /// **'Custom'**
  String get exportCustom;

  /// No description provided for @exportWidth.
  ///
  /// In pt, this message translates to:
  /// **'Largura'**
  String get exportWidth;

  /// No description provided for @exportPx.
  ///
  /// In pt, this message translates to:
  /// **'px'**
  String get exportPx;

  /// No description provided for @exportFinalSize.
  ///
  /// In pt, this message translates to:
  /// **'Saída final: {width} × {height} px'**
  String exportFinalSize(int width, int height);

  /// No description provided for @exportFileName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do arquivo'**
  String get exportFileName;

  /// No description provided for @exportSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get exportSave;

  /// No description provided for @exportSaved.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo salvo'**
  String get exportSaved;

  /// No description provided for @exportSavedIn.
  ///
  /// In pt, this message translates to:
  /// **'Salvo em {folder}'**
  String exportSavedIn(String folder);

  /// No description provided for @exportSaveFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar'**
  String get exportSaveFailed;

  /// No description provided for @previewPreparing.
  ///
  /// In pt, this message translates to:
  /// **'Preparando…'**
  String get previewPreparing;

  /// No description provided for @previewApprove.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar pré-visualização'**
  String get previewApprove;

  /// No description provided for @previewFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar o arquivo'**
  String get previewFailed;

  /// No description provided for @previewBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get previewBack;

  /// No description provided for @settingsInterfaceSize.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho da interface'**
  String get settingsInterfaceSize;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppL10nEn();
    case 'pt':
      return AppL10nPt();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
