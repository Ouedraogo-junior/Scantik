import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scantik/core/router/app_router.dart';
import 'package:scantik/core/theme/app_theme.dart';
import 'package:scantik/features/settings/settings_controller.dart';
import 'package:scantik/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const ScantikApp(),
    ),
  );
}

class ScantikApp extends ConsumerWidget {
  const ScantikApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      // null = suit la langue du téléphone ; sinon la langue choisie ici.
      locale: settings.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Langue du téléphone si elle est gérée (fr, en), sinon français.
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        for (final supported in supportedLocales) {
          if (supported.languageCode == deviceLocale?.languageCode) {
            return supported;
          }
        }
        return const Locale('fr');
      },
      routerConfig: appRouter,
    );
  }
}