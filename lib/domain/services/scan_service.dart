import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';

/// Ce que le reste de l'application connaît du scanner.
/// Si on change un jour de technologie de scan, seul ce fichier change.
abstract class ScanService {
  /// Ouvre le scanner. Renvoie les chemins des pages obtenues,
  /// ou une liste vide si l'utilisateur a quitté sans rien valider.
  Future<List<String>> scan();
}

class MlKitScanService implements ScanService {
  static const _pageLimit = 20;

  @override
  Future<List<String>> scan() async {
    final scanner = DocumentScanner(
      options: DocumentScannerOptions(
        documentFormats: const {DocumentFormat.jpeg},
        mode: ScannerMode.full,
        pageLimit: _pageLimit,
        isGalleryImport: true,
      ),
    );
    try {
      final result = await scanner.scanDocument();
      final List<String>? images = result.images;
      return images ?? const [];
    } on PlatformException catch (error) {
      // Quand l'utilisateur quitte le scanner, le plugin signale
      // « Operation cancelled » : ce n'est pas un vrai problème.
      if (error.message?.toLowerCase().contains('cancel') ?? false) {
        return const [];
      }
      rethrow;
    } finally {
      await scanner.close();
    }
  }
}

final scanServiceProvider = Provider<ScanService>((ref) => MlKitScanService());