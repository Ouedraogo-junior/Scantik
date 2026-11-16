import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scantik/data/local/app_database.dart';
import 'package:scantik/data/repositories/document_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return DocumentRepository(ref.watch(databaseProvider));
});

/// La liste des documents, mise à jour automatiquement.
final documentsProvider = StreamProvider<List<ScanDocument>>((ref) {
  return ref.watch(documentRepositoryProvider).watchAll();
});