import 'package:material_ui/material_ui.dart';

import '../models/book.dart';
import '../repositories/book_repository.dart';

/// Estados que a tela da biblioteca desenha de forma diferente.
enum LibraryState { loading, success, empty, error }

class BookViewModel extends ChangeNotifier {
  static const String offlineWriteMessage =
      'Sem conexão: a biblioteca está em modo somente leitura. '
      'Conecte-se para adicionar, editar ou excluir.';

  final BookRepository _repository;
  final String userId;

  BookViewModel({required this.userId, BookRepository? repository})
    : _repository = repository ?? BookRepository();

  List<Book> books = [];

  bool loading = false;
  bool fromCache = false;

  String? errorMessage;

  /// Dados vindos do cache local não podem ser alterados (evita conflitos).
  bool get canWrite => !fromCache;

  LibraryState get state {
    if (loading && books.isEmpty) return LibraryState.loading;
    if (errorMessage != null && books.isEmpty) return LibraryState.error;
    if (books.isEmpty) return LibraryState.empty;
    return LibraryState.success;
  }

  Future<void> loadBooks() async {
    loading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.getBooks(userId);

      books = result.books;
      fromCache = result.fromCache;
    } catch (_) {
      errorMessage = 'Não foi possível carregar os livros.';
      fromCache = false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> saveBook(Book book) async {
    if (!canWrite) {
      errorMessage = offlineWriteMessage;
      notifyListeners();
      return false;
    }

    try {
      if (userId.isEmpty) {
        throw Exception('Usuário não autenticado.');
      }

      if (book.id.isEmpty) {
        await _repository.addBook(userId, book);
      } else {
        await _repository.updateBook(userId, book);
      }

      await loadBooks();

      return errorMessage == null;
    } catch (_) {
      errorMessage = 'Não foi possível salvar o livro.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteBook(String bookId) async {
    if (!canWrite) {
      errorMessage = offlineWriteMessage;
      notifyListeners();
      return false;
    }

    try {
      await _repository.deleteBook(userId, bookId);

      await loadBooks();

      return errorMessage == null;
    } catch (_) {
      errorMessage = 'Não foi possível excluir o livro.';
      notifyListeners();
      return false;
    }
  }
}
