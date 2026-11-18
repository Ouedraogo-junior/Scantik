import 'package:flutter_test/flutter_test.dart';
import 'package:scantik/core/utils/file_names.dart';

void main() {
  test('un nom simple reçoit l\'extension .pdf', () {
    expect(pdfFileName('Facture mars'), 'Facture mars.pdf');
  });

  test('le nom proposé par défaut devient un nom valide', () {
    expect(
      pdfFileName('Scan 17/11/2026 08:35'),
      'Scan 17-11-2026 08-35.pdf',
    );
  });

  test('les caractères interdits et les espaces en trop disparaissent', () {
    expect(pdfFileName('  a*b?c  '), 'a b c.pdf');
  });

  test('l\'extension n\'est pas doublée', () {
    expect(pdfFileName('rapport.PDF'), 'rapport.pdf');
  });

  test('un nom vide ou inutilisable devient Scantik', () {
    expect(pdfFileName(''), 'Scantik.pdf');
    expect(pdfFileName('???'), 'Scantik.pdf');
    expect(pdfFileName('...'), 'Scantik.pdf');
  });

  test('un nom trop long est raccourci', () {
    expect(pdfFileName('a' * 300), '${'a' * 100}.pdf');
  });
}