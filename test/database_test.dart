import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scantik/data/local/app_database.dart';
import 'package:scantik/data/repositories/document_repository.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('créer, lister et supprimer un document', () async {
    final repository = DocumentRepository(db);

    final id = await repository.create(name: 'Facture test');
    final documents = await repository.watchAll().first;

    expect(documents, hasLength(1));
    expect(documents.single.name, 'Facture test');
    expect(documents.single.pageCount, 0);

    await repository.delete(id);
    expect(await repository.watchAll().first, isEmpty);
  });
}