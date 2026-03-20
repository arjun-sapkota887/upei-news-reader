import 'package:a2_fakenews/news/model/article.dart';
import 'package:a2_fakenews/news/model/fetcher/news_gen.dart';
import 'package:hive/hive.dart';

/// Manages remote articles, persisted local state, and in-memory caching.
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

  /// Loads articles from the source and merges local read and saved state.
  Future<List<Article>> loadArticles({bool forceRefresh = false}) async {
    if (_cachedArticles.isNotEmpty && !forceRefresh) {
      return List<Article>.from(_cachedArticles);
    }

    final readIds = _getReadIds();
    final savedArticles = _getSavedArticleMap();
    final remoteArticles = await source.getNews();

    final mergedArticles = remoteArticles.map((article) {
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
      final alreadyInList = mergedArticles.any(
            (article) => article.id == savedArticle.id,
      );

      if (!alreadyInList) {
        mergedArticles.add(
          savedArticle.copyWith(
            isRead: readIds.contains(savedArticle.id),
            isSaved: true,
          ),
        );
      }
    }

    mergedArticles.sort((a, b) => b.date.compareTo(a.date));
    _cachedArticles = mergedArticles;

    return List<Article>.from(_cachedArticles);
  }

  /// Returns the saved articles from the cached list.
  List<Article> getSavedArticles() {
    return _cachedArticles.where((article) => article.isSaved).toList();
  }

  /// Finds one article by its stable ID.
  Article? getArticleById(String id) {
    for (final article in _cachedArticles) {
      if (article.id == id) {
        return article;
      }
    }
    return null;
  }

  /// Persists the article as read and updates the cache.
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

  /// Saves or unsaves an article for offline reading.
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
    final savedArticles = <String, Article>{};

    for (final key in savedBox.keys) {
      final value = savedBox.get(key);
      if (value is Map) {
        savedArticles[key.toString()] = Article.fromMap(value);
      }
    }

    return savedArticles;
  }
}
