import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meu_primeiro_app/main.dart';

import 'support/fakes.dart';

void main() {
  group('LoginView', () {
    testWidgets('campos vazios mostram validação', (tester) async {
      await tester.pumpWidget(
        MinhaBibliotecaApp(dependencies: fakeDependencies()),
      );

      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();

      expect(find.text('Preencha todos os campos.'), findsOneWidget);
    });

    testWidgets('senha errada mostra erro e continua no login', (tester) async {
      await tester.pumpWidget(
        MinhaBibliotecaApp(dependencies: fakeDependencies()),
      );

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'leitor@example.com');
      await tester.enterText(fields.at(1), 'errada');
      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();

      expect(find.text('Não foi possível realizar o login.'), findsOneWidget);
      expect(find.text('Bem-vindo de volta!'), findsOneWidget);
    });

    testWidgets('login válido abre a biblioteca protegida', (tester) async {
      await tester.pumpWidget(
        MinhaBibliotecaApp(dependencies: fakeDependencies()),
      );

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'leitor@example.com');
      await tester.enterText(fields.at(1), 'senha123');
      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();

      expect(find.text('Minha Biblioteca'), findsOneWidget);
      expect(find.text('Sua biblioteca está vazia'), findsOneWidget);
    });

    testWidgets('link leva para a tela de cadastro', (tester) async {
      await tester.pumpWidget(
        MinhaBibliotecaApp(dependencies: fakeDependencies()),
      );

      await tester.tap(find.text('Não tem uma conta? Cadastre-se'));
      await tester.pumpAndSettle();

      expect(find.text('Crie sua conta'), findsOneWidget);
    });
  });
}
