import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scantik/data/local/app_database.dart';
import 'package:scantik/data/repositories/document_repository.dart';
import 'package:scantik/features/home/document_list.dart';

void main() {
  late AppDatabase db;
  late Directory tempDir;
  late DocumentRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tempDir = Directory.systemTemp.createTempSync('scantik_list_test_');
    repository = DocumentRepository(db, filesDir: () async => tempDir);
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Future<List<ScanDocument>> makeDocuments(List<String> names) async {
    for (final name in names) {
      await repository.create(name: name);
    }
    return repository.watchAll().first;
  }

  test('la recherche ignore les majuscules', () async {
    final docs = await makeDocuments(
      ['Facture mars', 'Contrat', 'facture avril'],
    );

    final result = filterAndSortDocuments(
      docs,
      query: 'FACTURE',
      sort: DocumentSort.nameAsc,
    );

    expect(result.map((doc) => doc.name), ['facture avril', 'Facture mars']);
  });

  test('une recherche vide garde tous les documents', () async {
    final docs = await makeDocuments(['A', 'B', 'C']);

    final result = filterAndSortDocuments(
      docs,
      query: '   ',
      sort: DocumentSort.newest,
    );

    expect(result, hasLength(3));
  });

  test('le tri par nom ignore les majuscules', () async {
    final docs = await makeDocuments(['banane', 'Abricot', 'cerise']);

    final result = filterAndSortDocuments(
      docs,
      query: '',
      sort: DocumentSort.nameAsc,
    );

    expect(result.map((doc) => doc.name), ['Abricot', 'banane', 'cerise']);
  });

  test('une recherche sans résultat renvoie une liste vide', () async {
    final docs = await makeDocuments(['Facture', 'Contrat']);

    final result = filterAndSortDocuments(
      docs,
      query: 'passeport',
      sort: DocumentSort.newest,
    );

    expect(result, isEmpty);
  });

  test('plus récents et plus anciens sont deux ordres opposés', () async {
    final docs = await makeDocuments(['A', 'B', 'C']);

    final newest = filterAndSortDocuments(
      docs,
      query: '',
      sort: DocumentSort.newest,
    );
    final oldest = filterAndSortDocuments(
      docs,
      query: '',
      sort: DocumentSort.oldest,
    );

    expect(
      newest.map((doc) => doc.id).toList(),
      oldest.map((doc) => doc.id).toList().reversed.toList(),
    );
  });
}