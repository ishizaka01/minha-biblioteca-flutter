import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/book.dart';
import '../services/cover_photo_service.dart';
import '../viewmodels/cover_picker_viewmodel.dart';

/// Formulário de cadastro/edição de livro.
///
/// É um StatefulWidget para que os controllers e o ViewModel da capa sejam
/// descartados só quando o diálogo sai da árvore (depois da animação de
/// fechamento), e não logo após o `showDialog` retornar.
class BookFormDialog extends StatefulWidget {
  final Book? book;
  final CoverPhotoService coverPhotoService;

  /// Salva o livro e devolve se deu certo.
  final Future<bool> Function(Book book) onSave;

  const BookFormDialog({
    super.key,
    this.book,
    required this.coverPhotoService,
    required this.onSave,
  });

  @override
  State<BookFormDialog> createState() => _BookFormDialogState();
}

class _BookFormDialogState extends State<BookFormDialog> {
  final formKey = GlobalKey<FormState>();

  late final titleController = TextEditingController(
    text: widget.book?.title ?? '',
  );
  late final authorController = TextEditingController(
    text: widget.book?.author ?? '',
  );
  late final descriptionController = TextEditingController(
    text: widget.book?.description ?? '',
  );
  late final coverViewModel = CoverPickerViewModel(
    service: widget.coverPhotoService,
    initial: widget.book?.coverBase64,
  );

  bool saving = false;

  @override
  void dispose() {
    titleController.dispose();
    authorController.dispose();
    descriptionController.dispose();
    coverViewModel.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => saving = true);

    final book = widget.book;

    final ok = await widget.onSave(
      Book(
        id: book?.id ?? '',
        title: titleController.text.trim(),
        author: authorController.text.trim(),
        description: descriptionController.text.trim(),
        createdAt: book?.createdAt,
        coverBase64: coverViewModel.coverBase64,
      ),
    );

    if (!mounted) return;

    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() => saving = false);
    }
  }

  Widget buildCoverPicker() {
    final cover = coverViewModel;
    final active = !saving && !cover.busy;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (cover.coverBase64 != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.memory(
              base64Decode(cover.coverBase64!),
              width: 110,
              height: 150,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.menu_book, size: 55);
              },
            ),
          )
        else
          Container(
            width: 110,
            height: 150,
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(10),
            ),
            child: cover.busy
                ? const Center(child: CircularProgressIndicator())
                : const Icon(
                    Icons.menu_book,
                    size: 55,
                    color: Color(0xFF8B5CF6),
                  ),
          ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            OutlinedButton.icon(
              key: const Key('cover-camera'),
              onPressed: active ? cover.takePhoto : null,
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Câmera'),
            ),
            OutlinedButton.icon(
              key: const Key('cover-gallery'),
              onPressed: active ? cover.pickFromGallery : null,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Galeria'),
            ),
          ],
        ),
        if (cover.coverBase64 != null)
          TextButton.icon(
            onPressed: active ? cover.removeCover : null,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Remover capa'),
          ),
        if (cover.message != null) ...[
          const SizedBox(height: 8),
          Text(
            cover.message!,
            key: const Key('cover-message'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.orangeAccent),
          ),
        ],
        if (cover.showSettingsShortcut)
          TextButton.icon(
            onPressed: cover.openSettings,
            icon: const Icon(Icons.settings_outlined),
            label: const Text('Abrir Configurações do app'),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.book == null ? 'Adicionar livro' : 'Editar livro'),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Capa: câmera (com permissão) ou galeria.
              AnimatedBuilder(
                animation: coverViewModel,
                builder: (context, _) => buildCoverPicker(),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe o título.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: authorController,
                decoration: const InputDecoration(
                  labelText: 'Autor',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe o autor.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: saving ? null : save,
          child: saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Salvar'),
        ),
      ],
    );
  }
}
