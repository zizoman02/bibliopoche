
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/domain/entities/book.dart';
import '../../domain/library_book.dart';
import '../library_cubit.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'My Library',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.bookmark_border), text: 'To Read'),
              Tab(icon: Icon(Icons.menu_book), text: 'Reading'),
              Tab(icon: Icon(Icons.check_circle_outline), text: 'Read'),
            ],
          ),
        ),
        body: BlocBuilder<LibraryCubit, List<LibraryBook>>(
          builder: (context, books) {
            return TabBarView(
              children: [
                _buildList(context, books, ReadingStatus.toRead),
                _buildList(context, books, ReadingStatus.reading),
                _buildList(context, books, ReadingStatus.read),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<LibraryBook> books,
    ReadingStatus status,
  ) {
    final filtered = books
        .where((item) => item.status == status)
        .toList();

    if (filtered.isEmpty) {
      return _emptyState(status);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;

        if (isWide) {
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate:
                const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 430,
              mainAxisExtent: 300,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              return _bookCard(context, filtered[index], status);
            },
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            return _bookCard(context, filtered[index], status);
          },
        );
      },
    );
  }

  Widget _emptyState(ReadingStatus status) {
    final messages = {
      ReadingStatus.toRead: 'Your reading list is empty.',
      ReadingStatus.reading: 'You are not reading anything yet.',
      ReadingStatus.read: 'You have not completed any books yet.',
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_stories_outlined,
              size: 65,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              messages[status]!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Find a book and add it to your library.',
              style: TextStyle(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bookCard(
    BuildContext context,
    LibraryBook item,
    ReadingStatus status,
  ) {
    final book = item.book;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _openBook(context, item),
                  child: Hero(
                    tag: 'book-cover-${book.id}',
                    child: _bookCover(book),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        book.authors.isEmpty
                            ? 'Unknown author'
                            : book.authors.join(', '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (book.firstPublishYear != null) ...[
                        const SizedBox(height: 5),
                        Text(
                          'Published ${book.firstPublishYear}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                      if (book.pageCount != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${book.pageCount} pages',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Book actions',
                  onSelected: (value) {
                    final cubit = context.read<LibraryCubit>();

                    switch (value) {
                      case 'toRead':
                        cubit.moveBook(book.id, ReadingStatus.toRead);
                        break;
                      case 'reading':
                        cubit.moveBook(book.id, ReadingStatus.reading);
                        break;
                      case 'read':
                        cubit.moveBook(book.id, ReadingStatus.read);
                        break;
                      case 'delete':
                        cubit.removeBook(book.id);
                        break;
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'toRead',
                      child: Text('Move to To Read'),
                    ),
                    PopupMenuItem(
                      value: 'reading',
                      child: Text('Move to Reading'),
                    ),
                    PopupMenuItem(
                      value: 'read',
                      child: Text('Move to Read'),
                    ),
                    PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Remove book'),
                    ),
                  ],
                ),
              ],
            ),

            if (status == ReadingStatus.reading) ...[
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Reading progress',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    book.pageCount == null
                        ? '${item.currentPage} pages'
                        : '${item.currentPage} / ${book.pageCount}',
                  ),
                ],
              ),
              const SizedBox(height: 9),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0,
                  end: item.progress,
                ),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeInOut,
                builder: (context, value, child) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 9,
                    ),
                  );
                },
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${(item.progress * 100).round()}% completed',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _updateProgress(context, item),
                    icon: const Icon(Icons.edit, size: 17),
                    label: const Text('Update page'),
                  ),
                ],
              ),
            ],

            if (status == ReadingStatus.read) ...[
              const Divider(height: 24),
              Row(
                children: [
                  const Text(
                    'Your rating',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  ...List.generate(5, (index) {
                    final rating = index + 1;

                    return IconButton(
                      tooltip: 'Rate $rating stars',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 44,
                      ),
                      onPressed: () {
                        context.read<LibraryCubit>().rateBook(
                              book.id,
                              rating,
                            );
                      },
                      icon: Icon(
                        rating <= (item.rating ?? 0)
                            ? Icons.star
                            : Icons.star_border,
                        color: Colors.amber,
                      ),
                    );
                  }),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _bookCover(Book book) {
    final urls = <String>[];

    if (book.coverId != null) {
      urls.add(
        'https://covers.openlibrary.org/b/id/${book.coverId}-M.jpg',
      );
    }

    if (book.coverEditionKey != null) {
      urls.add(
        'https://covers.openlibrary.org/b/olid/${book.coverEditionKey}-M.jpg',
      );
    }

    return SizedBox(
      width: 65,
      height: 95,
      child: urls.isEmpty
          ? _coverPlaceholder()
          : _CoverImage(urls: urls),
    );
  }

  Widget _coverPlaceholder() {
    return Container(
      width: 65,
      height: 95,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.menu_book,
        size: 38,
        color: Colors.grey,
      ),
    );
  }

  void _openBook(BuildContext context, LibraryBook item) {
    context.push(
      '/book/${item.book.id.split('/').last}',
      extra: item.book,
    );
  }

  Future<void> _updateProgress(
    BuildContext context,
    LibraryBook item,
  ) async {
    final controller = TextEditingController(
      text: item.currentPage.toString(),
    );

    final page = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Update reading progress'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: item.book.pageCount == null
                  ? 'Current page'
                  : 'Current page (max ${item.book.pageCount})',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = int.tryParse(controller.text);

                if (value == null || value < 0) return;

                if (item.book.pageCount != null &&
                    value > item.book.pageCount!) {
                  return;
                }

                Navigator.pop(dialogContext, value);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (page != null && context.mounted) {
      await context.read<LibraryCubit>().updateProgress(
            item.book.id,
            page,
          );
    }
  }
}

class _CoverImage extends StatefulWidget {
  final List<String> urls;

  const _CoverImage({required this.urls});

  @override
  State<_CoverImage> createState() => _CoverImageState();
}

class _CoverImageState extends State<_CoverImage> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (currentIndex >= widget.urls.length) {
      return Container(
        color: Colors.grey.shade200,
        child: const Icon(Icons.menu_book, size: 38),
      );
    }

    return Image.network(
      widget.urls[currentIndex],
      width: 65,
      height: 95,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && currentIndex < widget.urls.length) {
            setState(() => currentIndex++);
          }
        });

        return const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      },
    );
  }
}
