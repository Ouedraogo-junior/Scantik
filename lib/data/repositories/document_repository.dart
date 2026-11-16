import 'package:drift/drift.dart';
import 'package:scantik/data/local/app_database.dart';

class DocumentRepository {
  DocumentRepository(this._db);

  final AppDatabase _db;

  /// Tous les documents, du plus récent au plus ancien.
  /// La liste se met à jour toute seule quand la base change.
  Stream<List<ScanDocument>> watchAll() {
    final query = _db.select(_db.scanDocuments)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query.watch();
  }

  /// Crée un document vide et renvoie son identifiant.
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

  /// Supprime un document (et ses pages, grâce à la suppression en cascade).
  Future<void> delete(int id) {
    return (_db.delete(_db.scanDocuments)..where((t) => t.id.equals(id))).go();
  }
}