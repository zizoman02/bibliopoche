import '../domain/library_book.dart';
import '../domain/library_repository.dart';
import 'local_library_data_source.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  final LocalLibraryDataSource localDataSource;

  LibraryRepositoryImpl(this.localDataSource);

  @override
  Future<List<LibraryBook>> getBooks() {
    return localDataSource.getBooks();
  }

  @override
  Future<void> saveBooks(List<LibraryBook> books) {
    return localDataSource.saveBooks(books);
  }
}