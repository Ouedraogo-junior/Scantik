import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:scantik/core/l10n/l10n_extension.dart';
import 'package:scantik/core/utils/file_names.dart';
import 'package:scantik/data/local/app_database.dart';
import 'package:scantik/data/local/database_provider.dart';
import 'package:scantik/domain/services/pdf_service.dart';
import 'package:scantik/features/document/export_dialog.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:scantik/features/rating/rating_prompt.dart';

/// Parcours d'export : choix des options, création du PDF, puis partage.
Future<void> exportDocumentAsPdf(
  BuildContext context,
  WidgetRef ref,
  ScanDocument doc, {
  bool afterScan = false,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final repository = ref.read(documentRepositoryProvider);
  final pdfService = ref.read(pdfServiceProvider);

  final pages = await repository.watchPages(doc.id).first;
  final pagePaths = pages.map((page) => page.imagePath).toList();
  if (!context.mounted) return;

  final options = await showDialog<ExportOptions>(
    context: context,
    builder: (_) => ExportDialog(
      initialName: doc.name,
      sizeEstimate: pdfService.estimateSizes(pagePaths),
      afterScan: afterScan,
    ),
  );
  if (options == null || !context.mounted) return;

  // Fenêtre d'attente qu'on ne peut pas fermer pendant la création du PDF.
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 24),
            Expanded(child: Text(l10n.creatingPdf)),
          ],
        ),
      ),
    ),
  );

  String? createdPath;
  try {
    // Le nom choisi devient aussi celui du document dans la liste.
    final documentName = options.fileName.trim();
    if (documentName != doc.name) {
      await repository.rename(doc.id, documentName);
    }
    final fileName = pdfFileName(options.fileName);
    final cache = await getTemporaryDirectory();
    final folder = Directory(p.join(cache.path, 'exports'));
    // On repart d'un dossier propre : les anciens exports et les restes
    // d'une fermeture inattendue disparaissent.
    if (await folder.exists()) await folder.delete(recursive: true);
    await folder.create(recursive: true);
    final outputPath = p.join(folder.path, fileName);

    await pdfService.createPdf(
      imagePaths: pagePaths,
      outputPath: outputPath,
      pageSize: options.pageSize,
      quality: options.quality,
      title: p.basenameWithoutExtension(fileName),
    );
    createdPath = outputPath;
  } catch (error, stackTrace) {
    debugPrint('Export PDF : $error\n$stackTrace');
  } finally {
    navigator.pop(); // ferme la fenêtre d'attente
  }

  if (createdPath == null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
    return;
  }

    var exported = false;
    try {
      switch (options.action) {
        case ExportAction.share:
          final result = await SharePlus.instance.share(
            ShareParams(files: [XFile(createdPath, mimeType: 'application/pdf')]),
          );
          exported = result.status != ShareResultStatus.dismissed;
        case ExportAction.save:
          final savedTo = await FlutterFileDialog.saveFile(
            params: SaveFileDialogParams(sourceFilePath: createdPath),
          );
          // null : la fenêtre a été fermée sans enregistrer.
          if (savedTo != null) {
            exported = true;
            messenger.showSnackBar(SnackBar(content: Text(l10n.pdfSaved)));
          }
      }
    } catch (error, stackTrace) {
      debugPrint('Sortie PDF : $error\n$stackTrace');
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
    }

    // Après un export réussi, on propose parfois de noter l'application.
    if (exported && context.mounted) await maybeAskForRating(context);
}