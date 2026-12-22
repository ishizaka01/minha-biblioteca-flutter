import 'package:flutter_test/flutter_test.dart';
import 'package:meu_primeiro_app/models/book.dart';
import 'package:meu_primeiro_app/repositories/book_repository.dart';
import 'package:meu_primeiro_app/viewmodels/book_viewmodel.dart';

class FakeBookRepository extends BookRepository {
  final List<Book> storedBooks = [];

  bool failRead = false;
  bool failWrite = false;
  bool failDelete = false;

  int addCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;

  @override
  Future<BookLoadResult> getBooks(String userId) async {
    if (failRead) {
      throw Exception('Erro de leitura');
    }

    return BookLoadResult(
      books: List<Book>.from(storedBooks),
      fromCache: false,
    );
  }

  @override
  Future<void> addBook(String userId, Book book) async {
    if (failWrite) {
      throw Exception('Erro ao cadastrar');
    }

    addCalls++;

    storedBooks.add(
      Book(
        id: 'book-1',
        title: book.title,
        author: book.author,
        description: book.description,
        createdAt: book.createdAt,
        coverBase64: book.coverBase64,
      ),
    );
  }

  @override
  Future<void> updateBook(String userId, Book book) async {
    if (failWrite) {
      throw Exception('Erro ao atualizar');
    }

    updateCalls++;

    final index = storedBooks.indexWhere((item) => item.id == book.id);

    if (index == -1) {
      throw Exception('Livro não encontrado');
    }

    storedBooks[index] = book;
  }

  @override
  Future<void> deleteBook(String userId, String bookId) async {
    if (failDelete) {
      throw Exception('Erro ao excluir');
    }

    deleteCalls++;

    storedBooks.removeWhere((book) => book.id == bookId);
  }
}

void main() {
  group('BookViewModel', () {
    late FakeBookRepository repository;
    late BookViewModel viewModel;

    setUp(() {
      repository = FakeBookRepository();

      viewModel = BookViewModel(
        userId: 'usuario-teste',
        repository: repository,
      );
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('deve carregar os livros', () async {
      repository.storedBooks.add(
        const Book(
          id: '1',
          title: 'Harry Potter',
          author: 'J. K. Rowling',
          description: 'Fantasia',
        ),
      );

      await viewModel.loadBooks();

      expect(viewModel.books.length, 1);
      expect(viewModel.books.first.title, 'Harry Potter');
      expect(viewModel.loading, false);
      expect(viewModel.errorMessage, null);
    });

    test('deve cadastrar um livro', () async {
      const book = Book(
        title: 'Dom Casmurro',
        author: 'Machado de Assis',
        description: 'Literatura brasileira',
      );

      final result = await viewModel.saveBook(book);

      expect(result, true);
      expect(repository.addCalls, 1);
      expect(viewModel.books.length, 1);
      expect(viewModel.books.first.title, 'Dom Casmurro');
    });

    test('deve editar um livro', () async {
      repository.storedBooks.add(
        const Book(
          id: '1',
          title: 'Título antigo',
          author: 'Autor',
          description: '',
        ),
      );

      final result = await viewModel.saveBook(
        const Book(
          id: '1',
          title: 'Título atualizado',
          author: 'Autor',
          description: 'Descrição atualizada',
        ),
      );

      expect(result, true);
      expect(repository.updateCalls, 1);
      expect(viewModel.books.first.title, 'Título atualizado');
    });

    test('deve excluir um livro', () async {
      repository.storedBooks.add(
        const Book(
          id: '1',
          title: 'Livro para excluir',
          author: 'Autor',
          description: '',
        ),
      );

      final result = await viewModel.deleteBook('1');

      expect(result, true);
      expect(repository.deleteCalls, 1);
      expect(viewModel.books, isEmpty);
    });

    test('deve informar erro quando não conseguir cadastrar', () async {
      repository.failWrite = true;

      final result = await viewModel.saveBook(
        const Book(title: 'Livro de teste', author: 'Autor', description: ''),
      );

      expect(result, false);
      expect(viewModel.errorMessage, 'Não foi possível salvar o livro.');
    });

    test('deve informar erro quando não conseguir carregar', () async {
      repository.failRead = true;

      await viewModel.loadBooks();

      expect(viewModel.books, isEmpty);
      expect(viewModel.loading, false);
      expect(viewModel.errorMessage, 'Não foi possível carregar os livros.');
    });
    test('estado vai de loading para vazio e depois sucesso', () async {
      final future = viewModel.loadBooks();
      expect(viewModel.state, LibraryState.loading);
      await future;
      expect(viewModel.state, LibraryState.empty);

      await viewModel.saveBook(
        const Book(title: 'Novo', author: 'Autor', description: ''),
      );
      expect(viewModel.state, LibraryState.success);
    });

    test('erro e recuperação com nova tentativa', () async {
      repository.failRead = true;
      await viewModel.loadBooks();
      expect(viewModel.state, LibraryState.error);

      repository.failRead = false;
      await viewModel.loadBooks();
      expect(viewModel.state, LibraryState.empty);
      expect(viewModel.errorMessage, isNull);
    });

    test('dados do cache bloqueiam escrita (modo somente leitura)', () async {
      final offlineRepository = _OfflineRepository();
      final offlineViewModel = BookViewModel(
        userId: 'usuario-teste',
        repository: offlineRepository,
      );

      await offlineViewModel.loadBooks();

      expect(offlineViewModel.fromCache, isTrue);
      expect(offlineViewModel.canWrite, isFalse);

      final saved = await offlineViewModel.saveBook(
        const Book(title: 'X', author: 'Y', description: ''),
      );
      final deleted = await offlineViewModel.deleteBook('1');

      expect(saved, isFalse);
      expect(deleted, isFalse);
      expect(offlineRepository.writes, 0);
      expect(offlineViewModel.errorMessage, BookViewModel.offlineWriteMessage);

      offlineViewModel.dispose();
    });
  });
}

class _OfflineRepository extends BookRepository {
  int writes = 0;

  @override
  Future<BookLoadResult> getBooks(String userId) async {
    return BookLoadResult(
      books: const [
        Book(id: '1', title: 'Salvo', author: 'Autor', description: ''),
      ],
      fromCache: true,
    );
  }

  @override
  Future<void> addBook(String userId, Book book) async => writes++;

  @override
  Future<void> deleteBook(String userId, String bookId) async => writes++;
}
