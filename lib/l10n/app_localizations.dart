import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'Scantik'**
  String get appName;

  /// No description provided for @homeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes documents'**
  String get homeTitle;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun document pour l\'instant'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez sur « Scanner » pour photographier un document ou importer des photos de votre galerie.'**
  String get homeEmptyBody;

  /// No description provided for @scanAction.
  ///
  /// In fr, this message translates to:
  /// **'Scanner'**
  String get scanAction;

  /// No description provided for @pagesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune page} =1{1 page} other{{count} pages}}'**
  String pagesCount(int count);

  /// No description provided for @pageNumber.
  ///
  /// In fr, this message translates to:
  /// **'Page {number}'**
  String pageNumber(int number);

  /// No description provided for @deleteAction.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get deleteAction;

  /// No description provided for @deletePageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette page ?'**
  String get deletePageTitle;

  /// No description provided for @deletePageBody.
  ///
  /// In fr, this message translates to:
  /// **'La page {number} sera supprimée définitivement.'**
  String deletePageBody(int number);

  /// No description provided for @deleteLastPageBody.
  ///
  /// In fr, this message translates to:
  /// **'C\'est la dernière page : le document sera supprimé avec elle.'**
  String get deleteLastPageBody;

  /// No description provided for @pageOfTotal.
  ///
  /// In fr, this message translates to:
  /// **'Page {current} / {total}'**
  String pageOfTotal(int current, int total);

  /// No description provided for @addPagesAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des pages'**
  String get addPagesAction;

  /// No description provided for @exportAction.
  ///
  /// In fr, this message translates to:
  /// **'Exporter en PDF'**
  String get exportAction;

  /// No description provided for @exportFileNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom du fichier'**
  String get exportFileNameLabel;

  /// No description provided for @pdfPageFormatLabel.
  ///
  /// In fr, this message translates to:
  /// **'Format de page'**
  String get pdfPageFormatLabel;

  /// No description provided for @pdfFormatA4.
  ///
  /// In fr, this message translates to:
  /// **'A4'**
  String get pdfFormatA4;

  /// No description provided for @pdfFormatLetter.
  ///
  /// In fr, this message translates to:
  /// **'Lettre'**
  String get pdfFormatLetter;

  /// No description provided for @pdfFormatAuto.
  ///
  /// In fr, this message translates to:
  /// **'Automatique'**
  String get pdfFormatAuto;

  /// No description provided for @pdfQualityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Qualité'**
  String get pdfQualityLabel;

  /// No description provided for @pdfQualityHigh.
  ///
  /// In fr, this message translates to:
  /// **'Haute'**
  String get pdfQualityHigh;

  /// No description provided for @pdfQualityMedium.
  ///
  /// In fr, this message translates to:
  /// **'Moyenne'**
  String get pdfQualityMedium;

  /// No description provided for @pdfQualityLow.
  ///
  /// In fr, this message translates to:
  /// **'Basse'**
  String get pdfQualityLow;

  /// No description provided for @pdfQualityHighHint.
  ///
  /// In fr, this message translates to:
  /// **'Images d\'origine, netteté maximale, fichier plus lourd.'**
  String get pdfQualityHighHint;

  /// No description provided for @pdfQualityMediumHint.
  ///
  /// In fr, this message translates to:
  /// **'Bon compromis entre netteté et poids.'**
  String get pdfQualityMediumHint;

  /// No description provided for @pdfQualityLowHint.
  ///
  /// In fr, this message translates to:
  /// **'Fichier le plus léger, un peu moins net.'**
  String get pdfQualityLowHint;

  /// No description provided for @shareAction.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get shareAction;

  /// No description provided for @creatingPdf.
  ///
  /// In fr, this message translates to:
  /// **'Création du PDF…'**
  String get creatingPdf;

  /// No description provided for @exportFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le PDF n\'a pas pu être créé.'**
  String get exportFailed;

  /// No description provided for @pdfSaved.
  ///
  /// In fr, this message translates to:
  /// **'PDF enregistré.'**
  String get pdfSaved;

  /// No description provided for @deleteDocumentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce document ?'**
  String get deleteDocumentTitle;

  /// No description provided for @deleteDocumentBody.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » et toutes ses pages seront supprimés définitivement.'**
  String deleteDocumentBody(String name);

  /// No description provided for @scanFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le scanner n\'a pas pu démarrer. Vérifiez la connexion internet (nécessaire à la première utilisation) et les services Google Play. Les téléphones de moins de 1,7 Go de RAM ne sont pas pris en charge.'**
  String get scanFailed;

  /// No description provided for @genericError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez.'**
  String get genericError;

  /// No description provided for @pdfEstimating.
  ///
  /// In fr, this message translates to:
  /// **'Calcul de la taille estimée…'**
  String get pdfEstimating;

  /// No description provided for @pdfEstimatedSize.
  ///
  /// In fr, this message translates to:
  /// **'Taille estimée : environ {size}'**
  String pdfEstimatedSize(String size);

  /// No description provided for @fileSizeKb.
  ///
  /// In fr, this message translates to:
  /// **'{value} Ko'**
  String fileSizeKb(String value);

  /// No description provided for @fileSizeMb.
  ///
  /// In fr, this message translates to:
  /// **'{value} Mo'**
  String fileSizeMb(String value);

  /// No description provided for @searchAction.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get searchAction;

  /// No description provided for @searchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un document'**
  String get searchHint;

  /// No description provided for @closeSearchAction.
  ///
  /// In fr, this message translates to:
  /// **'Fermer la recherche'**
  String get closeSearchAction;

  /// No description provided for @clearAction.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get clearAction;

  /// No description provided for @sortAction.
  ///
  /// In fr, this message translates to:
  /// **'Trier'**
  String get sortAction;

  /// No description provided for @sortNewest.
  ///
  /// In fr, this message translates to:
  /// **'Plus récents d\'abord'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In fr, this message translates to:
  /// **'Plus anciens d\'abord'**
  String get sortOldest;

  /// No description provided for @sortNameAsc.
  ///
  /// In fr, this message translates to:
  /// **'Nom (A → Z)'**
  String get sortNameAsc;

  /// No description provided for @noSearchResults.
  ///
  /// In fr, this message translates to:
  /// **'Aucun document ne correspond à « {query} ».'**
  String noSearchResults(String query);

  /// No description provided for @laterAction.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get laterAction;

  /// No description provided for @ratingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notez Scantik'**
  String get ratingTitle;

  /// No description provided for @ratingBody.
  ///
  /// In fr, this message translates to:
  /// **'Scantik est gratuit et sans limite. Votre note sur le Play Store nous aide à le faire connaître.'**
  String get ratingBody;

  /// No description provided for @ratingAction.
  ///
  /// In fr, this message translates to:
  /// **'Noter l\'application'**
  String get ratingAction;

  /// No description provided for @settingsAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get settingsAbout;

  /// No description provided for @rateAppTitle.
  ///
  /// In fr, this message translates to:
  /// **'Noter Scantik'**
  String get rateAppTitle;

  /// No description provided for @rateAppSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Donner votre avis sur le Play Store'**
  String get rateAppSubtitle;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get privacyPolicyTitle;

  /// No description provided for @licensesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Licences open source'**
  String get licensesTitle;

  /// No description provided for @aboutDeveloperTitle.
  ///
  /// In fr, this message translates to:
  /// **'Développé par'**
  String get aboutDeveloperTitle;

  /// No description provided for @renameAction.
  ///
  /// In fr, this message translates to:
  /// **'Renommer'**
  String get renameAction;

  /// No description provided for @renameDialogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Renommer le document'**
  String get renameDialogTitle;

  /// No description provided for @documentNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom du document'**
  String get documentNameLabel;

  /// No description provided for @documentNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Document introuvable'**
  String get documentNotFound;

  /// No description provided for @cancelAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancelAction;

  /// No description provided for @saveAction.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get saveAction;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In fr, this message translates to:
  /// **'Automatique (langue du téléphone)'**
  String get languageSystem;

  /// No description provided for @settingsTheme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In fr, this message translates to:
  /// **'Automatique'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
