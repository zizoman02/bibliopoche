import '../../../core/domain/entities/book.dart';

abstract class BookRepository {
  Future<List<Book>> searchBooks({
    required String query,
    required int page,
  });
}