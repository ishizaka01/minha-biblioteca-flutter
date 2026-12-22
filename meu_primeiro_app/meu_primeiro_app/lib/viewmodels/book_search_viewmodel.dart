import 'package:material_ui/material_ui.dart';

import '../models/book.dart';
import '../models/online_book.dart';
import '../repositories/book_repository.dart';
import '../repositories/online_book_repository.dart';

/// Estados da tela de pesquisa.
enum SearchState { idle, loading, success, empty, error }

class BookSearchViewModel extends ChangeNotifier {
  final String userId;

  final OnlineBookRepository _searchRepository;

  final BookRepository _bookRepository;

  BookSearchViewModel({
    required this.userId,
    OnlineBookRepository? searchRepository,
    BookRepository? bookRepository,
  }) : _searchRepository = searchRepository ?? OnlineBookRepository(),
       _bookRepository = bookRepository ?? BookRepository();

  List<OnlineBook> results = [];

  bool loading = false;
  bool fromCache = false;
  bool hasSearched = false;

  String? errorMessage;

  String _lastQuery = '';

  // Cada pesquisa recebe um número; respostas antigas são ignoradas.
  int _requestId = 0;

  SearchState get state {
    if (loading && results.isEmpty) return SearchState.loading;
    if (errorMessage != null && results.isEmpty) return SearchState.error;
    if (!hasSearched) return SearchState.idle;
    if (results.isEmpty) return SearchState.empty;
    return SearchState.success;
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      errorMessage = 'Digite o título ou autor do livro.';
      results = [];
      hasSearched = true;
      notifyListeners();
      return;
    }

    _lastQuery = query.trim();
    final requestId = ++_requestId;

    loading = true;
    errorMessage = null;
    hasSearched = true;
    fromCache = false;
    notifyListeners();

    try {
      final result = await _searchRepository.search(_lastQuery);

      if (requestId != _requestId) return;

      results = result.books;
      fromCache = result.fromCache;
    } catch (_) {
      if (requestId != _requestId) return;

      results = [];
      errorMessage = 'Não foi possível pesquisar. Verifique sua conexão e tente novamente.';
    } finally {
      if (requestId == _requestId) {
        loading = false;
        notifyListeners();
      }
    }
  }

  /// "Tentar novamente" repete a última pesquisa.
  Future<void> retry() => search(_lastQuery);

  Future<bool> addToLibrary(OnlineBook onlineBook) async {
    try {
      if (userId.isEmpty) {
        throw Exception('Usuário não autenticado.');
      }

      final book = Book(
        title: onlineBook.title,
        author: onlineBook.author,
        description: onlineBook.firstPublishYear == null
            ? 'Adicionado pela Open Library'
            : 'Ano de publicação: ${onlineBook.firstPublishYear}',
      );

      await _bookRepository.addBook(userId, book);

      return true;
    } catch (_) {
      return false;
    }
  }
}
