import 'package:flutter_test/flutter_test.dart';
import 'package:bibliopoche/core/domain/entities/book.dart';

void main() {
  group('Book', () {
    test('creates a Book from valid JSON', () {
      final book = Book.fromJson({
        'key': '/works/OL123W',
        'title': 'The Hobbit',
        'author_name': ['J.R.R. Tolkien'],
        'cover_i': 12345,
        'cover_edition_key': 'OL456M',
        'first_publish_year': 1937,
        'number_of_pages_median': 310,
      });

      expect(book.id, '/works/OL123W');
      expect(book.title, 'The Hobbit');
      expect(book.authors, ['J.R.R. Tolkien']);
      expect(book.coverId, 12345);
      expect(book.coverEditionKey, 'OL456M');
      expect(book.firstPublishYear, 1937);
      expect(book.pageCount, 310);
    });

    test('uses default values when JSON fields are missing', () {
      final book = Book.fromJson({});

      expect(book.id, '');
      expect(book.title, 'Unknown title');
      expect(book.authors, isEmpty);
      expect(book.coverId, isNull);
      expect(book.pageCount, isNull);
    });
  });
}