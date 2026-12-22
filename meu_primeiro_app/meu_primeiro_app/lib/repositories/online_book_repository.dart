import '../models/online_book.dart';
import '../services/book_api_service.dart';
import '../services/search_cache_service.dart';

class BookSearchResult {
  final List<OnlineBook> books;
  final bool fromCache;

  BookSearchResult({required this.books, required this.fromCache});
}

class OnlineBookRepository {
  final BookApiService? _injectedApi;
  final SearchCacheService? _injectedCache;

  OnlineBookRepository({BookApiService? api, SearchCacheService? cache})
    : _injectedApi = api,
      _injectedCache = cache;

  late final BookApiService _api = _injectedApi ?? BookApiService();
  late final SearchCacheService _cache = _injectedCache ?? SearchCacheService();

  Future<BookSearchResult> search(String query) async {
    try {
      final books = await _api.searchBooks(query);

      try {
        await _cache.save(query, books);
      } catch (_) {
        // A pesquisa funciona mesmo se o cache falhar.
      }

      return BookSearchResult(books: books, fromCache: false);
    } catch (error) {
      try {
        final cachedBooks = await _cache.get(query);

        if (cachedBooks != null) {
          return BookSearchResult(books: cachedBooks, fromCache: true);
        }
      } catch (_) {
        // O cache também pode estar indisponível.
      }

      rethrow;
    }
  }
}
