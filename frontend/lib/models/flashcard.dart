class Flashcard {
  final int id;
  final String collection;
  final Map<String, dynamic> content;

  Flashcard({required this.id, required this.collection, required this.content});

  String get question => content['q'] ?? '';
  String get answer => content['a'] ?? '';

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'],
      collection: json['collection'],
      content: json['content'] is Map ? json['content'] : {},
    );
  }
}