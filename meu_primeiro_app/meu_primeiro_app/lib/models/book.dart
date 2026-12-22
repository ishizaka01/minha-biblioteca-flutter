import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String id;
  final String title;
  final String author;
  final String description;
  final DateTime? createdAt;
  final String? coverBase64;

  const Book({
    this.id = '',
    required this.title,
    required this.author,
    required this.description,
    this.createdAt,
    this.coverBase64,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'description': description,
      'createdAt': createdAt ?? DateTime.now(),
      'coverBase64': coverBase64,
    };
  }

  factory Book.fromMap(String id, Map<String, dynamic> data) {
    final date = data['createdAt'];
    final cover = data['coverBase64'];

    return Book(
      id: id,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      description: data['description'] ?? '',
      createdAt: date is Timestamp
          ? date.toDate()
          : date is DateTime
          ? date
          : null,
      coverBase64: cover is String && cover.isNotEmpty ? cover : null,
    );
  }
}
