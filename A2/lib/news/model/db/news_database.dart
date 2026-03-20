import '../model.dart';

/// Singleton database-style access point for news articles.
class NewsDatabase {
  static final NewsDatabase _singleton = NewsDatabase._internal();

  final NewsSourcer _news = UPEINewsSource();

  factory NewsDatabase() {
    return _singleton;
  }

  NewsDatabase._internal();

  /// Gets all news articles from the active source.
  Future<List<Article>> getNewsItems() {
    return _news.getNews();
  }
}
