import '../models/book.dart';
import '../services/book_cache_service.dart';
import '../services/book_service.dart';

class BookLoadResult {
  final List<Book> books;
  final bool fromCache;

  BookLoadResult({required this.books, required this.fromCache});
}

class BookRepository {
  static const Duration readTimeout = Duration(seconds: 10);
  static const Duration writeTimeout = Duration(seconds: 15);

  final BookService? _injectedService;
  final BookCacheService? _injectedCache;

  BookRepository({BookService? service, BookCacheService? cache})
    : _injectedService = service,
      _injectedCache = cache;

  // Inicialização sob demanda: só acessa Firebase quando necessário.
  late final BookService _service = _injectedService ?? BookService();

  // O cache também só é inicializado quando for utilizado.
  late final BookCacheService _cache = _injectedCache ?? BookCacheService();

  /// Busca no servidor; se falhar (sem rede, timeout), usa a cópia local
  /// e sinaliza a origem com `fromCache: true`.
  Future<BookLoadResult> getBooks(String userId) async {
    try {
      final books = await _service.getBooks(userId).timeout(readTimeout);

      try {
        await _cache.saveBooks(userId, books);
      } catch (_) {
        // Continua funcionando caso o cache falhe.
      }

      return BookLoadResult(books: books, fromCache: false);
    } catch (_) {
      List<Book>? cachedBooks;

      try {
        cachedBooks = await _cache.getBooks(userId);
      } catch (_) {
        cachedBooks = null;
      }

      if (cachedBooks != null) {
        return BookLoadResult(books: cachedBooks, fromCache: true);
      }

      rethrow;
    }
  }

  // As escritas têm tempo limite: sem conexão, a operação falha com erro
  // em vez de ficar carregando para sempre.
  Future<void> addBook(String userId, Book book) {
    return _service.addBook(userId, book).timeout(writeTimeout);
  }

  Future<void> updateBook(String userId, Book book) {
    return _service.updateBook(userId, book).timeout(writeTimeout);
  }

  Future<void> deleteBook(String userId, String bookId) {
    return _service.deleteBook(userId, bookId).timeout(writeTimeout);
  }
}
