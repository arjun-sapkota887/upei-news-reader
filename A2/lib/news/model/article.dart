import 'package:equatable/equatable.dart';

class Article extends Equatable {
  final String id;
  final String title;
  final String body;
  final String author;
  final DateTime date;
  final String imageUrl;
  final String link;
  final bool isRead;
  final bool isSaved;

  const Article({
    required this.id,
    required this.title,
    required this.body,
    required this.author,
    required this.date,
    required this.imageUrl,
    required this.link,
    this.isRead = false,
    this.isSaved = false,
  });

  Article copyWith({
    String? id,
    String? title,
    String? body,
    String? author,
    DateTime? date,
    String? imageUrl,
    String? link,
    bool? isRead,
    bool? isSaved,
  }) {
    return Article(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      author: author ?? this.author,
      date: date ?? this.date,
      imageUrl: imageUrl ?? this.imageUrl,
      link: link ?? this.link,
      isRead: isRead ?? this.isRead,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'author': author,
      'date': date.toIso8601String(),
      'imageUrl': imageUrl,
      'link': link,
      'isRead': isRead,
      'isSaved': isSaved,
    };
  }

  factory Article.fromMap(Map<dynamic, dynamic> map) {
    return Article(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      author: map['author'] as String? ?? '',
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      imageUrl: map['imageUrl'] as String? ?? '',
      link: map['link'] as String? ?? '',
      isRead: map['isRead'] as bool? ?? false,
      isSaved: map['isSaved'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        body,
        author,
        date,
        imageUrl,
        link,
        isRead,
        isSaved,
      ];
}

