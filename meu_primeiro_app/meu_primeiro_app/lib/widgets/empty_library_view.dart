import 'package:material_ui/material_ui.dart';

class EmptyLibraryView extends StatelessWidget {
  final VoidCallback onAddBook;

  const EmptyLibraryView({super.key, required this.onAddBook});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.menu_book_rounded,
            size: 80,
            color: Color(0xFF8B5CF6),
          ),
          const SizedBox(height: 20),
          const Text(
            'Sua biblioteca está vazia',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Adicione seu primeiro livro!'),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: onAddBook,
            icon: const Icon(Icons.add),
            label: const Text('Adicionar livro'),
          ),
        ],
      ),
    );
  }
}
