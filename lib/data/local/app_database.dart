import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Un document scanné (un PDF composé de plusieurs pages).
@DataClassName('ScanDocument')
class ScanDocuments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get pageCount => integer().withDefault(const Constant(0))();
  TextColumn get pdfPath => text().nullable()();
  TextColumn get thumbnailPath => text().nullable()();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
}

/// Une page d'un document : une image, un filtre et une rotation.
@DataClassName('ScanPage')
class ScanPages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get documentId =>
      integer().references(ScanDocuments, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get imagePath => text()();
  TextColumn get filter => text().withDefault(const Constant('original'))();
  IntColumn get rotation => integer().withDefault(const Constant(0))();
}

@DriftDatabase(tables: [ScanDocuments, ScanPages])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'scantik'));

  /// Pour les tests (base en mémoire).
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}