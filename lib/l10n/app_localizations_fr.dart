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
      'Appuyez sur « Scanner » pour transformer votre premier document en PDF.';

  @override
  String get scanAction => 'Scanner';

  @override
  String get scanComingSoon => 'Le scan sera disponible à la prochaine phase.';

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
