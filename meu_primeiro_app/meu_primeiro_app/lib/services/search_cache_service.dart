import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/online_book.dart';

class SearchCacheService {
  String _cacheKey(String query) {
    return 'open_library_${query.trim().toLowerCase()}';
  }

  Future<void> save(String query, List<OnlineBook> books) async {
    final preferences = await SharedPreferences.getInstance();

    final data = books.map((book) => book.toMap()).toList();

    await preferences.setString(_cacheKey(query), jsonEncode(data));
  }

  Future<List<OnlineBook>?> get(String query) async {
    final preferences = await SharedPreferences.getInstance();

    final data = preferences.getString(_cacheKey(query));

    if (data == null) return null;

    final decoded = jsonDecode(data);

    if (decoded is! List) return null;

    return decoded
        .whereType<Map>()
        .map((item) => OnlineBook.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }
}
