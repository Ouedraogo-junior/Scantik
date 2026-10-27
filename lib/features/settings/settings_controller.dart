import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fourni au démarrage dans main().
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('À fournir dans main()');
});

class AppSettings {
  const AppSettings({this.locale, this.themeMode = ThemeMode.system});

  /// null = langue du téléphone.
  final Locale? locale;
  final ThemeMode themeMode;
}

class SettingsController extends Notifier<AppSettings> {
  static const _languageKey = 'language';
  static const _themeKey = 'theme_mode';

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final language = prefs.getString(_languageKey);
    final theme = prefs.getString(_themeKey);
    return AppSettings(
      locale: language == null ? null : Locale(language),
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == theme,
        orElse: () => ThemeMode.system,
      ),
    );
  }

  /// [code] : 'fr', 'en', ou null pour suivre la langue du téléphone.
  Future<void> setLanguage(String? code) async {
    final prefs = ref.read(sharedPreferencesProvider);
    if (code == null) {
      await prefs.remove(_languageKey);
    } else {
      await prefs.setString(_languageKey, code);
    }
    state = AppSettings(
      locale: code == null ? null : Locale(code),
      themeMode: state.themeMode,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_themeKey, mode.name);
    state = AppSettings(locale: state.locale, themeMode: mode);
  }
}

final settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);