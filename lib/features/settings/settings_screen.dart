import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scantik/core/l10n/l10n_extension.dart';
import 'package:scantik/features/rating/rating_prompt.dart';
import 'package:scantik/features/settings/settings_controller.dart';
import 'package:url_launcher/url_launcher.dart';

// À REMPLACER par l'adresse de votre page sur votre domaine.
const _privacyPolicyUrl = 'https://fasodev.com/scantik/confidentialite.html';

Future<void> _openPrivacyPolicy(BuildContext context) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(_privacyPolicyUrl),
      mode: LaunchMode.externalApplication,
    );
  } catch (error, stackTrace) {
    debugPrint('Confidentialité : $error\n$stackTrace');
  }
  if (!opened) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.genericError)));
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final language = settings.locale?.languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          _SectionTitle(l10n.settingsLanguage),
          _OptionTile(
            label: l10n.languageSystem,
            selected: language == null,
            onTap: () => controller.setLanguage(null),
          ),
          _OptionTile(
            label: 'Français',
            selected: language == 'fr',
            onTap: () => controller.setLanguage('fr'),
          ),
          _OptionTile(
            label: 'English',
            selected: language == 'en',
            onTap: () => controller.setLanguage('en'),
          ),
          const Divider(height: 32),
          _SectionTitle(l10n.settingsTheme),
          _OptionTile(
            label: l10n.themeSystem,
            selected: settings.themeMode == ThemeMode.system,
            onTap: () => controller.setThemeMode(ThemeMode.system),
          ),
          _OptionTile(
            label: l10n.themeLight,
            selected: settings.themeMode == ThemeMode.light,
            onTap: () => controller.setThemeMode(ThemeMode.light),
          ),
          _OptionTile(
            label: l10n.themeDark,
            selected: settings.themeMode == ThemeMode.dark,
            onTap: () => controller.setThemeMode(ThemeMode.dark),
          ),
          const Divider(height: 32),
          _SectionTitle(l10n.settingsAbout),
          ListTile(
            leading: const Icon(Icons.business_outlined),
            title: Text(l10n.aboutDeveloperTitle),
            subtitle: const Text('fasodev'),
          ),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: Text(l10n.rateAppTitle),
            subtitle: Text(l10n.rateAppSubtitle),
            onTap: () => openRatingPage(context),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.privacyPolicyTitle),
            onTap: () => _openPrivacyPolicy(context),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.licensesTitle),
            onTap: () => showLicensePage(
              context: context,
              applicationName: l10n.appName,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      selected: selected,
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: onTap,
    );
  }
}