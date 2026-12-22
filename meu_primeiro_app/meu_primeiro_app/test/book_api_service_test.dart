import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meu_primeiro_app/services/book_api_service.dart';

http.Response _json(Object body, [int status = 200]) {
  return http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  group('BookApiService', () {
    test('converte a resposta da Open Library em OnlineBook', () async {
      final service = BookApiService(
        client: MockClient((request) async {
          expect(request.url.host, 'openlibrary.org');
          expect(request.url.queryParameters['q'], 'dom casmurro');

          return _json({
            'docs': [
              {
                'key': '/works/OL1W',
                'title': 'Dom Casmurro',
                'author_name': ['Machado de Assis'],
                'first_publish_year': 1899,
                'cover_i': 123,
              },
            ],
          });
        }),
      );

      final books = await service.searchBooks('dom casmurro');

      expect(books.length, 1);
      expect(books.first.title, 'Dom Casmurro');
      expect(books.first.author, 'Machado de Assis');
      expect(books.first.firstPublishYear, 1899);
      expect(books.first.coverId, 123);
    });

    test('usa valores padrao quando faltam campos', () async {
      final service = BookApiService(
        client: MockClient((request) async {
          return _json({
            'docs': [
              {'key': '/works/OL2W'},
            ],
          });
        }),
      );

      final books = await service.searchBooks('qualquer');

      expect(books.first.title, 'Sem título');
      expect(books.first.author, 'Autor desconhecido');
      expect(books.first.firstPublishYear, isNull);
      expect(books.first.coverId, isNull);
    });

    test('lanca erro quando o status nao e 200', () async {
      final service = BookApiService(
        client: MockClient((request) async => _json({'erro': 'x'}, 503)),
      );

      expect(() => service.searchBooks('teste'), throwsException);
    });

    test('lanca FormatException quando a resposta e invalida', () async {
      final service = BookApiService(
        client: MockClient((request) async => _json({'docs': 'texto'})),
      );

      expect(() => service.searchBooks('teste'), throwsFormatException);
    });
  });
}
