import 'package:flutter_test/flutter_test.dart';
import 'package:bible_side/common/books.dart';

/// Every book code listed in the navigation sections, in section order,
/// mapped to its name.
Map<String, String> navigationBooks() => {
      for (final section in booksInSectionsMapping.values)
        ...(section['books'] as Map).cast<String, String>(),
    };

void main() {
  group('Book lists agree -', () {
    // booksMapping drives whole-Bible search, so a book missing here is a
    // book search never looks in.
    test('booksMapping lists every navigation book', () {
      final missing = navigationBooks()
          .keys
          .where((code) => !booksMapping.containsKey(code))
          .toList();
      expect(missing, isEmpty, reason: 'missing from booksMapping');
    });

    test('booksMapping uses the same names as navigation', () {
      final mismatched = navigationBooks()
          .entries
          .where((e) =>
              booksMapping.containsKey(e.key) && booksMapping[e.key] != e.value)
          .map((e) => '${e.key}: ${booksMapping[e.key]} != ${e.value}')
          .toList();
      expect(mismatched, isEmpty);
    });

    test('booksMapping has no books missing from navigation', () {
      final navigation = navigationBooks();
      final extra =
          booksMapping.keys.where((code) => !navigation.containsKey(code));
      expect(extra, isEmpty, reason: 'in booksMapping but not navigation');
    });

    test('bookNumOfChaptersMapping covers every navigation book', () {
      final missing = navigationBooks()
          .keys
          .where((code) => !bookNumOfChaptersMapping.containsKey(code))
          .toList();
      expect(missing, isEmpty, reason: 'missing from bookNumOfChaptersMapping');
    });
  });
}
