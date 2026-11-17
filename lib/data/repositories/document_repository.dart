import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:scantik/data/local/app_database.dart';

typedef FilesDirResolver = Future<Directory> Function();

class DocumentRepository {
  DocumentRepository(this._db, {FilesDirResolver? filesDir})
      : _filesDir = filesDir ?? getApplicationDocumentsDirectory;

  final AppDatabase _db;
  final FilesDirResolver _filesDir;

  /// Tous les documents, du plus récent au plus ancien.
  Stream<List<ScanDocument>> watchAll() {
    final query = _db.select(_db.scanDocuments)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query.watch();
  }

  /// Crée un document vide (utilisé par le bouton de test).
  Future<int> create({required String name}) {
    final now = DateTime.now();
    return _db.into(_db.scanDocuments).insert(
          ScanDocumentsCompanion.insert(
            name: name,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  /// Enregistre un document à partir des images renvoyées par le scanner :
  /// copie dans le stockage privé de l'application, puis écriture en base.
  Future<int> createFromScan({
    required String name,
    required List<String> imagePaths,
  }) async {
    if (imagePaths.isEmpty) {
      throw ArgumentError('Au moins une page est nécessaire', 'imagePaths');
    }
    final now = DateTime.now();
    final root = await _filesDir();
    final folder = Directory(
      p.join(root.path, 'scans', '${now.microsecondsSinceEpoch}'),
    );
    try {
      await folder.create(recursive: true);
      final copied = <String>[];
      for (var i = 0; i < imagePaths.length; i++) {
        final target = p.join(folder.path, 'page_${i + 1}.jpg');
        await File(imagePaths[i]).copy(target);
        copied.add(target);
      }
      return await _db.transaction(() async {
        final id = await _db.into(_db.scanDocuments).insert(
              ScanDocumentsCompanion.insert(
                name: name,
                createdAt: now,
                updatedAt: now,
                pageCount: Value(copied.length),
                thumbnailPath: Value(copied.first),
              ),
            );
        for (var i = 0; i < copied.length; i++) {
          await _db.into(_db.scanPages).insert(
                ScanPagesCompanion.insert(
                  documentId: id,
                  position: i,
                  imagePath: copied[i],
                ),
              );
        }
        return id;
      });
    } catch (_) {
      // En cas d'échec, on ne laisse pas de fichiers orphelins.
      if (await folder.exists()) await folder.delete(recursive: true);
      rethrow;
    }
  }

  /// Supprime un document : sa ligne en base (les pages suivent, en cascade)
  /// et ses fichiers.
  Future<void> delete(int id) async {
    final pages = await (_db.select(_db.scanPages)
          ..where((t) => t.documentId.equals(id)))
        .get();
    await (_db.delete(_db.scanDocuments)..where((t) => t.id.equals(id))).go();
    final folders = pages.map((page) => p.dirname(page.imagePath)).toSet();
    for (final path in folders) {
      final folder = Directory(path);
      if (await folder.exists()) await folder.delete(recursive: true);
    }
  }

  /// Un document précis, mis à jour automatiquement (null s'il n'existe plus).
  Stream<ScanDocument?> watchDocument(int id) {
    return (_db.select(_db.scanDocuments)..where((t) => t.id.equals(id)))
        .watchSingleOrNull();
  }

  /// Les pages d'un document, dans l'ordre.
  Stream<List<ScanPage>> watchPages(int documentId) {
    final query = _db.select(_db.scanPages)
      ..where((t) => t.documentId.equals(documentId))
      ..orderBy([(t) => OrderingTerm.asc(t.position)]);
    return query.watch();
  }

  /// Renomme un document. Le nom ne peut pas être vide.
  Future<void> rename(int id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Le nom ne peut pas être vide');
    }
    await (_db.update(_db.scanDocuments)..where((t) => t.id.equals(id))).write(
      ScanDocumentsCompanion(
        name: Value(trimmed),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }


  /// Déplace une page de [oldIndex] vers [newIndex] (indices finaux, de 0 au
  /// nombre de pages moins 1) et renumérote toutes les pages.
  Future<void> reorderPages(int documentId, int oldIndex, int newIndex) {
    return _db.transaction(() async {
      final pages = List<ScanPage>.of(await _orderedPages(documentId));
      RangeError.checkValidIndex(oldIndex, pages, 'oldIndex');
      RangeError.checkValidIndex(newIndex, pages, 'newIndex');
      final moved = pages.removeAt(oldIndex);
      pages.insert(newIndex, moved);
      await _savePagesOrder(documentId, pages);
    });
  }

  /// Supprime une page. Si c'était la dernière, le document est supprimé aussi.
  Future<void> deletePage(int pageId) async {
    final page = await (_db.select(_db.scanPages)
          ..where((t) => t.id.equals(pageId)))
        .getSingleOrNull();
    if (page == null) return;

    final wasLastPage = await _db.transaction<bool>(() async {
      await (_db.delete(_db.scanPages)..where((t) => t.id.equals(pageId))).go();
      final remaining = await _orderedPages(page.documentId);
      if (remaining.isEmpty) {
        await (_db.delete(_db.scanDocuments)
              ..where((t) => t.id.equals(page.documentId)))
            .go();
        return true;
      }
      await _savePagesOrder(page.documentId, remaining);
      return false;
    });

    if (wasLastPage) {
      final folder = Directory(p.dirname(page.imagePath));
      if (await folder.exists()) await folder.delete(recursive: true);
    } else {
      final file = File(page.imagePath);
      if (await file.exists()) await file.delete();
    }
  }

  Future<List<ScanPage>> _orderedPages(int documentId) {
    return (_db.select(_db.scanPages)
          ..where((t) => t.documentId.equals(documentId))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
  }

  /// Écrit l'ordre des pages, puis met à jour le document
  /// (nombre de pages, miniature, date de modification).
  Future<void> _savePagesOrder(int documentId, List<ScanPage> pages) async {
    for (var i = 0; i < pages.length; i++) {
      if (pages[i].position != i) {
        await (_db.update(_db.scanPages)
              ..where((t) => t.id.equals(pages[i].id)))
            .write(ScanPagesCompanion(position: Value(i)));
      }
    }
    await (_db.update(_db.scanDocuments)
          ..where((t) => t.id.equals(documentId)))
        .write(
      ScanDocumentsCompanion(
        pageCount: Value(pages.length),
        thumbnailPath: Value(pages.isEmpty ? null : pages.first.imagePath),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }


  /// Ajoute des pages (fichiers renvoyés par le scanner) à la fin d'un
  /// document existant. Les fichiers d'origine ne sont pas modifiés.
  Future<void> addPages(int documentId, List<String> imagePaths) async {
    if (imagePaths.isEmpty) {
      throw ArgumentError('Aucune page à ajouter.');
    }
    final existing = await _orderedPages(documentId);
    if (existing.isEmpty) {
      throw StateError('Le document $documentId n\'a aucune page.');
    }

    // Les nouvelles pages rejoignent le dossier du document.
    final folder = p.dirname(existing.first.imagePath);
    final copied = <String>[];
    try {
      var number = existing.length + 1;
      for (final source in imagePaths) {
        // Après des suppressions, un nom peut déjà exister : on ne l'écrase jamais.
        var target = p.join(folder, 'page_$number.jpg');
        while (await File(target).exists()) {
          number++;
          target = p.join(folder, 'page_$number.jpg');
        }
        await File(source).copy(target);
        copied.add(target);
        number++;
      }

      await _db.transaction(() async {
        for (var i = 0; i < copied.length; i++) {
          await _db.into(_db.scanPages).insert(
                ScanPagesCompanion(
                  documentId: Value(documentId),
                  position: Value(existing.length + i),
                  imagePath: Value(copied[i]),
                ),
              );
        }
        // Met à jour nombre de pages, miniature et date de modification.
        await _savePagesOrder(documentId, await _orderedPages(documentId));
      });
    } catch (_) {
      for (final path in copied) {
        final file = File(path);
        if (await file.exists()) await file.delete();
      }
      rethrow;
    }
  }

}