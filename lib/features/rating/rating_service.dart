import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Règle d'invitation à noter : fonction pure, facile à tester.
class RatingPolicy {
  /// Nombre d'exports réussis à atteindre pour la 1re, 2e et 3e invitation.
  static const thresholds = [1, 10, 30];

  /// Délai minimum entre deux invitations.
  static const minDelay = Duration(days: 30);

  static bool shouldAsk({
    required int exportCount,
    required int promptCount,
    required DateTime? lastPrompt,
    required DateTime now,
  }) {
    if (promptCount >= thresholds.length) return false;
    if (exportCount < thresholds[promptCount]) return false;
    if (lastPrompt != null && now.difference(lastPrompt) < minDelay) {
      return false;
    }
    return true;
  }
}

/// Garde les compteurs de l'invitation à noter (stockage local, hors ligne).
class RatingService {
  RatingService(this._prefs);

  static Future<RatingService> create() async =>
      RatingService(await SharedPreferences.getInstance());

  static const _exportsKey = 'rating_export_count';
  static const _promptsKey = 'rating_prompt_count';
  static const _lastPromptKey = 'rating_last_prompt_ms';
  static const _ratedKey = 'rating_done';

  final SharedPreferences _prefs;

  /// À appeler après chaque export réussi.
  /// Renvoie true s'il faut proposer de noter l'application maintenant.
  Future<bool> registerExportAndCheck({DateTime? now}) async {
    final time = now ?? DateTime.now();
    final exportCount = (_prefs.getInt(_exportsKey) ?? 0) + 1;
    await _prefs.setInt(_exportsKey, exportCount);

    if (_prefs.getBool(_ratedKey) ?? false) return false;

    final promptCount = _prefs.getInt(_promptsKey) ?? 0;
    final lastMs = _prefs.getInt(_lastPromptKey);
    final ask = RatingPolicy.shouldAsk(
      exportCount: exportCount,
      promptCount: promptCount,
      lastPrompt:
          lastMs == null ? null : DateTime.fromMillisecondsSinceEpoch(lastMs),
      now: time,
    );
    if (ask) {
      await _prefs.setInt(_promptsKey, promptCount + 1);
      await _prefs.setInt(_lastPromptKey, time.millisecondsSinceEpoch);
    }
    return ask;
  }

  /// L'utilisateur a accepté de noter : on ne le redemande plus.
  Future<void> markRated() => _prefs.setBool(_ratedKey, true);

  /// Ouvre la fiche de l'application sur le Play Store.
  Future<void> openStoreListing() => InAppReview.instance.openStoreListing();
}