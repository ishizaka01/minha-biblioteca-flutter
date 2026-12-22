import 'dart:async';

import 'package:meu_primeiro_app/app_dependencies.dart';
import 'package:meu_primeiro_app/models/app_user.dart';
import 'package:meu_primeiro_app/models/book.dart';
import 'package:meu_primeiro_app/models/online_book.dart';
import 'package:meu_primeiro_app/repositories/auth_repository.dart';
import 'package:meu_primeiro_app/repositories/book_repository.dart';
import 'package:meu_primeiro_app/repositories/online_book_repository.dart';
import 'package:meu_primeiro_app/services/cover_photo_service.dart';

/// Versões falsas das dependências: nenhum teste acessa Firebase, rede ou
/// plugin nativo. Os dados são fictícios.

class FakeAuthRepository extends AuthRepository {
  AppUser? user;
  final String validPassword;
  bool cacheCleared = false;
  int logoutCalls = 0;

  final _controller = StreamController<AppUser?>.broadcast();

  FakeAuthRepository({this.user, this.validPassword = 'senha123'});

  @override
  Future<AppUser?> login(String email, String password) async {
    if (password != validPassword) {
      throw Exception('credencial inválida');
    }

    user = AppUser(uid: 'uid-teste', email: email, displayName: 'Leitor');
    _controller.add(user);
    return user;
  }

  @override
  Future<AppUser?> register(String name, String email, String password) async {
    user = AppUser(uid: 'uid-novo', email: email, displayName: name);
    _controller.add(user);
    return user;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    cacheCleared = true;
    user = null;
    _controller.add(null);
  }

  @override
  AppUser? get currentUser => user;

  @override
  Stream<AppUser?> get authStateChanges => _controller.stream;
}

class FakeBookRepository extends BookRepository {
  final List<Book> storedBooks = [];

  bool failRead = false;
  bool failWrite = false;
  bool failDelete = false;
  bool offline = false;

  /// Quando definido, a leitura espera este completer (simula loading).
  Completer<void>? readGate;

  int addCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  int _nextId = 1;

  @override
  Future<BookLoadResult> getBooks(String userId) async {
    if (readGate != null) await readGate!.future;

    if (failRead) {
      throw Exception('Erro de leitura');
    }

    return BookLoadResult(
      books: List<Book>.from(storedBooks),
      fromCache: offline,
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
        id: 'book-${_nextId++}',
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

class FakeOnlineBookRepository extends OnlineBookRepository {
  List<OnlineBook> books;
  bool fail = false;
  bool fromCache = false;
  int calls = 0;

  FakeOnlineBookRepository({List<OnlineBook>? books})
    : books = books ?? const [];

  @override
  Future<BookSearchResult> search(String query) async {
    calls++;

    if (fail) throw Exception('sem conexão');

    final filtered = books
        .where((b) => b.title.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return BookSearchResult(books: filtered, fromCache: fromCache);
  }
}

class FakeCoverPhotoService extends CoverPhotoService {
  CoverPhotoResult cameraResult;
  CoverPhotoResult galleryResult;
  int settingsOpened = 0;

  FakeCoverPhotoService({
    this.cameraResult = const CoverPhotoResult(CoverPhotoStatus.denied),
    this.galleryResult = const CoverPhotoResult(
      CoverPhotoStatus.picked,
      // PNG 1x1 transparente, fictício.
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
    ),
  });

  @override
  Future<CoverPhotoResult> fromCamera() async => cameraResult;

  @override
  Future<CoverPhotoResult> fromGallery() async => galleryResult;

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

AppDependencies fakeDependencies({
  FakeAuthRepository? auth,
  FakeBookRepository? books,
  FakeOnlineBookRepository? online,
  FakeCoverPhotoService? cover,
}) {
  return AppDependencies(
    authRepository: auth ?? FakeAuthRepository(),
    bookRepository: books ?? FakeBookRepository(),
    onlineBookRepository: online ?? FakeOnlineBookRepository(),
    coverPhotoService: cover ?? FakeCoverPhotoService(),
  );
}
