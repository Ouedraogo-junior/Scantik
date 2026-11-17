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
