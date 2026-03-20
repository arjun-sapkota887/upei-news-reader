import 'package:a2_fakenews/news/model/article.dart';
import 'package:a2_fakenews/news/model/fetcher/news_gen.dart';
import 'package:hive/hive.dart';

/// Manages remote articles, local persistence, and in-memory caching.
class NewsRepository {
  final NewsSourcer source;
  final Box readBox;
  final Box savedBox;

  List<Article> _cachedArticles = [];

  NewsRepository({
    required this.source,
    required this.readBox,
    required this.savedBox,
  });

  /// Loads articles from cache or remote source and merges persisted state.
  Future<List<Article>> loadArticles({bool forceRefresh = false}) async {
    if (_cachedArticles.isNotEmpty && !forceRefresh) {
      return List<Article>.from(_cachedArticles);
    }

    final remoteArticles = await source.getNews();
    final readIds = _getReadIds();
    final savedArticles = _getSavedArticleMap();

    _cachedArticles = remoteArticles.map((article) {
      final savedArticle = savedArticles[article.id];

      return article.copyWith(
        isRead: readIds.contains(article.id),
        isSaved: savedArticle != null,
        body: (savedArticle?.body.isNotEmpty ?? false)
            ? savedArticle!.body
            : article.body,
        imageUrl: (savedArticle?.imageUrl.isNotEmpty ?? false)
            ? savedArticle!.imageUrl
            : article.imageUrl,
      );
    }).toList();

    for (final savedArticle in savedArticles.values) {
      final alreadyExists = _cachedArticles.any(
            (article) => article.id == savedArticle.id,
      );

      if (!alreadyExists) {
        _cachedArticles.add(
          savedArticle.copyWith(
            isRead: readIds.contains(savedArticle.id),
            isSaved: true,
          ),
        );
      }
    }

    return List<Article>.from(_cachedArticles);
  }

  /// Returns only the saved articles.
  List<Article> getSavedArticles() {
    return _cachedArticles.where((article) => article.isSaved).toList();
  }

  /// Finds one article by its ID.
  Article? getArticleById(String id) {
    try {
      return _cachedArticles.firstWhere((article) => article.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Marks an article as read and persists the read state.
  Future<List<Article>> markAsRead(String id) async {
    final readIds = _getReadIds()..add(id);
    await readBox.put('ids', readIds.toList());

    _cachedArticles = _cachedArticles.map((article) {
      if (article.id == id) {
        return article.copyWith(isRead: true);
      }
      return article;
    }).toList();

    return List<Article>.from(_cachedArticles);
  }

  /// Saves or removes an article from offline storage.
  Future<List<Article>> toggleSaved(String id) async {
    _cachedArticles = _cachedArticles.map((article) {
      if (article.id == id) {
        return article.copyWith(isSaved: !article.isSaved);
      }
      return article;
    }).toList();

    final article = getArticleById(id);
    if (article == null) {
      return List<Article>.from(_cachedArticles);
    }

    if (article.isSaved) {
      await savedBox.put(id, article.toMap());
    } else {
      await savedBox.delete(id);
    }

    return List<Article>.from(_cachedArticles);
  }

  Set<String> _getReadIds() {
    final ids = readBox.get('ids', defaultValue: <dynamic>[]) as List<dynamic>;
    return ids.map((id) => id.toString()).toSet();
  }

  Map<String, Article> _getSavedArticleMap() {
    final map = <String, Article>{};

    for (final key in savedBox.keys) {
      final value = savedBox.get(key);
      if (value is Map) {
        map[key.toString()] = Article.fromMap(value);
      }
    }

    return map;
  }
}


//loadArticles() is your central merge point
// saved articles are preserved even if they disappear from the live feed
// markAsRead() persists read state immediately
// toggleSaved() persists the full article so it stays readable offline
// _cachedArticles prevents constant re-fetching on navigation

