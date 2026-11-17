import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:scantik/data/local/app_database.dart';
import 'package:scantik/data/repositories/document_repository.dart';

void main() {
  late AppDatabase db;
  late Directory tempDir;
  late DocumentRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tempDir = Directory.systemTemp.createTempSync('scantik_test_');
    repository = DocumentRepository(db, filesDir: () async => tempDir);
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  /// Crée de faux fichiers image, comme ceux que renvoie le scanner.
  List<String> makeSources(int count) {
    return List.generate(count, (i) {
      final file = File(p.join(tempDir.path, 'source_$i.jpg'))
        ..writeAsBytesSync([1, 2, 3, i]);
      return file.path;
    });
  }

  test('créer, lister et supprimer un document', () async {
    final id = await repository.create(name: 'Facture test');
    final documents = await repository.watchAll().first;

    expect(documents, hasLength(1));
    expect(documents.single.name, 'Facture test');
    expect(documents.single.pageCount, 0);

    await repository.delete(id);
    expect(await repository.watchAll().first, isEmpty);
  });

  test('un scan est copié dans le stockage de l\'application et enregistré',
      () async {
    final sources = makeSources(2);

    final id = await repository.createFromScan(
      name: 'Scan test',
      imagePaths: sources,
    );
    final doc = (await repository.watchAll().first).single;

    expect(doc.id, id);
    expect(doc.pageCount, 2);
    expect(doc.thumbnailPath, isNot(sources.first));
    expect(File(doc.thumbnailPath!).existsSync(), isTrue);

    await repository.delete(id);

    expect(Directory(p.dirname(doc.thumbnailPath!)).existsSync(), isFalse);
    // Les fichiers d'origine ne sont jamais touchés.
    expect(File(sources.first).existsSync(), isTrue);
  });

  test('un scan sans page est refusé', () {
    expect(
      repository.createFromScan(name: 'Vide', imagePaths: const []),
      throwsArgumentError,
    );
  });

  test('renommer un document', () async {
    final id = await repository.create(name: 'Ancien nom');

    await repository.rename(id, '  Facture mars  ');

    final doc = (await repository.watchAll().first).single;
    expect(doc.name, 'Facture mars');
    expect(repository.rename(id, '   '), throwsArgumentError);
  });

  test('les pages d\'un document sont renvoyées dans l\'ordre', () async {
    final id = await repository.createFromScan(
      name: 'Trois pages',
      imagePaths: makeSources(3),
    );

    final pages = await repository.watchPages(id).first;

    expect(pages.map((page) => page.position), [0, 1, 2]);
    expect(
      pages.map((page) => p.basename(page.imagePath)),
      ['page_1.jpg', 'page_2.jpg', 'page_3.jpg'],
    );
  });

  test('réorganiser les pages renumérote et met à jour la miniature',
      () async {
    final id = await repository.createFromScan(
      name: 'Trois pages',
      imagePaths: makeSources(3),
    );

    // La page 3 passe en première position.
    await repository.reorderPages(id, 2, 0);

    final pages = await repository.watchPages(id).first;
    expect(
      pages.map((page) => p.basename(page.imagePath)),
      ['page_3.jpg', 'page_1.jpg', 'page_2.jpg'],
    );
    expect(pages.map((page) => page.position), [0, 1, 2]);

    final doc = (await repository.watchAll().first).single;
    expect(p.basename(doc.thumbnailPath!), 'page_3.jpg');
  });

  test('supprimer une page met à jour le document', () async {
    final id = await repository.createFromScan(
      name: 'Trois pages',
      imagePaths: makeSources(3),
    );
    final pages = await repository.watchPages(id).first;

    await repository.deletePage(pages[1].id);

    final remaining = await repository.watchPages(id).first;
    expect(
      remaining.map((page) => p.basename(page.imagePath)),
      ['page_1.jpg', 'page_3.jpg'],
    );
    expect(remaining.map((page) => page.position), [0, 1]);
    expect((await repository.watchAll().first).single.pageCount, 2);
    expect(File(pages[1].imagePath).existsSync(), isFalse);
  });

  test('supprimer la dernière page supprime le document', () async {
    final id = await repository.createFromScan(
      name: 'Une page',
      imagePaths: makeSources(1),
    );
    final page = (await repository.watchPages(id).first).single;
    final folder = Directory(p.dirname(page.imagePath));

    await repository.deletePage(page.id);

    expect(await repository.watchAll().first, isEmpty);
    expect(folder.existsSync(), isFalse);
  });


  test('ajouter des pages les place à la fin du document', () async {
    final id = await repository.createFromScan(
      name: 'Deux pages',
      imagePaths: makeSources(2),
    );
    final thumbnailBefore =
        (await repository.watchAll().first).single.thumbnailPath;

    final extra = File(p.join(tempDir.path, 'extra.jpg'))
      ..writeAsBytesSync([9, 9, 9]);
    await repository.addPages(id, [extra.path]);

    final pages = await repository.watchPages(id).first;
    expect(
      pages.map((page) => p.basename(page.imagePath)),
      ['page_1.jpg', 'page_2.jpg', 'page_3.jpg'],
    );
    expect(pages.map((page) => page.position), [0, 1, 2]);
    expect(File(pages.last.imagePath).readAsBytesSync(), [9, 9, 9]);

    final doc = (await repository.watchAll().first).single;
    expect(doc.pageCount, 3);
    expect(doc.thumbnailPath, thumbnailBefore);
    // Le fichier d'origine n'est pas touché.
    expect(extra.existsSync(), isTrue);
  });

  test('ajouter des pages n\'écrase pas une page existante', () async {
    final id = await repository.createFromScan(
      name: 'Trois pages',
      imagePaths: makeSources(3),
    );
    final pages = await repository.watchPages(id).first;
    // On supprime la page 2 : il reste page_1.jpg et page_3.jpg.
    await repository.deletePage(pages[1].id);

    final extra = File(p.join(tempDir.path, 'extra.jpg'))
      ..writeAsBytesSync([9, 9, 9]);
    await repository.addPages(id, [extra.path]);

    final result = await repository.watchPages(id).first;
    expect(
      result.map((page) => p.basename(page.imagePath)),
      ['page_1.jpg', 'page_3.jpg', 'page_4.jpg'],
    );
    // L'ancienne page 3 a gardé son contenu.
    expect(File(result[1].imagePath).readAsBytesSync(), [1, 2, 3, 2]);
  });

  test('ajouter des pages : cas refusés', () async {
    final id = await repository.createFromScan(
      name: 'Une page',
      imagePaths: makeSources(1),
    );
    final emptyId = await repository.create(name: 'Sans page');

    expect(repository.addPages(id, const []), throwsArgumentError);
    expect(repository.addPages(emptyId, makeSources(1)), throwsStateError);
  });
}