import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/book_cache_service.dart';

class AuthRepository {
  final AuthService? _injectedService;
  final BookCacheService? _injectedCache;

  AuthRepository({AuthService? service, BookCacheService? cache})
    : _injectedService = service,
      _injectedCache = cache;

  // Inicialização sob demanda: só acessa o Firebase quando necessário.
  late final AuthService _service = _injectedService ?? AuthService();
  late final BookCacheService _cache = _injectedCache ?? BookCacheService();

  Future<AppUser?> login(String email, String password) {
    return _service.login(email, password);
  }

  Future<AppUser?> register(String name, String email, String password) {
    return _service.register(name, email, password);
  }

  /// Encerra a sessão e apaga a cópia local dos livros desta conta,
  /// para que outra pessoa no mesmo aparelho não veja os dados.
  Future<void> logout() async {
    final uid = _service.currentUser?.uid;

    if (uid != null) {
      try {
        await _cache.clear(uid);
      } catch (_) {
        // O logout continua mesmo se o cache falhar.
      }
    }

    await _service.logout();
  }

  AppUser? get currentUser => _service.currentUser;

  Stream<AppUser?> get authStateChanges => _service.authStateChanges;
}
