import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meu_primeiro_app/main.dart';
import 'package:meu_primeiro_app/models/online_book.dart';

import '../test/support/fakes.dart';

/// Jornada principal no app completo (rotas, Views e ViewModels reais).
///
/// As fontes de dados são falsas (test/support/fakes.dart): o teste não
/// cria contas nem documentos no Firebase de produção e não depende da
/// Open Library estar no ar.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'login -> biblioteca vazia -> adicionar -> editar -> pesquisar -> excluir -> logout',
    (tester) async {
      final auth = FakeAuthRepository();
      final books = FakeBookRepository();
      final online = FakeOnlineBookRepository(
        books: const [
          OnlineBook(
            key: '/works/OL1W',
            title: 'Dom Casmurro',
            author: 'Machado de Assis',
            firstPublishYear: 1899,
          ),
        ],
      );

      await tester.pumpWidget(
        MinhaBibliotecaApp(
          dependencies: fakeDependencies(
            auth: auth,
            books: books,
            online: online,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Login.
      final loginFields = find.byType(TextField);
      await tester.enterText(loginFields.at(0), 'leitor@example.com');
      await tester.enterText(loginFields.at(1), 'senha123');
      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();

      // 2. Tela protegida com estado vazio.
      expect(find.text('Sua biblioteca está vazia'), findsOneWidget);

      // 3. Adicionar livro (com capa pela galeria).
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cover-gallery')));
      await tester.pumpAndSettle();
      final formFields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(formFields.at(0), 'E2E - Livro de teste');
      await tester.enterText(formFields.at(1), 'Autor Fictício');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('E2E - Livro de teste'), findsOneWidget);
      expect(books.storedBooks.single.coverBase64, isNotNull);

      // 4. Editar.
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find
            .descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(TextFormField),
            )
            .at(0),
        'E2E - Livro editado',
      );
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('E2E - Livro editado'), findsOneWidget);

      // 5. Pesquisar na Open Library (falsa) e adicionar.
      await tester.tap(find.byTooltip('Pesquisar livros na internet'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'dom');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Pesquisar'));
      await tester.pumpAndSettle();
      expect(find.text('Dom Casmurro'), findsOneWidget);
      await tester.tap(find.byTooltip('Adicionar à minha biblioteca'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Dom Casmurro'), findsOneWidget);
      expect(find.text('2 livro(s) na sua biblioteca'), findsOneWidget);

      // 6. Excluir o livro editado.
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
      await tester.pumpAndSettle();

      expect(find.text('1 livro(s) na sua biblioteca'), findsOneWidget);

      // 7. Logout volta para o login e limpa o cache.
      await tester.tap(find.byTooltip('Sair'));
      await tester.pumpAndSettle();

      expect(find.text('Bem-vindo de volta!'), findsOneWidget);
      expect(auth.cacheCleared, isTrue);
      expect(auth.currentUser, isNull);
    },
  );
}
