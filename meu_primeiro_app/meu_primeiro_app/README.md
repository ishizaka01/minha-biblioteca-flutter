# Minha Biblioteca

Aplicativo Flutter (Android) para gerenciar uma biblioteca pessoal de livros.
Trabalho final de Desenvolvimento Mobile II — Unilavras, 2º semestre de 2026.
Autor: Henrique Cândido Ishizaka (matrícula 0032434, turma 3DESISL).

## Problema, público e objetivo

Leitores costumam anotar os livros que têm ou querem ler em lugares
espalhados (notas, prints, conversas). O Minha Biblioteca reúne tudo em uma
conta própria: a pessoa entra, cadastra, edita e remove livros (com capa
opcional pela câmera ou galeria), pesquisa obras na Open Library para
adicioná-las e consulta a lista mesmo sem internet (modo somente leitura).

**Fluxo principal:** login/cadastro → biblioteca (vazia ou com livros) →
adicionar/editar/excluir → pesquisar na Open Library e adicionar → sair.

## Funcionalidades

| Requisito | Implementação |
|---|---|
| MVVM + estados | `LibraryState` e `SearchState` (loading, sucesso, vazio, erro) com "Tentar novamente" |
| Serviço Web | `BookApiService` (Open Library `search.json`, timeout 12 s, status ≠ 200 e JSON inválido tratados) |
| Cache / offline | `BookCacheService` (biblioteca por UID) e `SearchCacheService`; origem sinalizada e escrita bloqueada offline |
| Autenticação | Firebase Auth e-mail/senha, sessão restaurada, telas protegidas, logout limpa o cache |
| CRUD Firestore | `users/{uid}/books/{bookId}` via `BookService` / `BookRepository` |
| Regras | `firestore.rules` + 9 testes automatizados em `firestore_rules_test/` |
| Recurso nativo | Câmera com permissão em tempo de execução (`permission_handler`), alternativa pela galeria, atalho para Configurações |
| Testes | unidade + widget em `test/`, jornada em `integration_test/app_test.dart` |

## Arquitetura (MVVM)

| Camada | Pasta | Responsabilidade |
|---|---|---|
| View | `lib/views`, `lib/widgets` | Desenha o estado e envia comandos; não importa Firebase, HTTP ou plugins |
| ViewModel | `lib/viewmodels` | Estado (loading, sucesso, vazio, erro), validação e comandos |
| Repository | `lib/repositories` | Coordena serviço remoto e cache |
| Service | `lib/services` | Firebase Auth, Firestore, HTTP, SharedPreferences, câmera/galeria |
| Model | `lib/models` | `Book`, `OnlineBook`, `AppUser` |

`lib/app_dependencies.dart` monta as dependências reais; os testes usam
versões falsas (`test/support/fakes.dart`), sem acessar Firebase ou rede.

```
lib/
  main.dart, app_dependencies.dart, firebase_options.dart
  models/        app_user.dart, book.dart, online_book.dart
  services/      auth_service.dart, book_service.dart, book_api_service.dart,
                 book_cache_service.dart, search_cache_service.dart,
                 cover_photo_service.dart
  repositories/  auth_repository.dart, book_repository.dart,
                 online_book_repository.dart
  viewmodels/    auth_viewmodel.dart, book_viewmodel.dart,
                 book_search_viewmodel.dart, cover_picker_viewmodel.dart
  views/         login_view.dart, register_view.dart, home_view.dart,
                 search_books_view.dart
  widgets/       empty_library_view.dart
test/            testes de unidade e widget (+ support/fakes.dart)
integration_test/app_test.dart
firestore_rules_test/   testes das regras no Firebase Emulator
```

## Configuração

- **Firebase:** projeto `minha-biblioteca-2007` (Auth e-mail/senha + Cloud
  Firestore). `lib/firebase_options.dart` e `android/app/google-services.json`
  só identificam o projeto; quem protege os dados são as regras. Para usar
  outro projeto: `flutterfire configure` e
  `firebase deploy --only firestore:rules`.
- **API:** Open Library Search API (`https://openlibrary.org/search.json`),
  pública, sem chave.
- **Assinatura:** crie `android/key.properties` (fora do Git) com
  `storePassword`, `keyPassword`, `keyAlias` e `storeFile` apontando para a
  sua chave `.jks`. Nunca publique senhas, chaves ou tokens.

## Reproduzir a partir de um clone limpo

Ambiente usado: Flutter 3.50.1 (stable), Dart 3.14, Android SDK 36/37, JDK 21.

```bash
git clone https://github.com/ishizaka01/minha-biblioteca-flutter.git
cd minha-biblioteca-flutter
git checkout v1.1.0
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test integration_test/app_test.dart -d <id-do-emulador>
flutter run
```

Regras do Firestore (precisa de Node.js e Java 21+):

```bash
cd firestore_rules_test
npm install
npm test
```

Release (exige `android/key.properties`):

```bash
flutter build apk --release
flutter build appbundle --release
```

Saídas: `build/app/outputs/flutter-apk/app-release.apk` e
`build/app/outputs/bundle/release/app-release.aab`.

## Recursos externos

Flutter/Dart, Firebase (Auth, Firestore, Emulator Suite), Open Library
Search e Covers API, pacotes do `pubspec.yaml` (firebase_core, firebase_auth,
cloud_firestore, http, shared_preferences, image_picker, permission_handler,
material_ui). Assistentes de IA (ChatGPT e Claude) foram usados como apoio
no código, nos testes e na documentação.
