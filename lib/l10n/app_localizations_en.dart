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
  String get exportAction => 'Export as PDF';

  @override
  String get exportFileNameLabel => 'File name';

  @override
  String get pdfPageFormatLabel => 'Page format';

  @override
  String get pdfFormatA4 => 'A4';

  @override
  String get pdfFormatLetter => 'Letter';

  @override
  String get pdfFormatAuto => 'Automatic';

  @override
  String get pdfQualityLabel => 'Quality';

  @override
  String get pdfQualityHigh => 'High';

  @override
  String get pdfQualityMedium => 'Medium';

  @override
  String get pdfQualityLow => 'Low';

  @override
  String get pdfQualityHighHint =>
      'Original images, maximum sharpness, larger file.';

  @override
  String get pdfQualityMediumHint =>
      'A good balance between sharpness and size.';

  @override
  String get pdfQualityLowHint => 'Smallest file, slightly less sharp.';

  @override
  String get shareAction => 'Share';

  @override
  String get creatingPdf => 'Creating the PDF…';

  @override
  String get exportFailed => 'The PDF could not be created.';

  @override
  String get pdfSaved => 'PDF saved.';

  @override
  String get deleteDocumentTitle => 'Delete this document?';

  @override
  String deleteDocumentBody(String name) {
    return '“$name” and all its pages will be permanently deleted.';
  }

  @override
  String get scanFailed =>
      'The scanner could not start. Check your internet connection (needed on first use) and Google Play services. Phones with less than 1.7 GB of RAM are not supported.';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get pdfEstimating => 'Estimating the size…';

  @override
  String pdfEstimatedSize(String size) {
    return 'Estimated size: about $size';
  }

  @override
  String fileSizeKb(String value) {
    return '$value KB';
  }

  @override
  String fileSizeMb(String value) {
    return '$value MB';
  }

  @override
  String get searchAction => 'Search';

  @override
  String get searchHint => 'Search documents';

  @override
  String get closeSearchAction => 'Close search';

  @override
  String get clearAction => 'Clear';

  @override
  String get sortAction => 'Sort';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortOldest => 'Oldest first';

  @override
  String get sortNameAsc => 'Name (A → Z)';

  @override
  String noSearchResults(String query) {
    return 'No document matches “$query”.';
  }

  @override
  String get laterAction => 'Later';

  @override
  String get ratingTitle => 'Rate Scantik';

  @override
  String get ratingBody =>
      'Scantik is free and unlimited. Your rating on the Play Store helps us spread the word.';

  @override
  String get ratingAction => 'Rate the app';

  @override
  String get settingsAbout => 'About';

  @override
  String get rateAppTitle => 'Rate Scantik';

  @override
  String get rateAppSubtitle => 'Share your opinion on the Play Store';

  @override
  String get privacyPolicyTitle => 'Privacy policy';

  @override
  String get licensesTitle => 'Open source licenses';

  @override
  String get aboutDeveloperTitle => 'Developed by';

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
