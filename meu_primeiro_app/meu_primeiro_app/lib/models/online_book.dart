class OnlineBook {
  final String key;
  final String title;
  final String author;
  final int? firstPublishYear;
  final int? coverId;

  const OnlineBook({
    required this.key,
    required this.title,
    required this.author,
    this.firstPublishYear,
    this.coverId,
  });

  factory OnlineBook.fromMap(Map<String, dynamic> data) {
    final rawAuthors = data['author_name'];

    final authors = rawAuthors is List
        ? rawAuthors.map((item) => item.toString()).toList()
        : <String>[];

    final year = data['first_publish_year'];
    final cover = data['cover_i'];

    return OnlineBook(
      key: (data['key'] ?? '').toString(),
      title: (data['title'] ?? 'Sem título').toString(),
      author: authors.isEmpty ? 'Autor desconhecido' : authors.join(', '),
      firstPublishYear: year is num
          ? year.toInt()
          : int.tryParse(year?.toString() ?? ''),
      coverId: cover is num
          ? cover.toInt()
          : int.tryParse(cover?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'key': key,
      'title': title,
      'author': author,
      'firstPublishYear': firstPublishYear,
      'coverId': coverId,
    };
  }
}
