import '../../../core/domain/entities/book.dart';

enum ReadingStatus { toRead, reading, read }

class LibraryBook {
  final Book book;
  final ReadingStatus status;
  final int currentPage;
  final int? rating;
  final DateTime? completedAt;

  const LibraryBook({
    required this.book,
    required this.status,
    this.currentPage = 0,
    this.rating,
    this.completedAt,
  });

  double get progress {
    if (book.pageCount == null || book.pageCount == 0) {
      return 0;
    }

    return (currentPage / book.pageCount!)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  Map<String, dynamic> toJson() => {
        'book': {
          'key': book.id,
          'cover_edition_key': book.coverEditionKey,
          'title': book.title,
          'author_name': book.authors,
          'cover_i': book.coverId,
          'first_publish_year': book.firstPublishYear,
          'number_of_pages_median': book.pageCount,
        },
        'status': status.name,
        'currentPage': currentPage,
        'rating': rating,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory LibraryBook.fromJson(Map<String, dynamic> json) {
    return LibraryBook(
      book: Book.fromJson(
        Map<String, dynamic>.from(json['book']),
      ),
      status: ReadingStatus.values.firstWhere(
        (value) => value.name == json['status'],
        orElse: () => ReadingStatus.toRead,
      ),
      currentPage: json['currentPage'] ?? 0,
      rating: json['rating'],
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'])
          : null,
    );
  }
}