import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../app_dependencies.dart';
import '../models/book.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/book_viewmodel.dart';
import '../widgets/book_form_dialog.dart';
import '../widgets/empty_library_view.dart';

class HomeView extends StatefulWidget {
  final AppDependencies dependencies;

  const HomeView({super.key, required this.dependencies});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final BookViewModel bookViewModel;
  late final AuthViewModel authViewModel;

  @override
  void initState() {
    super.initState();

    final dependencies = widget.dependencies;

    authViewModel = AuthViewModel(repository: dependencies.authRepository);

    final user = authViewModel.currentUser;

    bookViewModel = BookViewModel(
      userId: user?.uid ?? '',
      repository: dependencies.bookRepository,
    );

    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      });
    } else {
      bookViewModel.loadBooks();
    }
  }

  @override
  void dispose() {
    bookViewModel.dispose();
    authViewModel.dispose();
    super.dispose();
  }

  // Sair da conta.
  Future<void> logout() async {
    await authViewModel.logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  // Cadastrar ou editar livro.
  Future<void> showBookForm({Book? book}) async {
    if (!bookViewModel.canWrite) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(BookViewModel.offlineWriteMessage)),
      );
      return;
    }

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return BookFormDialog(
          book: book,
          coverPhotoService: widget.dependencies.coverPhotoService,
          onSave: (value) async {
            final ok = await bookViewModel.saveBook(value);

            if (!ok && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    bookViewModel.errorMessage ??
                        'Não foi possível salvar o livro.',
                  ),
                ),
              );
            }

            return ok;
          },
        );
      },
    );

    if (!mounted || saved != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          book == null
              ? 'Livro cadastrado com sucesso!'
              : 'Livro atualizado com sucesso!',
        ),
      ),
    );
  }

  // Exibir capa do livro.
  Widget buildBookCover(Book book) {
    if (book.coverBase64 == null) {
      return const CircleAvatar(
        backgroundColor: Color(0xFF8B5CF6),
        child: Icon(Icons.menu_book, color: Colors.white),
      );
    }

    try {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          base64Decode(book.coverBase64!),
          width: 50,
          height: 70,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.menu_book, size: 40);
          },
        ),
      );
    } catch (_) {
      return const Icon(Icons.menu_book, size: 40);
    }
  }

  // Excluir livro.
  Future<void> deleteBook(Book book) async {
    if (!bookViewModel.canWrite) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(BookViewModel.offlineWriteMessage)),
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir livro'),
          content: Text('Deseja realmente excluir "${book.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmar != true) return;

    final sucesso = await bookViewModel.deleteBook(book.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sucesso
              ? 'Livro excluído com sucesso!'
              : bookViewModel.errorMessage ??
                    'Não foi possível excluir o livro.',
        ),
      ),
    );
  }

  // Construir conteúdo da biblioteca.
  Widget buildContent() {
    final state = bookViewModel.state;

    if (state == LibraryState.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state == LibraryState.error) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 55, color: Colors.redAccent),
            const SizedBox(height: 15),
            Text(bookViewModel.errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: bookViewModel.loadBooks,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    // Componente separado para permitir teste de widget.
    if (state == LibraryState.empty) {
      return EmptyLibraryView(onAddBook: () => showBookForm());
    }

    return RefreshIndicator(
      onRefresh: bookViewModel.loadBooks,
      child: ListView.separated(
        itemCount: bookViewModel.books.length,
        separatorBuilder: (context, index) {
          return const SizedBox(height: 10);
        },
        itemBuilder: (context, index) {
          final book = bookViewModel.books[index];

          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: buildBookCover(book),
              title: Text(
                book.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  Text('Autor: ${book.author}'),
                  if (book.description.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      book.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    showBookForm(book: book);
                  } else if (value == 'delete') {
                    deleteBook(book);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit),
                        SizedBox(width: 10),
                        Text('Editar'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 10),
                        Text('Excluir'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: bookViewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Minha Biblioteca'),
            actions: [
              IconButton(
                tooltip: 'Pesquisar livros na internet',
                icon: const Icon(Icons.search),
                onPressed: () async {
                  await Navigator.pushNamed(context, '/search');

                  if (!mounted) return;

                  await bookViewModel.loadBooks();
                },
              ),
              IconButton(
                onPressed: logout,
                tooltip: 'Sair',
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Olá, ${authViewModel.currentUser?.displayName ?? 'leitor'}!',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${bookViewModel.books.length} livro(s) na sua biblioteca',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface
                          .withValues(alpha: 0.7),
                    ),
                  ),

                  // Aviso de funcionamento offline.
                  if (bookViewModel.fromCache)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.wifi_off, color: Colors.orange),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Modo offline: exibindo livros '
                              'salvos no dispositivo.',
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  if (bookViewModel.loading) const LinearProgressIndicator(),

                  const SizedBox(height: 10),

                  Expanded(child: buildContent()),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: bookViewModel.canWrite ? null : Colors.grey,
            onPressed: () => showBookForm(),
            icon: const Icon(Icons.add),
            label: const Text('Adicionar livro'),
          ),
        );
      },
    );
  }
}
