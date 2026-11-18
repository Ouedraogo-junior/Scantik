import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:scantik/domain/services/pdf_service.dart';

/// Crée une photo JPEG pleine de bruit : elle est lourde, donc la compression se voit.
String _makeNoisyJpeg(Directory dir, String name, int width, int height) {
  final random = math.Random(42);
  final image = img.Image(width: width, height: height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      image.setPixelRgb(
        x,
        y,
        random.nextInt(256),
        random.nextInt(256),
        random.nextInt(256),
      );
    }
  }
  final file = File(p.join(dir.path, name))
    ..writeAsBytesSync(img.encodeJpg(image, quality: 95));
  return file.path;
}

void main() {
  const service = PdfService();
  late Directory dir;
  late List<String> sources;

  setUpAll(() {
    dir = Directory.systemTemp.createTempSync('scantik_pdf_test_');
    sources = [
      _makeNoisyJpeg(dir, 'portrait.jpg', 1000, 1400),
      _makeNoisyJpeg(dir, 'paysage.jpg', 1400, 1000),
    ];
  });

  tearDownAll(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  test('crée un PDF valide et renvoie sa taille', () async {
    final output = p.join(dir.path, 'valide.pdf');

    final size = await service.createPdf(
      imagePaths: sources,
      outputPath: output,
      title: 'Test',
    );

    final bytes = File(output).readAsBytesSync();
    expect(size, bytes.length);
    expect(String.fromCharCodes(bytes.sublist(0, 5)), '%PDF-');
    expect(
      String.fromCharCodes(bytes.sublist(bytes.length - 32)),
      contains('%%EOF'),
    );
    // Aucun fichier temporaire ne traîne.
    expect(File('$output.tmp').existsSync(), isFalse);
  });

  test('fonctionne avec chaque format de page', () async {
    for (final pageSize in PdfPageSize.values) {
      final output = p.join(dir.path, 'format_${pageSize.name}.pdf');

      await service.createPdf(
        imagePaths: sources,
        outputPath: output,
        pageSize: pageSize,
        quality: PdfQuality.low,
      );

      expect(File(output).existsSync(), isTrue, reason: pageSize.name);
    }
  });

  test('une qualité plus basse donne un PDF plus léger', () async {
    Future<int> sizeFor(PdfQuality quality) => service.createPdf(
          imagePaths: sources,
          outputPath: p.join(dir.path, 'qualite_${quality.name}.pdf'),
          quality: quality,
        );

    final high = await sizeFor(PdfQuality.high);
    final medium = await sizeFor(PdfQuality.medium);
    final low = await sizeFor(PdfQuality.low);

    expect(medium, lessThan(high));
    expect(low, lessThan(medium));
  });

  test('refuse une liste de pages vide', () {
    expect(
      service.createPdf(
        imagePaths: const [],
        outputPath: p.join(dir.path, 'vide.pdf'),
      ),
      throwsArgumentError,
    );
  });

  test('une image illisible échoue sans laisser de fichier', () async {
    final bad = File(p.join(dir.path, 'illisible.jpg'))
      ..writeAsBytesSync([1, 2, 3]);
    final output = p.join(dir.path, 'echec.pdf');

    await expectLater(
      service.createPdf(
        imagePaths: [sources.first, bad.path],
        outputPath: output,
        quality: PdfQuality.medium,
      ),
      throwsA(anything),
    );

    expect(File(output).existsSync(), isFalse);
    expect(File('$output.tmp').existsSync(), isFalse);
  });


  test('l\'estimation de taille suit l\'ordre des qualités', () async {
    final estimates = await service.estimateSizes(sources);

    expect(
      estimates[PdfQuality.medium]!,
      lessThan(estimates[PdfQuality.high]!),
    );
    expect(
      estimates[PdfQuality.low]!,
      lessThan(estimates[PdfQuality.medium]!),
    );
  });

  test('l\'estimation est proche de la taille réelle du PDF', () async {
    final estimates = await service.estimateSizes(sources);

    for (final quality in PdfQuality.values) {
      final actual = await service.createPdf(
        imagePaths: sources,
        outputPath: p.join(dir.path, 'reel_${quality.name}.pdf'),
        quality: quality,
      );
      expect(
        estimates[quality]!,
        closeTo(actual, actual * 0.2),
        reason: quality.name,
      );
    }
  });

  test('l\'estimation refuse une liste de pages vide', () {
    expect(service.estimateSizes(const []), throwsArgumentError);
  });
  
}