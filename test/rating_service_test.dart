import 'package:flutter_test/flutter_test.dart';
import 'package:scantik/features/rating/rating_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final start = DateTime(2026, 11, 18);
  Duration days(int count) => Duration(days: count);

  group('RatingPolicy', () {
    test('pas d\'invitation avant le premier export', () {
      expect(
        RatingPolicy.shouldAsk(
          exportCount: 0,
          promptCount: 0,
          lastPrompt: null,
          now: start,
        ),
        isFalse,
      );
    });

    test('première invitation dès le premier export', () {
      expect(
        RatingPolicy.shouldAsk(
          exportCount: 1,
          promptCount: 0,
          lastPrompt: null,
          now: start,
        ),
        isTrue,
      );
    });

    test('la deuxième demande 10 exports et 30 jours', () {
      bool ask(int exports, int elapsedDays) => RatingPolicy.shouldAsk(
            exportCount: exports,
            promptCount: 1,
            lastPrompt: start,
            now: start.add(days(elapsedDays)),
          );

      expect(ask(10, 10), isFalse); // assez d'exports, mais trop tôt
      expect(ask(5, 40), isFalse); // assez de jours, mais pas d'exports
      expect(ask(10, 30), isTrue);
    });

    test('jamais plus de trois invitations', () {
      expect(
        RatingPolicy.shouldAsk(
          exportCount: 100,
          promptCount: 3,
          lastPrompt: start,
          now: start.add(days(500)),
        ),
        isFalse,
      );
    });
  });

  group('RatingService', () {
    late RatingService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      service = RatingService(await SharedPreferences.getInstance());
    });

    test('suit le calendrier complet', () async {
      Future<bool> export(Duration after) =>
          service.registerExportAndCheck(now: start.add(after));

      expect(await export(Duration.zero), isTrue); // 1er export
      for (var i = 2; i <= 9; i++) {
        expect(await export(Duration.zero), isFalse, reason: 'export $i');
      }
      expect(await export(days(10)), isFalse); // 10e : trop tôt
      expect(await export(days(31)), isTrue); // 11e : 2e invitation
      for (var i = 12; i <= 29; i++) {
        expect(await export(days(62)), isFalse, reason: 'export $i');
      }
      expect(await export(days(62)), isTrue); // 30e : 3e invitation
      expect(await export(days(200)), isFalse); // plus jamais
    });

    test('plus aucune invitation une fois la note donnée', () async {
      expect(await service.registerExportAndCheck(now: start), isTrue);
      await service.markRated();

      for (var i = 2; i <= 40; i++) {
        final now = start.add(days(i * 40));
        expect(await service.registerExportAndCheck(now: now), isFalse);
      }
    });
  });
}