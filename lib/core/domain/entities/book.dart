
class Book {
  final String id;
  final String title;
  final List<String> authors;
  final int? coverId;
  final String? coverEditionKey;
  final int? firstPublishYear;
  final int? pageCount;

  const Book({
    required this.id,
    required this.title,
    required this.authors,
    this.coverId,
    this.coverEditionKey,
    this.firstPublishYear,
    this.pageCount,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['key'] ?? '',
      title: json['title'] ?? 'Unknown title',
      authors: List<String>.from(json['author_name'] ?? []),
      coverId: json['cover_i'] is int ? json['cover_i'] : null,
      coverEditionKey: json['cover_edition_key'],
      firstPublishYear: json['first_publish_year'],
      pageCount: json['number_of_pages_median'],
    );
  }
}
