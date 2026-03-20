import 'package:a2_fakenews/news/model/article.dart';
import 'package:equatable/equatable.dart';

enum NewsStatus { initial, loading, success, failure }

/// Holds the current article data and loading state for the app.
class NewsState extends Equatable {
  final NewsStatus status;
  final List<Article> articles;
  final List<Article> savedArticles;
  final String? errorMessage;

  const NewsState({
    this.status = NewsStatus.initial,
    this.articles = const [],
    this.savedArticles = const [],
    this.errorMessage,
  });

  NewsState copyWith({
    NewsStatus? status,
    List<Article>? articles,
    List<Article>? savedArticles,
    String? errorMessage,
  }) {
    return NewsState(
      status: status ?? this.status,
      articles: articles ?? this.articles,
      savedArticles: savedArticles ?? this.savedArticles,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    articles,
    savedArticles,
    errorMessage,
  ];
}
