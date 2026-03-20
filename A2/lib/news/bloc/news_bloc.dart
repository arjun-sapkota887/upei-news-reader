import 'package:a2_fakenews/news/bloc/news_event.dart';
import 'package:a2_fakenews/news/bloc/news_state.dart';
import 'package:a2_fakenews/news/repository/news_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Handles loading, refreshing, reading, and saving news articles.
class NewsBloc extends Bloc<NewsEvent, NewsState> {
  final NewsRepository repository;

  NewsBloc({required this.repository}) : super(const NewsState()) {
    on<NewsStarted>(_onStarted);
    on<NewsRefreshed>(_onRefreshed);
    on<NewsArticleOpened>(_onArticleOpened);
    on<NewsArticleSaveToggled>(_onArticleSaveToggled);
  }

  /// Loads articles the first time the app starts.
  Future<void> _onStarted(
      NewsStarted event,
      Emitter<NewsState> emit,
      ) async {
    emit(
      state.copyWith(
        status: NewsStatus.loading,
        clearErrorMessage: true,
      ),
    );

    try {
      final articles = await repository.loadArticles();
      emit(
        state.copyWith(
          status: NewsStatus.success,
          articles: articles,
          savedArticles: repository.getSavedArticles(),
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: NewsStatus.failure,
          errorMessage: 'Failed to load news.',
        ),
      );
    }
  }

  /// Refreshes the articles from the remote source.
  Future<void> _onRefreshed(
      NewsRefreshed event,
      Emitter<NewsState> emit,
      ) async {
    emit(
      state.copyWith(
        status: NewsStatus.loading,
        clearErrorMessage: true,
      ),
    );

    try {
      final articles = await repository.loadArticles(forceRefresh: true);
      emit(
        state.copyWith(
          status: NewsStatus.success,
          articles: articles,
          savedArticles: repository.getSavedArticles(),
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
      if (state.articles.isNotEmpty) {
        emit(
          state.copyWith(
            status: NewsStatus.success,
            errorMessage: 'Refresh failed. Showing cached articles.',
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: NewsStatus.failure,
            errorMessage: 'Failed to refresh news.',
          ),
        );
      }
    }
  }

  /// Marks an article as read after it is opened.
  Future<void> _onArticleOpened(
      NewsArticleOpened event,
      Emitter<NewsState> emit,
      ) async {
    final articles = await repository.markAsRead(event.articleId);

    emit(
      state.copyWith(
        status: NewsStatus.success,
        articles: articles,
        savedArticles: repository.getSavedArticles(),
      ),
    );
  }

  /// Saves or unsaves an article for offline reading.
  Future<void> _onArticleSaveToggled(
      NewsArticleSaveToggled event,
      Emitter<NewsState> emit,
      ) async {
    final articles = await repository.toggleSaved(event.articleId);

    emit(
      state.copyWith(
        status: NewsStatus.success,
        articles: articles,
        savedArticles: repository.getSavedArticles(),
      ),
    );
  }
}
