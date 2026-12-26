import 'package:flutter_test/flutter_test.dart';
import 'package:bibliopoche/core/domain/entities/book.dart';
import 'package:bibliopoche/features/library/domain/library_book.dart';

void main() {
  final book = Book(
    id: '/works/OL123W',
    title: 'The Hobbit',
    authors: ['J.R.R. Tolkien'],
    pageCount: 300,
    coverEditionKey: 'OL456M',
  );

  group('LibraryBook', () {
    test('calculates reading progress correctly', () {
      final libraryBook = LibraryBook(
        book: book,
        status: ReadingStatus.reading,
        currentPage: 150,
      );

      expect(libraryBook.progress, 0.5);
    });

    test('does not exceed 100 percent progress', () {
      final libraryBook = LibraryBook(
        book: book,
        status: ReadingStatus.reading,
        currentPage: 400,
      );

      expect(libraryBook.progress, 1.0);
    });

    test('returns zero progress when page count is unavailable', () {
      final bookWithoutPages = Book(
        id: '1',
        title: 'Unknown pages',
        authors: [],
      );

      final libraryBook = LibraryBook(
        book: bookWithoutPages,
        status: ReadingStatus.toRead,
      );

      expect(libraryBook.progress, 0.0);
    });

    test('converts to JSON and back without losing information', () {
      final original = LibraryBook(
        book: book,
        status: ReadingStatus.reading,
        currentPage: 120,
      );

      final restored = LibraryBook.fromJson(original.toJson());

      expect(restored.book.id, original.book.id);
      expect(restored.book.title, original.book.title);
      expect(restored.book.coverEditionKey, original.book.coverEditionKey);
      expect(restored.status, ReadingStatus.reading);
      expect(restored.currentPage, 120);
    });
  });
}