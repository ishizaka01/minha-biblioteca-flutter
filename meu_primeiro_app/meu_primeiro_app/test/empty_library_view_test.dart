import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:meu_primeiro_app/widgets/empty_library_view.dart';

void main() {
  testWidgets('deve exibir a biblioteca vazia', (WidgetTester tester) async {
    bool buttonClicked = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyLibraryView(
            onAddBook: () {
              buttonClicked = true;
            },
          ),
        ),
      ),
    );

    expect(find.text('Sua biblioteca está vazia'), findsOneWidget);

    expect(find.text('Adicione seu primeiro livro!'), findsOneWidget);

    expect(find.text('Adicionar livro'), findsOneWidget);

    await tester.tap(find.text('Adicionar livro'));

    expect(buttonClicked, true);
  });
}
