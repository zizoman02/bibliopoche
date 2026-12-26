
import 'package:flutter/material.dart';

import '../../../../core/domain/entities/book.dart';

class BookDetailsPage extends StatelessWidget {
  final Book book;

  const BookDetailsPage({
    super.key,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    final coverUrl = book.coverId == null
        ? null
        : 'https://covers.openlibrary.org/b/id/${book.coverId}-L.jpg';

    return Scaffold(
      appBar: AppBar(title: const Text('Book Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Hero(
              tag: 'book-cover-${book.id}',
              child: coverUrl == null
                  ? const Icon(Icons.menu_book, size: 160)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        coverUrl,
                        height: 280,
                        width: 190,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.menu_book, size: 160),
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            Text(
              book.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              book.authors.isEmpty
                  ? 'Unknown author'
                  : book.authors.join(', '),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            _detailRow(
              'First publication',
              book.firstPublishYear?.toString() ?? 'Unknown',
            ),
            _detailRow(
              'Page count',
              book.pageCount?.toString() ?? 'Unknown',
            ),
            _detailRow('Book ID', book.id),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Flexible(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
