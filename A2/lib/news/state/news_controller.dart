import 'package:flutter/material.dart';
import 'package:a1_fakenews/news/model/model.dart';

class NewsController extends ChangeNotifier {
  final NewsDatabase _database = NewsDatabase();

  List<NewsItem> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<NewsItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadNews() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _database.getNewsItems();
    } catch (e) {
      _errorMessage = 'Failed to load news.';
    }

    _isLoading = false;
    notifyListeners();
  }

  void markAsRead(NewsItem item) {
    _items = _items.map((newsItem) {
      if (newsItem == item) {
        return newsItem.readVersion();
      }
      return newsItem;
    }).toList();

    notifyListeners();
  }
}


/*
ChangeNotifier is a simple Flutter state-management class.
_items, _isLoading, and _errorMessage are the private state.
getters expose that state safely to the UI.
loadNews() fetches articles from NewsDatabase.
markAsRead() updates one item without changing the rest.
notifyListeners() tells the UI to rebuild when state changes.
 */