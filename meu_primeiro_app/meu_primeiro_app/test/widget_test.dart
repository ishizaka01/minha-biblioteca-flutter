import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:meu_primeiro_app/widgets/empty_library_view.dart';

void main() {
  group('Widget EmptyLibraryView', () {
    testWidgets('deve apresentar a mensagem de biblioteca vazia', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: EmptyLibraryView(onAddBook: _doNothing)),
        ),
      );

      expect(find.text('Sua biblioteca está vazia'), findsOneWidget);

      expect(find.text('Adicione seu primeiro livro!'), findsOneWidget);

      expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);
    });

    testWidgets('deve executar o botão adicionar livro', (
      WidgetTester tester,
    ) async {
      bool clicado = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyLibraryView(
              onAddBook: () {
                clicado = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Adicionar livro'));

      expect(clicado, isTrue);
    });
  });
}

void _doNothing() {}
