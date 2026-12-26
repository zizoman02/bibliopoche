
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/domain/entities/book.dart';

class OpenLibraryRemoteDataSource {
  final http.Client client;

  OpenLibraryRemoteDataSource({http.Client? client})
      : client = client ?? http.Client();

  Future<List<Book>> searchBooks({
    required String query,
    required int page,
  }) async {
    final uri = Uri.https(
      'openlibrary.org',
      '/search.json',
      {
        'q': query,
        'page': page.toString(),
        'limit': '20',
        'fields':
            'key,title,author_name,cover_i,cover_edition_key,first_publish_year,number_of_pages_median',
      },
    );

    final response = await client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load books');
    }

    final data = jsonDecode(response.body);
    final List<dynamic> documents = data['docs'];

    return documents
        .map((json) => Book.fromJson(json))
        .toList();
  }
}
