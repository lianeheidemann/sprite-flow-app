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

  /// No description provided for @navImport.
  ///
  /// In pt, this message translates to:
  /// **'Importar'**
  String get navImport;

  /// No description provided for @navGrid.
  ///
  /// In pt, this message translates to:
  /// **'Grade'**
  String get navGrid;

  /// No description provided for @navEditor.
  ///
  /// In pt, this message translates to:
  /// **'Editor'**
  String get navEditor;

  /// No description provided for @navExport.
  ///
  /// In pt, this message translates to:
  /// **'Exportar'**
  String get navExport;

  /// No description provided for @navSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get navSettings;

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

  /// No description provided for @a11yShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get a11yShare;

  /// No description provided for @a11yDownload.
  ///
  /// In pt, this message translates to:
  /// **'Baixar'**
  String get a11yDownload;

  /// No description provided for @a11yThemeToLight.
  ///
  /// In pt, this message translates to:
  /// **'Mudar para o tema claro'**
  String get a11yThemeToLight;

  /// No description provided for @a11yThemeToDark.
  ///
  /// In pt, this message translates to:
  /// **'Mudar para o tema escuro'**
  String get a11yThemeToDark;

  /// No description provided for @placeholderHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Em construção'**
  String get placeholderHeadline;

  /// Texto das telas ainda vazias da ETAPA 0
  ///
  /// In pt, this message translates to:
  /// **'Esta tela chega na ETAPA {stage}.'**
  String placeholderBody(int stage);

  /// Alvo da tela vazia de importação
  ///
  /// In pt, this message translates to:
  /// **'Adicionar imagem'**
  String get importAddImage;

  /// No description provided for @importAddImageHint.
  ///
  /// In pt, this message translates to:
  /// **'PNG de sprite sheet'**
  String get importAddImageHint;

  /// Legenda do preview: nome do arquivo e dimensões
  ///
  /// In pt, this message translates to:
  /// **'{name} · {width} × {height} px'**
  String importSheetLabel(String name, int width, int height);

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
  /// **'Não foi possível ler esse PNG'**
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

  /// No description provided for @importRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get importRetry;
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
