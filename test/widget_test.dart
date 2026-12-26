
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:bibliopoche/core/domain/entities/book.dart';
import 'package:bibliopoche/features/library/domain/library_book.dart';
import 'package:bibliopoche/features/library/domain/library_repository.dart';
import 'package:bibliopoche/features/library/presentation/library_cubit.dart';
import 'package:bibliopoche/features/library/presentation/pages/library_page.dart';

class FakeLibraryRepository implements LibraryRepository {
  @override
  Future<List<LibraryBook>> getBooks() async => [];

  @override
  Future<void> saveBooks(List<LibraryBook> books) async {}
}

void main() {
  testWidgets('Library displays the empty To Read state', (tester) async {
    final cubit = LibraryCubit(FakeLibraryRepository());
    addTearDown(() => cubit.close());

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: const MaterialApp(
          home: LibraryPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('My Library'), findsOneWidget);
    expect(find.text('To Read'), findsOneWidget);
    expect(find.text('Your reading list is empty.'), findsOneWidget);
  });

  testWidgets('Library displays books and switches between tabs',
      (tester) async {
    final cubit = LibraryCubit(FakeLibraryRepository());
    addTearDown(() => cubit.close());

    final book = Book(
      id: '/works/OL123W',
      title: 'The Hobbit',
      authors: ['J.R.R. Tolkien'],
      pageCount: 300,
    );

    await cubit.addBook(
      LibraryBook(
        book: book,
        status: ReadingStatus.toRead,
      ),
    );

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: const MaterialApp(
          home: LibraryPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('The Hobbit'), findsOneWidget);
    expect(find.text('J.R.R. Tolkien'), findsOneWidget);

    await tester.tap(find.text('Reading'));
    await tester.pumpAndSettle();

    expect(
      find.text('You are not reading anything yet.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Read'));
    await tester.pumpAndSettle();

    expect(
      find.text('You have not completed any books yet.'),
      findsOneWidget,
    );
  });
}
