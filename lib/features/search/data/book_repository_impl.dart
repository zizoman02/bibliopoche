import '../../../core/domain/entities/book.dart';
import '../domain/book_repository.dart';
import 'open_library_remote_data_source.dart';

class BookRepositoryImpl implements BookRepository {
  final OpenLibraryRemoteDataSource remoteDataSource;

  BookRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Book>> searchBooks({
    required String query,
    required int page,
  }) {
    return remoteDataSource.searchBooks(
      query: query,
      page: page,
    );
  }
}