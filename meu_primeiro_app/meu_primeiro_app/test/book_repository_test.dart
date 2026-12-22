import 'package:flutter_test/flutter_test.dart';
import 'package:meu_primeiro_app/models/book.dart';
import 'package:meu_primeiro_app/repositories/book_repository.dart';
import 'package:meu_primeiro_app/services/book_cache_service.dart';
import 'package:meu_primeiro_app/services/book_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Serviço remoto falso: controla se o "servidor" responde ou falha.
class FakeBookService extends BookService {
  bool offline = false;
  List<Book> serverBooks = [];

  @override
  Future<List<Book>> getBooks(String userId) async {
    if (offline) throw Exception('unavailable');
    return serverBooks;
  }
}

void main() {
  group('BookRepository + BookCacheService (offline)', () {
    late FakeBookService service;
    late BookCacheService cache;
    late BookRepository repository;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      service = FakeBookService();
      cache = BookCacheService();
      repository = BookRepository(service: service, cache: cache);
    });

    test('online: devolve dados do servidor e atualiza o cache', () async {
      service.serverBooks = [
        const Book(
          id: '1',
          title: 'Dom Casmurro',
          author: 'Machado',
          description: '',
        ),
      ];

      final result = await repository.getBooks('uid-a');

      expect(result.fromCache, isFalse);
      expect((await cache.getBooks('uid-a'))!.single.title, 'Dom Casmurro');
    });

    test('offline: devolve o cache e sinaliza a origem', () async {
      service.serverBooks = [
        const Book(
          id: '1',
          title: 'Dom Casmurro',
          author: 'Machado',
          description: '',
        ),
      ];
      await repository.getBooks('uid-a');

      service.offline = true;
      final result = await repository.getBooks('uid-a');

      expect(result.fromCache, isTrue);
      expect(result.books.single.title, 'Dom Casmurro');
    });

    test('offline sem cache propaga o erro', () async {
      service.offline = true;

      expect(() => repository.getBooks('uid-a'), throwsException);
    });

    test('cache é separado por UID e apagado no logout', () async {
      service.serverBooks = [
        const Book(id: '1', title: 'Livro da A', author: 'A', description: ''),
      ];
      await repository.getBooks('uid-a');

      expect(await cache.getBooks('uid-b'), isNull);

      await cache.clear('uid-a');
      expect(await cache.getBooks('uid-a'), isNull);
    });

    test('cache corrompido é descartado', () async {
      SharedPreferences.setMockInitialValues({'library_books_uid-a': '{{x'});

      expect(await BookCacheService().getBooks('uid-a'), isNull);
    });
  });
}
