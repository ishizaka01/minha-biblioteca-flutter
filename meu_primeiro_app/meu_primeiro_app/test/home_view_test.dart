import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meu_primeiro_app/app_dependencies.dart';
import 'package:meu_primeiro_app/models/app_user.dart';
import 'package:meu_primeiro_app/models/book.dart';
import 'package:meu_primeiro_app/views/home_view.dart';

import 'support/fakes.dart';

const _user = AppUser(uid: 'uid-teste', displayName: 'Leitor');

Widget _app(AppDependencies dependencies) {
  return MaterialApp(
    home: HomeView(dependencies: dependencies),
    routes: {'/login': (_) => const Scaffold(body: Text('tela de login'))},
  );
}

void main() {
  group('HomeView (estados da biblioteca)', () {
    testWidgets('mostra loading e depois o estado vazio', (tester) async {
      final books = FakeBookRepository()..readGate = Completer<void>();
      final deps = fakeDependencies(
        auth: FakeAuthRepository(user: _user),
        books: books,
      );

      await tester.pumpWidget(_app(deps));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      books.readGate!.complete();
      await tester.pumpAndSettle();

      expect(find.text('Sua biblioteca está vazia'), findsOneWidget);
    });

    testWidgets('erro mostra "Tentar novamente" e recupera', (tester) async {
      final books = FakeBookRepository()..failRead = true;
      final deps = fakeDependencies(
        auth: FakeAuthRepository(user: _user),
        books: books,
      );

      await tester.pumpWidget(_app(deps));
      await tester.pumpAndSettle();

      expect(find.text('Não foi possível carregar os livros.'), findsOneWidget);

      books.failRead = false;
      books.storedBooks.add(
        const Book(
          id: '1',
          title: 'Dom Casmurro',
          author: 'Machado',
          description: '',
        ),
      );

      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      expect(find.text('Dom Casmurro'), findsOneWidget);
    });

    testWidgets('modo offline mostra aviso e bloqueia o cadastro', (
      tester,
    ) async {
      final books = FakeBookRepository()
        ..offline = true
        ..storedBooks.add(
          const Book(
            id: '1',
            title: 'Livro salvo',
            author: 'A',
            description: '',
          ),
        );
      final deps = fakeDependencies(
        auth: FakeAuthRepository(user: _user),
        books: books,
      );

      await tester.pumpWidget(_app(deps));
      await tester.pumpAndSettle();

      expect(find.textContaining('Modo offline'), findsOneWidget);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.textContaining('somente leitura'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('câmera negada mostra alternativa da galeria', (tester) async {
      final deps = fakeDependencies(auth: FakeAuthRepository(user: _user));

      await tester.pumpWidget(_app(deps));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('cover-camera')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('cover-message')), findsOneWidget);
      expect(find.textContaining('pela galeria'), findsOneWidget);
    });

    testWidgets('sem sessão redireciona para o login', (tester) async {
      final deps = fakeDependencies(auth: FakeAuthRepository());

      await tester.pumpWidget(_app(deps));
      await tester.pumpAndSettle();

      expect(find.text('tela de login'), findsOneWidget);
    });
  });
}
