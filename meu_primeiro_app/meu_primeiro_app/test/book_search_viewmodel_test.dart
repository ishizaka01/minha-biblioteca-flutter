import 'package:flutter_test/flutter_test.dart';
import 'package:meu_primeiro_app/models/online_book.dart';
import 'package:meu_primeiro_app/viewmodels/book_search_viewmodel.dart';

import 'support/fakes.dart';

const _books = [
  OnlineBook(
    key: '/works/OL1W',
    title: 'Dom Casmurro',
    author: 'Machado de Assis',
    firstPublishYear: 1899,
  ),
  OnlineBook(key: '/works/OL2W', title: 'Memórias', author: 'Machado'),
];

void main() {
  group('BookSearchViewModel', () {
    late FakeOnlineBookRepository online;
    late FakeBookRepository library;
    late BookSearchViewModel viewModel;

    setUp(() {
      online = FakeOnlineBookRepository(books: _books);
      library = FakeBookRepository();
      viewModel = BookSearchViewModel(
        userId: 'uid-teste',
        searchRepository: online,
        bookRepository: library,
      );
    });

    tearDown(() => viewModel.dispose());

    test('começa no estado idle', () {
      expect(viewModel.state, SearchState.idle);
    });

    test('pesquisa vazia gera erro sem chamar a API', () async {
      await viewModel.search('   ');

      expect(viewModel.state, SearchState.error);
      expect(online.calls, 0);
    });

    test('loading -> success com resultados', () async {
      final future = viewModel.search('dom');

      expect(viewModel.state, SearchState.loading);

      await future;

      expect(viewModel.state, SearchState.success);
      expect(viewModel.results.single.title, 'Dom Casmurro');
    });

    test('pesquisa sem resultados vai para o estado vazio', () async {
      await viewModel.search('inexistente');

      expect(viewModel.state, SearchState.empty);
    });

    test('falha vai para erro e retry recupera', () async {
      online.fail = true;
      await viewModel.search('dom');

      expect(viewModel.state, SearchState.error);

      online.fail = false;
      await viewModel.retry();

      expect(viewModel.state, SearchState.success);
      expect(online.calls, 2);
    });

    test('resultado do cache é sinalizado', () async {
      online.fromCache = true;
      await viewModel.search('dom');

      expect(viewModel.fromCache, isTrue);
    });

    test('adiciona livro da pesquisa na biblioteca do usuário', () async {
      final ok = await viewModel.addToLibrary(_books.first);

      expect(ok, isTrue);
      expect(library.storedBooks.single.title, 'Dom Casmurro');
      expect(library.storedBooks.single.description, contains('1899'));
    });

    test('falha ao adicionar retorna false', () async {
      library.failWrite = true;

      expect(await viewModel.addToLibrary(_books.first), isFalse);
    });
  });
}
