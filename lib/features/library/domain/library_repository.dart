import 'library_book.dart';

abstract class LibraryRepository {
  Future<List<LibraryBook>> getBooks();

  Future<void> saveBooks(List<LibraryBook> books);
}