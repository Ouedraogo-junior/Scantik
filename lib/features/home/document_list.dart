import 'package:scantik/data/local/app_database.dart';

enum DocumentSort { newest, oldest, nameAsc }

/// Garde les documents dont le nom contient [query] (sans tenir compte des
/// majuscules), puis les trie. À égalité, l'ordre de création départage.
List<ScanDocument> filterAndSortDocuments(
  List<ScanDocument> documents, {
  required String query,
  required DocumentSort sort,
}) {
  final needle = query.trim().toLowerCase();
  final result = needle.isEmpty
      ? List.of(documents)
      : documents
          .where((doc) => doc.name.toLowerCase().contains(needle))
          .toList();

  int byDateNewestFirst(ScanDocument a, ScanDocument b) {
    final byDate = b.updatedAt.compareTo(a.updatedAt);
    return byDate != 0 ? byDate : b.id.compareTo(a.id);
  }

  switch (sort) {
    case DocumentSort.newest:
      result.sort(byDateNewestFirst);
    case DocumentSort.oldest:
      result.sort((a, b) => byDateNewestFirst(b, a));
    case DocumentSort.nameAsc:
      result.sort((a, b) {
        final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        return byName != 0 ? byName : a.id.compareTo(b.id);
      });
  }
  return result;
}