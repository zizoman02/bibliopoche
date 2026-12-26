
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/book_repository.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final BookRepository repository;

  SearchCubit(this.repository) : super(SearchInitial());

  String currentQuery = '';
  int currentPage = 1;

  Future<void> search(String query) async {
    if (query.trim().length < 3) {
      emit(SearchInitial());
      return;
    }

    currentQuery = query.trim();
    currentPage = 1;
    emit(SearchLoading());

    try {
      final books = await repository.searchBooks(
        query: currentQuery,
        page: currentPage,
      );

      if (books.isEmpty) {
        emit(SearchEmpty());
      } else {
        emit(SearchLoaded(
          books: books,
          page: currentPage,
          hasMore: books.length == 20,
        ));
      }
    } catch (_) {
      emit(SearchError(
        'Unable to load books. Check your internet connection.',
      ));
    }
  }

  Future<void> loadMore() async {
    final currentState = state;

    if (currentState is! SearchLoaded || !currentState.hasMore) return;

    currentPage++;

    try {
      final moreBooks = await repository.searchBooks(
        query: currentQuery,
        page: currentPage,
      );

      emit(SearchLoaded(
        books: [...currentState.books, ...moreBooks],
        page: currentPage,
        hasMore: moreBooks.length == 20,
      ));
    } catch (_) {
      currentPage--;
    }
  }
}
