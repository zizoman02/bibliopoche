import 'package:flutter_test/flutter_test.dart';
import 'package:bibliopoche/core/domain/entities/book.dart';
import 'package:bibliopoche/features/library/domain/library_book.dart';
import 'package:bibliopoche/features/library/domain/library_repository.dart';
import 'package:bibliopoche/features/library/presentation/library_cubit.dart';

class FakeLibraryRepository implements LibraryRepository {
  List<LibraryBook> savedBooks = [];

  @override
  Future<List<LibraryBook>> getBooks() async {
    return savedBooks;
  }

  @override
  Future<void> saveBooks(List<LibraryBook> books) async {
    savedBooks = List.from(books);
  }
}

void main() {
  late FakeLibraryRepository repository;
  late LibraryCubit cubit;

  final book = Book(
    id: '/works/OL123W',
    title: 'The Hobbit',
    authors: ['J.R.R. Tolkien'],
    pageCount: 300,
  );

  setUp(() {
    repository = FakeLibraryRepository();
    cubit = LibraryCubit(repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  group('LibraryCubit', () {
    test('adds a book to the library', () async {
      final libraryBook = LibraryBook(
        book: book,
        status: ReadingStatus.toRead,
      );

      await cubit.addBook(libraryBook);

      expect(cubit.state.length, 1);
      expect(cubit.state.first.book.title, 'The Hobbit');
      expect(repository.savedBooks.length, 1);
    });

    test('does not add the same book twice', () async {
      final libraryBook = LibraryBook(
        book: book,
        status: ReadingStatus.toRead,
      );

      await cubit.addBook(libraryBook);
      await cubit.addBook(libraryBook);

      expect(cubit.state.length, 1);
    });

    test('automatically marks a book as read at 100 percent progress',
        () async {
      await cubit.addBook(
        LibraryBook(
          book: book,
          status: ReadingStatus.reading,
          currentPage: 0,
        ),
      );

      await cubit.updateProgress(book.id, 300);

      expect(cubit.state.first.status, ReadingStatus.read);
      expect(cubit.state.first.currentPage, 300);
      expect(cubit.state.first.progress, 1.0);
    });

    test('allows rating only for completed books', () async {
      await cubit.addBook(
        LibraryBook(
          book: book,
          status: ReadingStatus.toRead,
        ),
      );

      await cubit.rateBook(book.id, 5);

      expect(cubit.state.first.rating, isNull);

      await cubit.moveBook(book.id, ReadingStatus.read);
      await cubit.rateBook(book.id, 5);

      expect(cubit.state.first.rating, 5);
    });
  });
}