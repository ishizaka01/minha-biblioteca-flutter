import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/online_book.dart';

class BookApiService {
  final http.Client _client;

  BookApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<OnlineBook>> searchBooks(String query) async {
    final url = Uri.https('openlibrary.org', '/search.json', {
      'q': query,
      'fields': 'key,title,author_name,first_publish_year,cover_i',
      'limit': '15',
    });

    final response = await _client
        .get(
          url,
          headers: {
            'Accept': 'application/json',
            'User-Agent': 'MinhaBiblioteca/1.0',
          },
        )
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('Erro ao consultar a API.');
    }

    final data = jsonDecode(response.body);

    if (data is! Map<String, dynamic> || data['docs'] is! List) {
      throw const FormatException('Resposta inválida da API.');
    }

    final documents = data['docs'] as List;

    return documents
        .whereType<Map>()
        .map((item) => OnlineBook.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }
}
