import '../../../core/domain/entities/book.dart';

sealed class SearchState {}

final class SearchInitial extends SearchState {}

final class SearchLoading extends SearchState {}

final class SearchLoaded extends SearchState {
  final List<Book> books;
  final int page;
  final bool hasMore;

  SearchLoaded({
    required this.books,
    required this.page,
    required this.hasMore,
  });
}

final class SearchEmpty extends SearchState {}

final class SearchError extends SearchState {
  final String message;

  SearchError(this.message);
}