import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/book.dart';

/// Cópia local (somente leitura) da biblioteca de cada usuário.
///
/// - Chave por UID: `library_books_<uid>`.
/// - Substituída a cada leitura confirmada pelo servidor.
/// - Apagada no logout.
/// - A capa (base64) não é copiada, para economizar espaço e dados pessoais.
class BookCacheService {
  String _key(String userId) => 'library_books_$userId';

  Future<void> saveBooks(String userId, List<Book> books) async {
    final preferences = await SharedPreferences.getInstance();

    final data = books.map((book) {
      return {
        'id': book.id,
        'title': book.title,
        'author': book.author,
        'description': book.description,
        'createdAt': book.createdAt?.toIso8601String(),
      };
    }).toList();

    await preferences.setString(_key(userId), jsonEncode(data));
  }

  Future<List<Book>?> getBooks(String userId) async {
    final preferences = await SharedPreferences.getInstance();

    final cachedData = preferences.getString(_key(userId));

    if (cachedData == null) return null;

    final Object? decoded;

    try {
      decoded = jsonDecode(cachedData);
    } on FormatException {
      // Cache corrompido: descarta.
      await preferences.remove(_key(userId));
      return null;
    }

    if (decoded is! List) return null;

    return decoded.whereType<Map>().map((item) {
      final data = Map<String, dynamic>.from(item);

      final date = data['createdAt'];

      data['createdAt'] = date is String ? DateTime.tryParse(date) : null;

      return Book.fromMap(data['id'].toString(), data);
    }).toList();
  }

  Future<void> clear(String userId) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_key(userId));
  }
}
