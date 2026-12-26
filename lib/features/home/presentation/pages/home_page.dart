
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/domain/entities/book.dart';
import '../../../library/domain/library_book.dart';
import '../../../library/presentation/library_cubit.dart';
import '../../../settings/presentation/settings_cubit.dart';
import '../../../settings/presentation/settings_state.dart';
import '../../../search/data/open_library_remote_data_source.dart';
import '../widgets/animated_goal_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Book>> recommendationsFuture;

  @override
  void initState() {
    super.initState();
    recommendationsFuture = _loadRecommendations();
  }

  String _getRecommendationQuery() {
    final books = context.read<LibraryCubit>().state;

    // Prefer authors of books currently being read.
    final currentBook = books.cast<LibraryBook?>().firstWhere(
          (item) => item?.status == ReadingStatus.reading,
          orElse: () => null,
        );

    // Otherwise, use the author of a recently completed book.
    final completedBooks = books
        .where((item) => item.status == ReadingStatus.read)
        .toList()
      ..sort((a, b) {
        return (b.completedAt ?? DateTime(1900))
            .compareTo(a.completedAt ?? DateTime(1900));
      });

    final selectedBook = currentBook ??
        (completedBooks.isNotEmpty ? completedBooks.first : null);

    if (selectedBook != null && selectedBook.book.authors.isNotEmpty) {
      return 'author:${selectedBook.book.authors.first}';
    }

    // General recommendation when the library is empty.
    return 'subject:fiction';
  }

  Future<List<Book>> _loadRecommendations() async {
    final source = OpenLibraryRemoteDataSource();

    return source.searchBooks(
      query: _getRecommendationQuery(),
      page: 1,
    );
  }

  Future<void> _refreshRecommendations() async {
    setState(() {
      recommendationsFuture = _loadRecommendations();
    });

    try {
      await recommendationsFuture;
    } catch (_) {
      // FutureBuilder displays the error state.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final currentYear = DateTime.now().year;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BiblioPoche 📚',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh recommendations',
            onPressed: _refreshRecommendations,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<LibraryCubit, List<LibraryBook>>(
        builder: (context, books) {
          return BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, settings) {
              final completedBooks = books.where((item) {
                return item.status == ReadingStatus.read &&
                    item.completedAt?.year == currentYear;
              }).toList();

              final readingBooks = books
                  .where((item) => item.status == ReadingStatus.reading)
                  .toList();

              final allCompleted = books
                  .where((item) => item.status == ReadingStatus.read)
                  .toList()
                ..sort((a, b) {
                  final dateA = a.completedAt;
                  final dateB = b.completedAt;

                  if (dateA == null && dateB == null) return 0;
                  if (dateA == null) return 1;
                  if (dateB == null) return -1;

                  return dateB.compareTo(dateA);
                });

              final recentBook =
                  allCompleted.isEmpty ? null : allCompleted.first;

              final goal = settings.annualGoal;

              return RefreshIndicator(
                onRefresh: _refreshRecommendations,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, Reader! 👋',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ready to discover your next favorite book?',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Animated annual reading goal.
                      AnimatedGoalCard(
                        currentYear: currentYear,
                        completedBooks: completedBooks.length,
                        goal: goal,
                      ),

                      const SizedBox(height: 28),

                      // Books currently being read.
                      const Text(
                        'Continue reading',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (readingBooks.isEmpty)
                        _emptyMessage(
                          context,
                          'You are not reading any books right now.',
                        )
                      else
                        ...readingBooks.map(
                          (item) => _buildReadingCard(context, item),
                        ),

                      const SizedBox(height: 28),

                      // Most recently completed book.
                      const Text(
                        'Recently completed 📖',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (recentBook == null)
                        _emptyMessage(
                          context,
                          'Your completed books will appear here.',
                        )
                      else
                        _buildRecentCard(context, recentBook),

                      const SizedBox(height: 28),

                      // Recommendations from Open Library.
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Recommended for you ✨',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _refreshRecommendations,
                            child: const Text('Refresh'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      FutureBuilder<List<Book>>(
                        future: recommendationsFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const SizedBox(
                              height: 170,
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          if (snapshot.hasError) {
                            return _emptyMessage(
                              context,
                              'Could not load recommendations. Try refreshing.',
                            );
                          }

                          final savedIds =
                              books.map((item) => item.book.id).toSet();

                          final suggestions = (snapshot.data ?? [])
                              .where((book) => !savedIds.contains(book.id))
                              .take(10)
                              .toList();

                          if (suggestions.isEmpty) {
                            return _emptyMessage(
                              context,
                              'No new recommendations available right now.',
                            );
                          }

                          return SizedBox(
                            height: 235,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: suggestions.length,
                              itemBuilder: (context, index) {
                                return _recommendationCard(
                                  context,
                                  suggestions[index],
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _emptyMessage(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(message),
    );
  }

  Widget _buildReadingCard(BuildContext context, LibraryBook item) {
    final book = item.book;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        onTap: () => _openBook(context, book),
        leading: _buildCover(book),
        title: Text(
          book.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              book.pageCount == null
                  ? '${item.currentPage} pages read'
                  : '${item.currentPage} / ${book.pageCount} pages',
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: item.progress),
            const SizedBox(height: 5),
            Text(
              '${(item.progress * 100).round()}% completed',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentCard(BuildContext context, LibraryBook item) {
    final book = item.book;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        onTap: () => _openBook(context, book),
        leading: _buildCover(book),
        title: Text(
          book.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              book.authors.isEmpty
                  ? 'Unknown author'
                  : book.authors.join(', '),
            ),
            if (item.completedAt != null)
              Text(
                'Completed ${item.completedAt!.day}/'
                '${item.completedAt!.month}/'
                '${item.completedAt!.year}',
              ),
          ],
        ),
        trailing: const Icon(
          Icons.check_circle,
          color: Colors.green,
        ),
      ),
    );
  }

  Widget _buildCover(Book book) {
    final url = book.coverId != null
        ? 'https://covers.openlibrary.org/b/id/${book.coverId}-M.jpg'
        : book.coverEditionKey != null
            ? 'https://covers.openlibrary.org/b/olid/${book.coverEditionKey}-M.jpg'
            : null;

    return Hero(
      tag: 'book-cover-${book.id}',
      child: SizedBox(
        width: 55,
        height: 75,
        child: url == null
            ? const Icon(Icons.menu_book, size: 40)
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.menu_book, size: 40);
                },
              ),
      ),
    );
  }

  Widget _recommendationCard(BuildContext context, Book book) {
    final colors = Theme.of(context).colorScheme;

    final coverUrl = book.coverId != null
        ? 'https://covers.openlibrary.org/b/id/${book.coverId}-M.jpg'
        : book.coverEditionKey != null
            ? 'https://covers.openlibrary.org/b/olid/${book.coverEditionKey}-M.jpg'
            : null;

    return Container(
      width: 145,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openBook(context, book),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: coverUrl == null
                      ? Icon(
                          Icons.menu_book,
                          size: 45,
                          color: colors.primary,
                        )
                      : Image.network(
                          coverUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.menu_book,
                              size: 45,
                              color: colors.primary,
                            );
                          },
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => _addRecommendation(context, book),
                        child: const Text('Add to library'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addRecommendation(
    BuildContext context,
    Book book,
  ) async {
    final cubit = context.read<LibraryCubit>();

    final alreadyExists = cubit.state.any(
      (item) => item.book.id == book.id,
    );

    if (alreadyExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This book is already in your library.')),
      );
      return;
    }

    await cubit.addBook(
      LibraryBook(
        book: book,
        status: ReadingStatus.toRead,
      ),
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${book.title} added to your library')),
    );
  }

  void _openBook(BuildContext context, Book book) {
    context.push(
      '/book/${book.id.split('/').last}',
      extra: book,
    );
  }
}
