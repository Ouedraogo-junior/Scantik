// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Scantik';

  @override
  String get homeTitle => 'My documents';

  @override
  String get homeEmptyTitle => 'No documents yet';

  @override
  String get homeEmptyBody =>
      'Tap “Scan” to photograph a document or import photos from your gallery.';

  @override
  String get scanAction => 'Scan';

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
      zero: 'No pages',
    );
    return '$_temp0';
  }

  @override
  String pageNumber(int number) {
    return 'Page $number';
  }

  @override
  String get deleteAction => 'Delete';

  @override
  String get deletePageTitle => 'Delete this page?';

  @override
  String deletePageBody(int number) {
    return 'Page $number will be permanently deleted.';
  }

  @override
  String get deleteLastPageBody =>
      'This is the last page: the document will be deleted with it.';

  @override
  String pageOfTotal(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get addPagesAction => 'Add pages';

  @override
  String get renameAction => 'Rename';

  @override
  String get renameDialogTitle => 'Rename document';

  @override
  String get documentNameLabel => 'Document name';

  @override
  String get documentNotFound => 'Document not found';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get saveAction => 'Save';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Automatic (phone language)';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';
}
