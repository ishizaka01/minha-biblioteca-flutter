import 'repositories/auth_repository.dart';
import 'repositories/book_repository.dart';
import 'repositories/online_book_repository.dart';
import 'services/cover_photo_service.dart';

/// Raiz de composição: monta as dependências reais do app.
///
/// Nos testes, as mesmas Views recebem versões falsas (test/support/fakes.dart),
/// então nenhum teste acessa Firebase, rede ou plugin nativo.
class AppDependencies {
  final AuthRepository authRepository;
  final BookRepository bookRepository;
  final OnlineBookRepository onlineBookRepository;
  final CoverPhotoService coverPhotoService;

  AppDependencies({
    required this.authRepository,
    required this.bookRepository,
    required this.onlineBookRepository,
    required this.coverPhotoService,
  });

  factory AppDependencies.production() {
    return AppDependencies(
      authRepository: AuthRepository(),
      bookRepository: BookRepository(),
      onlineBookRepository: OnlineBookRepository(),
      coverPhotoService: CoverPhotoService(),
    );
  }
}
