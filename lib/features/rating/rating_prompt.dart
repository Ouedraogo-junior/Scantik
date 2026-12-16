import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:scantik/core/l10n/l10n_extension.dart';
import 'package:scantik/features/rating/rating_service.dart';

/// À appeler après un export réussi : propose de noter l'application
/// quand la règle d'invitation le permet.
Future<void> maybeAskForRating(BuildContext context) async {
  try {
    final service = await RatingService.create();
    if (!await service.registerExportAndCheck()) return;
    if (!context.mounted) return;

    final l10n = context.l10n;
    final wantsToRate = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.ratingTitle),
        content: Text(l10n.ratingBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.laterAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.ratingAction),
          ),
        ],
      ),
    );
    if (wantsToRate == true) {
      await service.markRated();
      await service.openStoreListing();
    }
  } catch (error, stackTrace) {
    // L'invitation à noter ne doit jamais gêner l'export.
    debugPrint('Invitation à noter : $error\n$stackTrace');
  }
}

/// Ouvre la fiche Play Store de l'application (réglages : noter de son plein gré).
/// Un utilisateur qui passe par là n'est plus relancé par l'invitation automatique.
Future<void> openRatingPage(BuildContext context) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final service = await RatingService.create();
    await service.markRated();
    await InAppReview.instance.openStoreListing();
  } catch (error, stackTrace) {
    debugPrint('Ouverture de la fiche : $error\n$stackTrace');
    messenger.showSnackBar(SnackBar(content: Text(l10n.genericError)));
  }
}