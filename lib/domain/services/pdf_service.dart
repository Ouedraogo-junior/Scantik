import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Format des pages du PDF.
enum PdfPageSize { a4, letter, auto }

/// Qualité des images dans le PDF (plus basse = fichier plus léger).
enum PdfQuality { high, medium, low }

/// Fabrique un PDF à partir d'images (une image = une page).
class PdfService {
  const PdfService();

  /// Crée le PDF à [outputPath] et renvoie sa taille en octets.
  /// Le travail est fait dans un isolate pour ne pas figer l'interface.
  Future<int> createPdf({
    required List<String> imagePaths,
    required String outputPath,
    PdfPageSize pageSize = PdfPageSize.a4,
    PdfQuality quality = PdfQuality.medium,
    String? title,
  }) async {
    if (imagePaths.isEmpty) {
      throw ArgumentError('Aucune page à mettre dans le PDF.');
    }
    final request = _PdfRequest(
      imagePaths: List.of(imagePaths),
      pageSize: pageSize,
      quality: quality,
      title: title,
    );
    // On écrit dans un fichier temporaire, puis on renomme : jamais de PDF à moitié écrit.
    final tempPath = '$outputPath.tmp';
    try {
      await _runInIsolate(request, tempPath);
      await File(tempPath).rename(outputPath);
    } catch (_) {
      final temp = File(tempPath);
      if (await temp.exists()) await temp.delete();
      rethrow;
    }
    return File(outputPath).length();
  }

  /// Estime la taille du PDF pour chaque qualité (ordre de grandeur).
  /// Seule la première page est recompressée ; son gain est appliqué
  /// à l'ensemble des pages.
  Future<Map<PdfQuality, int>> estimateSizes(List<String> imagePaths) async {
    if (imagePaths.isEmpty) {
      throw ArgumentError('Aucune page à estimer.');
    }
    return _estimateInIsolate(List.of(imagePaths));
  }
}

final pdfServiceProvider = Provider<PdfService>((ref) => const PdfService());

class _PdfRequest {
  const _PdfRequest({
    required this.imagePaths,
    required this.pageSize,
    required this.quality,
    required this.title,
  });

  final List<String> imagePaths;
  final PdfPageSize pageSize;
  final PdfQuality quality;
  final String? title;
}

class _QualityProfile {
  const _QualityProfile(this.maxSide, this.jpegQuality);

  /// Taille maximale du grand côté en pixels ; null = image d'origine conservée.
  final int? maxSide;
  final int jpegQuality;
}

_QualityProfile _profileFor(PdfQuality quality) {
  switch (quality) {
    case PdfQuality.high:
      return const _QualityProfile(null, 100);
    case PdfQuality.medium:
      return const _QualityProfile(1800, 80);
    case PdfQuality.low:
      return const _QualityProfile(1240, 65);
  }
}

// Fonction de premier niveau : le calcul ne capture que ses deux arguments.
Future<void> _runInIsolate(_PdfRequest request, String outputPath) {
  return Isolate.run(() => _writePdf(request, outputPath));
}

Future<void> _writePdf(_PdfRequest request, String outputPath) async {
  final profile = _profileFor(request.quality);
  final document = pw.Document(title: request.title, creator: 'Scantik');

  for (final path in request.imagePaths) {
    final image = pw.MemoryImage(_prepareImage(path, profile));
    final width = (image.width ?? 1).toDouble();
    final height = (image.height ?? 1).toDouble();
    final format = _formatFor(request.pageSize, width, height);

    document.addPage(
      pw.Page(
        pageFormat: format,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Image(
          image,
          width: format.width,
          height: format.height,
          fit: pw.BoxFit.contain,
        ),
      ),
    );
  }

  final bytes = await document.save();
  await File(outputPath).writeAsBytes(bytes, flush: true);
}

PdfPageFormat _formatFor(PdfPageSize size, double width, double height) {
  final landscape = width > height;
  switch (size) {
    case PdfPageSize.a4:
      return landscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4;
    case PdfPageSize.letter:
      return landscape ? PdfPageFormat.letter.landscape : PdfPageFormat.letter;
    case PdfPageSize.auto:
      // Le petit côté garde la largeur d'une page A4 (595,28 points).
      const base = 595.28;
      return landscape
          ? PdfPageFormat(base * width / height, base)
          : PdfPageFormat(base, base * height / width);
  }
}

/// Renvoie les octets JPEG à placer dans le PDF, selon la qualité demandée.
Uint8List _prepareImage(String path, _QualityProfile profile) {
  final original = File(path).readAsBytesSync();
  final maxSide = profile.maxSide;
  if (maxSide == null) return original;

  final decoded = img.decodeImage(original);
  if (decoded == null) {
    throw FormatException('Image illisible : $path');
  }
  var image = img.bakeOrientation(decoded);
  if (image.width >= image.height) {
    if (image.width > maxSide) {
      image = img.copyResize(
        image,
        width: maxSide,
        interpolation: img.Interpolation.average,
      );
    }
  } else if (image.height > maxSide) {
    image = img.copyResize(
      image,
      height: maxSide,
      interpolation: img.Interpolation.average,
    );
  }
  final encoded = Uint8List.fromList(
    img.encodeJpg(image, quality: profile.jpegQuality),
  );
  // Si la recompression ne fait pas gagner de place, on garde l'original.
  return encoded.length < original.length ? encoded : original;
}

Future<Map<PdfQuality, int>> _estimateInIsolate(List<String> paths) {
  return Isolate.run(() => _estimateSizes(paths));
}

Map<PdfQuality, int> _estimateSizes(List<String> paths) {
  var total = 0;
  for (final path in paths) {
    total += File(path).lengthSync();
  }
  final sampleSize = File(paths.first).lengthSync();

  final estimates = <PdfQuality, int>{};
  for (final quality in PdfQuality.values) {
    if (sampleSize == 0) {
      estimates[quality] = total;
      continue;
    }
    final prepared = _prepareImage(paths.first, _profileFor(quality));
    estimates[quality] = (total * prepared.length / sampleSize).round();
  }
  return estimates;
}