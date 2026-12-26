import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/library_book.dart';

class LocalLibraryDataSource {
  Future<List<LibraryBook>> getBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('my_library');

    if (data == null) return [];

    final List<dynamic> decoded = jsonDecode(data);

    return decoded
        .map((item) => LibraryBook.fromJson(item))
        .toList();
  }

  Future<void> saveBooks(List<LibraryBook> books) async {
    final prefs = await SharedPreferences.getInstance();

    final data = jsonEncode(
      books.map((book) => book.toJson()).toList(),
    );

    await prefs.setString('my_library', data);
  }
}