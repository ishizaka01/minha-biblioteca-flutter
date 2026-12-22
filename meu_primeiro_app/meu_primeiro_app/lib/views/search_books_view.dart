import 'package:material_ui/material_ui.dart';

import '../models/online_book.dart';
import '../app_dependencies.dart';
import '../viewmodels/book_search_viewmodel.dart';

class SearchBooksView extends StatefulWidget {
  final AppDependencies dependencies;

  const SearchBooksView({super.key, required this.dependencies});

  @override
  State<SearchBooksView> createState() => _SearchBooksViewState();
}

class _SearchBooksViewState extends State<SearchBooksView> {
  final searchController = TextEditingController();

  late final BookSearchViewModel viewModel;

  @override
  void initState() {
    super.initState();

    final dependencies = widget.dependencies;

    viewModel = BookSearchViewModel(
      userId: dependencies.authRepository.currentUser?.uid ?? '',
      searchRepository: dependencies.onlineBookRepository,
      bookRepository: dependencies.bookRepository,
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    viewModel.dispose();
    super.dispose();
  }

  Future<void> search() async {
    await viewModel.search(searchController.text);
  }

  Future<void> addBook(OnlineBook book) async {
    final sucesso = await viewModel.addToLibrary(book);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sucesso
              ? 'Livro adicionado à sua biblioteca!'
              : 'Não foi possível adicionar o livro.',
        ),
      ),
    );
  }

  Widget bookCover(OnlineBook book) {
    if (book.coverId == null) {
      return const Icon(Icons.menu_book, size: 40, color: Color(0xFF8B5CF6));
    }

    return Image.network(
      'https://covers.openlibrary.org/b/id/${book.coverId}-M.jpg',
      width: 50,
      height: 75,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.menu_book, size: 40);
      },
    );
  }

  Widget buildResults() {
    final state = viewModel.state;

    if (state == SearchState.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state == SearchState.error) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 55, color: Colors.redAccent),
            const SizedBox(height: 15),
            Text(viewModel.errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: viewModel.retry,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    if (state == SearchState.idle) {
      return const Center(child: Text('Pesquise livros pelo título ou autor.'));
    }

    if (state == SearchState.empty) {
      return const Center(child: Text('Nenhum livro encontrado.'));
    }

    return Column(
      children: [
        if (viewModel.fromCache)
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              'Sem conexão: exibindo resultados salvos no dispositivo.',
              style: TextStyle(color: Colors.orangeAccent),
            ),
          ),
        Expanded(
          child: ListView.separated(
            itemCount: viewModel.results.length,
            separatorBuilder: (context, index) {
              return const Divider();
            },
            itemBuilder: (context, index) {
              final book = viewModel.results[index];

              return ListTile(
                leading: SizedBox(
                  width: 50,
                  height: 75,
                  child: bookCover(book),
                ),
                title: Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${book.author}'
                  '${book.firstPublishYear != null ? '\n${book.firstPublishYear}' : ''}',
                ),
                isThreeLine: book.firstPublishYear != null,
                trailing: IconButton(
                  tooltip: 'Adicionar à minha biblioteca',
                  onPressed: () => addBook(book),
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: Color(0xFF8B5CF6),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Pesquisar livros')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => search(),
                  decoration: const InputDecoration(
                    labelText: 'Título ou autor',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: viewModel.loading ? null : search,
                    icon: const Icon(Icons.search),
                    label: const Text('Pesquisar'),
                  ),
                ),
                const SizedBox(height: 12),
                if (viewModel.loading) const LinearProgressIndicator(),
                const SizedBox(height: 8),
                Expanded(child: buildResults()),
              ],
            ),
          ),
        );
      },
    );
  }
}
