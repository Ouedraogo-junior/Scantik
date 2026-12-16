// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Scantik';

  @override
  String get homeTitle => 'Mes documents';

  @override
  String get homeEmptyTitle => 'Aucun document pour l\'instant';

  @override
  String get homeEmptyBody =>
      'Appuyez sur « Scanner » pour photographier un document ou importer des photos de votre galerie.';

  @override
  String get scanAction => 'Scanner';

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
      zero: 'Aucune page',
    );
    return '$_temp0';
  }

  @override
  String pageNumber(int number) {
    return 'Page $number';
  }

  @override
  String get deleteAction => 'Supprimer';

  @override
  String get deletePageTitle => 'Supprimer cette page ?';

  @override
  String deletePageBody(int number) {
    return 'La page $number sera supprimée définitivement.';
  }

  @override
  String get deleteLastPageBody =>
      'C\'est la dernière page : le document sera supprimé avec elle.';

  @override
  String pageOfTotal(int current, int total) {
    return 'Page $current / $total';
  }

  @override
  String get addPagesAction => 'Ajouter des pages';

  @override
  String get exportAction => 'Exporter en PDF';

  @override
  String get exportFileNameLabel => 'Nom du fichier';

  @override
  String get pdfPageFormatLabel => 'Format de page';

  @override
  String get pdfFormatA4 => 'A4';

  @override
  String get pdfFormatLetter => 'Lettre';

  @override
  String get pdfFormatAuto => 'Automatique';

  @override
  String get pdfQualityLabel => 'Qualité';

  @override
  String get pdfQualityHigh => 'Haute';

  @override
  String get pdfQualityMedium => 'Moyenne';

  @override
  String get pdfQualityLow => 'Basse';

  @override
  String get pdfQualityHighHint =>
      'Images d\'origine, netteté maximale, fichier plus lourd.';

  @override
  String get pdfQualityMediumHint => 'Bon compromis entre netteté et poids.';

  @override
  String get pdfQualityLowHint => 'Fichier le plus léger, un peu moins net.';

  @override
  String get shareAction => 'Partager';

  @override
  String get creatingPdf => 'Création du PDF…';

  @override
  String get exportFailed => 'Le PDF n\'a pas pu être créé.';

  @override
  String get pdfSaved => 'PDF enregistré.';

  @override
  String get deleteDocumentTitle => 'Supprimer ce document ?';

  @override
  String deleteDocumentBody(String name) {
    return '« $name » et toutes ses pages seront supprimés définitivement.';
  }

  @override
  String get scanFailed =>
      'Le scanner n\'a pas pu démarrer. Vérifiez la connexion internet (nécessaire à la première utilisation) et les services Google Play. Les téléphones de moins de 1,7 Go de RAM ne sont pas pris en charge.';

  @override
  String get genericError => 'Une erreur est survenue. Réessayez.';

  @override
  String get pdfEstimating => 'Calcul de la taille estimée…';

  @override
  String pdfEstimatedSize(String size) {
    return 'Taille estimée : environ $size';
  }

  @override
  String fileSizeKb(String value) {
    return '$value Ko';
  }

  @override
  String fileSizeMb(String value) {
    return '$value Mo';
  }

  @override
  String get searchAction => 'Rechercher';

  @override
  String get searchHint => 'Rechercher un document';

  @override
  String get closeSearchAction => 'Fermer la recherche';

  @override
  String get clearAction => 'Effacer';

  @override
  String get sortAction => 'Trier';

  @override
  String get sortNewest => 'Plus récents d\'abord';

  @override
  String get sortOldest => 'Plus anciens d\'abord';

  @override
  String get sortNameAsc => 'Nom (A → Z)';

  @override
  String noSearchResults(String query) {
    return 'Aucun document ne correspond à « $query ».';
  }

  @override
  String get laterAction => 'Plus tard';

  @override
  String get ratingTitle => 'Notez Scantik';

  @override
  String get ratingBody =>
      'Scantik est gratuit et sans limite. Votre note sur le Play Store nous aide à le faire connaître.';

  @override
  String get ratingAction => 'Noter l\'application';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get rateAppTitle => 'Noter Scantik';

  @override
  String get rateAppSubtitle => 'Donner votre avis sur le Play Store';

  @override
  String get privacyPolicyTitle => 'Politique de confidentialité';

  @override
  String get licensesTitle => 'Licences open source';

  @override
  String get aboutDeveloperTitle => 'Développé par';

  @override
  String get renameAction => 'Renommer';

  @override
  String get renameDialogTitle => 'Renommer le document';

  @override
  String get documentNameLabel => 'Nom du document';

  @override
  String get documentNotFound => 'Document introuvable';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get saveAction => 'Enregistrer';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get languageSystem => 'Automatique (langue du téléphone)';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get themeSystem => 'Automatique';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';
}
