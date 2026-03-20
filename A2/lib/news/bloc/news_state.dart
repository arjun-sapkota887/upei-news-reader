import 'package:a2_fakenews/news/model/article.dart';
import 'package:equatable/equatable.dart';

/// Represents the current loading state of the news feature.
enum NewsStatus { initial, loading, success, failure }

/// Stores the article data, saved articles, and current UI status.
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

  /// Creates a new state with updated values.
  NewsState copyWith({
    NewsStatus? status,
    List<Article>? articles,
    List<Article>? savedArticles,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return NewsState(
      status: status ?? this.status,
      articles: articles ?? this.articles,
      savedArticles: savedArticles ?? this.savedArticles,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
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
