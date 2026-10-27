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
      'Tap “Scan” to turn your first document into a PDF.';

  @override
  String get scanAction => 'Scan';

  @override
  String get scanComingSoon => 'Scanning will be available in the next phase.';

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
