import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book.dart';

class BookService {
  // Inicialização sob demanda: só acessa o Firebase quando for usado.
  late final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection(String userId) {
    if (userId.trim().isEmpty) {
      throw Exception('Usuário não autenticado.');
    }

    return _firestore.collection('users').doc(userId).collection('books');
  }

  // Buscar livros diretamente do servidor.
  Future<List<Book>> getBooks(String userId) async {
    final snapshot = await _collection(userId)
        .orderBy('createdAt', descending: true)
        .get(const GetOptions(source: Source.server));

    return snapshot.docs.map((doc) {
      return Book.fromMap(doc.id, doc.data());
    }).toList();
  }

  // Cadastrar livro.
  Future<void> addBook(String userId, Book book) async {
    await _collection(userId).add(book.toMap());
  }

  // Atualizar livro.
  Future<void> updateBook(String userId, Book book) async {
    await _collection(userId).doc(book.id).update(book.toMap());
  }

  // Excluir livro.
  Future<void> deleteBook(String userId, String bookId) async {
    await _collection(userId).doc(bookId).delete();
  }
}
