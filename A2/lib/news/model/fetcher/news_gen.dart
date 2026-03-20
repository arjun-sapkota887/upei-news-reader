import 'package:a2_fakenews/news/model/article.dart';

/// Defines a source that can fetch news articles.
abstract class NewsSourcer {
  /// Retrieves a list of articles.
  Future<List<Article>> getNews();
}
