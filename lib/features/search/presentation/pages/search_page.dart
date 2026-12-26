
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../data/open_library_remote_data_source.dart';
import '../../data/book_repository_impl.dart';
import '../../domain/book_repository.dart';
import '../search_cubit.dart';
import '../search_state.dart';

import '../../../../features/library/domain/library_book.dart';
import '../../../../features/library/presentation/library_cubit.dart';

class SearchPage extends StatelessWidget {
  final BookRepository? repository;

  const SearchPage({
    super.key,
    this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchCubit(
        repository ?? BookRepositoryImpl(OpenLibraryRemoteDataSource()),
      ),
      child: const SearchView(),
    );
  }
}

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Books'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              onSubmitted: cubit.search,
              decoration: InputDecoration(
                hintText: 'Search by title or author...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    controller.clear();
                    cubit.search('');
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<SearchCubit, SearchState>(
              builder: (context, state) {
                if (state is SearchInitial) {
                  return const Center(
                    child: Text('Enter at least 3 characters to search.'),
                  );
                }

                if (state is SearchLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (state is SearchEmpty) {
                  return const Center(
                    child: Text('No books found.'),
                  );
                }

                if (state is SearchError) {
                  return Center(child: Text(state.message));
                }

                if (state is SearchLoaded) {
                  return ListView.builder(
                    itemCount: state.books.length +
                        (state.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == state.books.length) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: ElevatedButton(
                              onPressed: () => cubit.loadMore(),
                              child: const Text('Load more'),
                            ),
                          ),
                        );
                      }

                      final book = state.books[index];

                      final coverUrl = book.coverId == null
                          ? null
                          : 'https://covers.openlibrary.org/b/id/${book.coverId}-M.jpg';

                      return ListTile(
                        onTap: () {
                          context.push(
                            '/book/${book.id.split('/').last}',
                            extra: book,
                          );
                        },
                        leading: Hero(
                          tag: 'book-cover-${book.id}',
                          child: coverUrl == null
                              ? const SizedBox(
                                  width: 50,
                                  height: 70,
                                  child: Icon(Icons.menu_book),
                                )
                              : Image.network(
                                  coverUrl,
                                  width: 50,
                                  height: 70,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) {
                                    return const Icon(Icons.menu_book);
                                  },
                                ),
                        ),
                        title: Text(book.title),
                        subtitle: Text(
                          book.authors.isEmpty
                              ? 'Unknown author'
                              : book.authors.join(', '),
                        ),
                        trailing: IconButton(
                          tooltip: 'Add to À lire',
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () async {
                            final libraryCubit =
                                context.read<LibraryCubit>();

                            final alreadyExists =
                                libraryCubit.state.any(
                              (item) => item.book.id == book.id,
                            );

                            if (alreadyExists) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Book already in your library',
                                  ),
                                ),
                              );
                              return;
                            }

                            await libraryCubit.addBook(
                              LibraryBook(
                                book: book,
                                status: ReadingStatus.toRead,
                              ),
                            );

                            if (!context.mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Book added to À lire!'),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
