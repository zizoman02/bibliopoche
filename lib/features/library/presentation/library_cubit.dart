
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/library_book.dart';
import '../domain/library_repository.dart';

class LibraryCubit extends Cubit<List<LibraryBook>> {
  final LibraryRepository repository;

  LibraryCubit(this.repository) : super([]);

  // Load saved books from local storage.
  Future<void> loadLibrary() async {
    final books = await repository.getBooks();
    emit(books);
  }

  // Add a book only if it does not already exist.
  Future<void> addBook(LibraryBook newBook) async {
    final alreadyExists = state.any(
      (item) => item.book.id == newBook.book.id,
    );

    if (alreadyExists) return;

    final updated = [...state, newBook];

    emit(updated);
    await repository.saveBooks(updated);
  }

  // Change a book's reading status.
  Future<void> moveBook(String id, ReadingStatus status) async {
    final index = state.indexWhere(
      (item) => item.book.id == id,
    );

    if (index == -1) return;

    final item = state[index];

    if (item.status == status) return;

    final now = DateTime.now();

    final updated = [...state];

    final currentPage = switch (status) {
      ReadingStatus.toRead => 0,
      ReadingStatus.reading =>
        item.status == ReadingStatus.read ? 0 : item.currentPage,
      ReadingStatus.read =>
        item.book.pageCount ?? item.currentPage,
    };

    updated[index] = LibraryBook(
      book: item.book,
      status: status,
      currentPage: currentPage,
      rating: status == ReadingStatus.read ? item.rating : null,
      completedAt: status == ReadingStatus.read ? now : null,
    );

    if (status == ReadingStatus.read) {
      _moveBookToEnd(updated, id);
    }

    emit(updated);
    await repository.saveBooks(updated);
  }

  // Update reading progress and automatically complete books.
  Future<void> updateProgress(String id, int page) async {
    final index = state.indexWhere(
      (item) =>
          item.book.id == id &&
          item.status == ReadingStatus.reading,
    );

    if (index == -1) return;

    final item = state[index];
    final maxPages = item.book.pageCount;

    final safePage = maxPages != null
        ? page.clamp(0, maxPages)
        : (page < 0 ? 0 : page);

    final isCompleted =
        maxPages != null && safePage >= maxPages;

    final updated = [...state];

    updated[index] = LibraryBook(
      book: item.book,
      status: isCompleted
          ? ReadingStatus.read
          : ReadingStatus.reading,
      currentPage: safePage,
      completedAt: isCompleted ? DateTime.now() : null,
    );

    if (isCompleted) {
      _moveBookToEnd(updated, id);
    }

    emit(updated);
    await repository.saveBooks(updated);
  }

  // Move a book to the end of the list.
  void _moveBookToEnd(List<LibraryBook> books, String id) {
    final index = books.indexWhere(
      (item) => item.book.id == id,
    );

    if (index == -1) return;

    final book = books.removeAt(index);
    books.add(book);
  }

  // Allow ratings only for completed books.
  Future<void> rateBook(String id, int rating) async {
    if (rating < 1 || rating > 5) return;

    final index = state.indexWhere(
      (item) =>
          item.book.id == id &&
          item.status == ReadingStatus.read,
    );

    if (index == -1) return;

    final item = state[index];

    final updated = [...state];

    updated[index] = LibraryBook(
      book: item.book,
      status: item.status,
      currentPage: item.currentPage,
      rating: rating,
      completedAt: item.completedAt,
    );

    emit(updated);
    await repository.saveBooks(updated);
  }

  // Remove a book from the library.
  Future<void> removeBook(String id) async {
    final updated = state
        .where((item) => item.book.id != id)
        .toList();

    if (updated.length == state.length) return;

    emit(updated);
    await repository.saveBooks(updated);
  }
}
